#ifndef FLUTTER_PLUGIN_FEATURE_OPEN_WITH_PLUGIN_H_
#define FLUTTER_PLUGIN_FEATURE_OPEN_WITH_PLUGIN_H_

#include <flutter_linux/flutter_linux.h>

G_BEGIN_DECLS

#ifdef FLUTTER_PLUGIN_IMPL
#define FLUTTER_PLUGIN_EXPORT __attribute__((visibility("default")))
#else
#define FLUTTER_PLUGIN_EXPORT
#endif

typedef struct _FeatureOpenWithPlugin FeatureOpenWithPlugin;
typedef struct {
  GObjectClass parent_class;
} FeatureOpenWithPluginClass;

FLUTTER_PLUGIN_EXPORT GType feature_open_with_plugin_get_type();

FLUTTER_PLUGIN_EXPORT void feature_open_with_plugin_register_with_registrar(
    FlPluginRegistrar* registrar);

// Call it first in the runner's GApplication::local_command_line, with the
// arguments after the binary's name. The application must have the
// G_APPLICATION_HANDLES_OPEN flag; without G_APPLICATION_NON_UNIQUE it runs
// once: a second start hands its paths (or, with none, an activation) to the
// first and ends.
//
// Returns TRUE when the start is handled and local_command_line must return
// TRUE with |exit_status| as set; FALSE when this copy goes on to activate.
FLUTTER_PLUGIN_EXPORT gboolean feature_open_with_handle_command_line(
    GApplication* application, gchar** arguments, int* exit_status);

G_END_DECLS

#endif  // FLUTTER_PLUGIN_FEATURE_OPEN_WITH_PLUGIN_H_
