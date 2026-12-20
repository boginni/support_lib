#include "include/feature_open_with/feature_open_with_plugin.h"

#include <flutter_linux/flutter_linux.h>
#include <gtk/gtk.h>

#include <cstring>

struct _FeatureOpenWithPlugin {
  GObject parent_instance;
};

G_DEFINE_TYPE(FeatureOpenWithPlugin, feature_open_with_plugin, g_object_get_type())

namespace {

// One app, one window: what the command line and GApplication::open give is
// kept here from before the engine starts until Dart asks for it.
struct OpenWithState {
  GPtrArray* launch_paths = nullptr;
  GPtrArray* pending_paths = nullptr;
  gboolean dart_watching = FALSE;
  gboolean open_connected = FALSE;
  FlMethodChannel* channel = nullptr;
  FlView* view = nullptr;
};

OpenWithState state;

const char kChannel[] = "feature_open_with";

void EnsureLists() {
  if (state.launch_paths == nullptr) {
    state.launch_paths = g_ptr_array_new_with_free_func(g_free);
    state.pending_paths = g_ptr_array_new_with_free_func(g_free);
  }
}

FlValue* PathsValue(GPtrArray* paths) {
  FlValue* list = fl_value_new_list();
  for (guint i = 0; i < paths->len; i++) {
    const gchar* path = static_cast<gchar*>(paths->pdata[i]);
    FlValue* entry = fl_value_new_map();
    fl_value_set_string_take(entry, "path", fl_value_new_string(path));
    fl_value_set_string_take(
        entry, "folder",
        fl_value_new_bool(g_file_test(path, G_FILE_TEST_IS_DIR)));
    fl_value_append_take(list, entry);
  }
  return list;
}

void SendPendingPaths() {
  if (!state.dart_watching || state.channel == nullptr ||
      state.pending_paths->len == 0) {
    return;
  }
  g_autoptr(FlValue) paths = PathsValue(state.pending_paths);
  fl_method_channel_invoke_method(state.channel, "openPaths", paths, nullptr,
                                  nullptr, nullptr);
  g_ptr_array_set_size(state.pending_paths, 0);
}

// A file manager gives paths or file:// URIs; options are left out.
void AddPaths(GPtrArray* paths, gchar** arguments) {
  for (gchar** argument = arguments; argument != nullptr && *argument != nullptr;
       argument++) {
    if ((*argument)[0] == '-') {
      continue;
    }
    g_autoptr(GFile) file = g_file_new_for_commandline_arg(*argument);
    gchar* path = g_file_get_path(file);
    if (path != nullptr) {
      g_ptr_array_add(paths, path);
    }
  }
}

void PresentWindow() {
  if (state.view == nullptr) {
    return;
  }
  GtkWidget* toplevel = gtk_widget_get_toplevel(GTK_WIDGET(state.view));
  if (GTK_IS_WINDOW(toplevel)) {
    gtk_window_present(GTK_WINDOW(toplevel));
  }
}

// GApplication::open, in the copy running: paths a second start sent.
void OnOpen(GApplication* application, GFile** files, gint n_files,
            const gchar* hint, gpointer user_data) {
  GPtrArray* paths =
      state.channel == nullptr ? state.launch_paths : state.pending_paths;
  for (gint i = 0; i < n_files; i++) {
    gchar* path = g_file_get_path(files[i]);
    if (path != nullptr) {
      g_ptr_array_add(paths, path);
    }
  }

  // The class handler only warns that open isn't implemented.
  g_signal_stop_emission_by_name(application, "open");

  if (state.channel == nullptr) {
    g_application_activate(application);
    return;
  }

  PresentWindow();
  SendPendingPaths();
}

FlValue* BundleValue() {
  g_autofree gchar* executable = g_file_read_link("/proc/self/exe", nullptr);
  FlValue* bundle = fl_value_new_map();
  if (executable == nullptr) {
    return bundle;
  }
  g_autofree gchar* folder = g_path_get_dirname(executable);
  g_autofree gchar* assets =
      g_build_filename(folder, "data", "flutter_assets", nullptr);
  fl_value_set_string_take(bundle, "executable",
                           fl_value_new_string(executable));
  fl_value_set_string_take(bundle, "assets", fl_value_new_string(assets));
  return bundle;
}

void MethodCallCb(FlMethodChannel* channel, FlMethodCall* method_call,
                  gpointer user_data) {
  const gchar* method = fl_method_call_get_name(method_call);
  g_autoptr(FlMethodResponse) response = nullptr;

  if (g_strcmp0(method, "launchPaths") == 0) {
    g_autoptr(FlValue) paths = PathsValue(state.launch_paths);
    response = FL_METHOD_RESPONSE(fl_method_success_response_new(paths));
  } else if (g_strcmp0(method, "watch") == 0) {
    state.dart_watching = TRUE;
    response = FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
  } else if (g_strcmp0(method, "bundle") == 0) {
    g_autoptr(FlValue) bundle = BundleValue();
    response = FL_METHOD_RESPONSE(fl_method_success_response_new(bundle));
  } else {
    response = FL_METHOD_RESPONSE(fl_method_not_implemented_response_new());
  }

  fl_method_call_respond(method_call, response, nullptr);
  SendPendingPaths();
}

}  // namespace

static void feature_open_with_plugin_class_init(
    FeatureOpenWithPluginClass* klass) {}

static void feature_open_with_plugin_init(FeatureOpenWithPlugin* self) {}

void feature_open_with_plugin_register_with_registrar(
    FlPluginRegistrar* registrar) {
  EnsureLists();
  state.view = fl_plugin_registrar_get_view(registrar);

  g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();
  g_clear_object(&state.channel);
  state.channel =
      fl_method_channel_new(fl_plugin_registrar_get_messenger(registrar),
                            kChannel, FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(state.channel, MethodCallCb,
                                            nullptr, nullptr);
}

gboolean feature_open_with_handle_command_line(GApplication* application,
                                               gchar** arguments,
                                               int* exit_status) {
  EnsureLists();

  if (!state.open_connected) {
    g_signal_connect(application, "open", G_CALLBACK(OnOpen), nullptr);
    state.open_connected = TRUE;
  }

  g_autoptr(GPtrArray) paths = g_ptr_array_new_with_free_func(g_free);
  AddPaths(paths, arguments);

  g_autoptr(GError) error = nullptr;
  if (!g_application_register(application, nullptr, &error)) {
    g_warning("Failed to register: %s", error->message);
    *exit_status = 1;
    return TRUE;
  }

  *exit_status = 0;

  if (!g_application_get_is_remote(application)) {
    for (guint i = 0; i < paths->len; i++) {
      g_ptr_array_add(state.launch_paths,
                      g_strdup(static_cast<gchar*>(paths->pdata[i])));
    }
    return FALSE;
  }

  if (paths->len == 0) {
    g_application_activate(application);
  } else {
    GFile** files = g_new0(GFile*, paths->len);
    for (guint i = 0; i < paths->len; i++) {
      files[i] = g_file_new_for_path(static_cast<gchar*>(paths->pdata[i]));
    }
    g_application_open(application, files, paths->len, "");
    for (guint i = 0; i < paths->len; i++) {
      g_object_unref(files[i]);
    }
    g_free(files);
  }

  GDBusConnection* connection = g_application_get_dbus_connection(application);
  if (connection != nullptr) {
    g_dbus_connection_flush_sync(connection, nullptr, nullptr);
  }
  return TRUE;
}
