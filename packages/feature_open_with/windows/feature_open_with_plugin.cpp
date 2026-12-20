#include "feature_open_with_plugin.h"

#include <flutter/standard_method_codec.h>
#include <shellapi.h>

#include "include/feature_open_with/feature_open_with_plugin_c_api.h"

namespace feature_open_with {

namespace {

std::string Utf8FromUtf16(const std::wstring& text) {
  if (text.empty()) {
    return std::string();
  }
  int length = ::WideCharToMultiByte(CP_UTF8, WC_ERR_INVALID_CHARS, text.data(),
                                     static_cast<int>(text.size()), nullptr, 0,
                                     nullptr, nullptr);
  std::string utf8(length, '\0');
  ::WideCharToMultiByte(CP_UTF8, WC_ERR_INVALID_CHARS, text.data(),
                        static_cast<int>(text.size()), utf8.data(), length,
                        nullptr, nullptr);
  return utf8;
}

std::wstring Utf16FromUtf8(const std::string& text) {
  if (text.empty()) {
    return std::wstring();
  }
  int length = ::MultiByteToWideChar(CP_UTF8, 0, text.data(),
                                     static_cast<int>(text.size()), nullptr, 0);
  std::wstring utf16(length, L'\0');
  ::MultiByteToWideChar(CP_UTF8, 0, text.data(), static_cast<int>(text.size()),
                        utf16.data(), length);
  return utf16;
}

flutter::EncodableValue PathsValue(const std::vector<std::string>& paths) {
  flutter::EncodableList list;
  for (const std::string& path : paths) {
    DWORD attributes = ::GetFileAttributesW(Utf16FromUtf8(path).c_str());
    bool folder = attributes != INVALID_FILE_ATTRIBUTES &&
                  (attributes & FILE_ATTRIBUTE_DIRECTORY) != 0;
    list.push_back(flutter::EncodableValue(flutter::EncodableMap{
        {flutter::EncodableValue("path"), flutter::EncodableValue(path)},
        {flutter::EncodableValue("folder"), flutter::EncodableValue(folder)},
    }));
  }
  return flutter::EncodableValue(list);
}

std::vector<std::string> ReceivedPaths(const COPYDATASTRUCT* data) {
  std::vector<std::string> paths;
  if (data == nullptr || data->dwData != kCopyDataMark ||
      data->lpData == nullptr) {
    return paths;
  }

  std::string joined(static_cast<const char*>(data->lpData), data->cbData);
  size_t start = 0;
  for (size_t end = joined.find('\n'); end != std::string::npos;
       end = joined.find('\n', start)) {
    if (end > start) {
      paths.push_back(joined.substr(start, end - start));
    }
    start = end + 1;
  }
  return paths;
}

flutter::EncodableValue BundleValue() {
  wchar_t executable[MAX_PATH * 4];
  DWORD length = ::GetModuleFileNameW(nullptr, executable, MAX_PATH * 4);
  std::wstring path(executable, length);
  std::wstring folder = path.substr(0, path.find_last_of(L"\\/"));
  return flutter::EncodableValue(flutter::EncodableMap{
      {flutter::EncodableValue("executable"),
       flutter::EncodableValue(Utf8FromUtf16(path))},
      {flutter::EncodableValue("assets"),
       flutter::EncodableValue(Utf8FromUtf16(folder + L"\\data\\flutter_assets"))},
  });
}

struct FindWindowSearch {
  std::wstring mark;
  HWND window = nullptr;
};

BOOL CALLBACK FindMarkedWindow(HWND window, LPARAM lparam) {
  auto* search = reinterpret_cast<FindWindowSearch*>(lparam);
  if (::GetPropW(window, search->mark.c_str()) != nullptr) {
    search->window = window;
    return FALSE;
  }
  return TRUE;
}

}  // namespace

std::wstring& AppId() {
  static std::wstring app_id;
  return app_id;
}

std::wstring WindowMark(const std::wstring& app_id) {
  return L"feature_open_with:" + app_id;
}

std::vector<std::string> LaunchPaths() {
  std::vector<std::string> paths;
  int argc;
  wchar_t** argv = ::CommandLineToArgvW(::GetCommandLineW(), &argc);
  if (argv == nullptr) {
    return paths;
  }

  for (int i = 1; i < argc; i++) {
    if (argv[i][0] == L'-') {
      continue;
    }
    wchar_t full_path[MAX_PATH * 4];
    DWORD length =
        ::GetFullPathNameW(argv[i], MAX_PATH * 4, full_path, nullptr);
    if (length > 0 && length < MAX_PATH * 4) {
      paths.push_back(Utf8FromUtf16(std::wstring(full_path, length)));
    }
  }

  ::LocalFree(argv);
  return paths;
}

void FeatureOpenWithPlugin::RegisterWithRegistrar(
    flutter::PluginRegistrarWindows* registrar) {
  registrar->AddPlugin(std::make_unique<FeatureOpenWithPlugin>(registrar));
}

FeatureOpenWithPlugin::FeatureOpenWithPlugin(
    flutter::PluginRegistrarWindows* registrar)
    : registrar_(registrar),
      channel_(std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          registrar->messenger(), "feature_open_with",
          &flutter::StandardMethodCodec::GetInstance())),
      launch_paths_(LaunchPaths()) {
  channel_->SetMethodCallHandler([this](const auto& call, auto result) {
    HandleMethodCall(call, std::move(result));
  });
  window_proc_id_ = registrar_->RegisterTopLevelWindowProcDelegate(
      [this](HWND window, UINT message, WPARAM wparam, LPARAM lparam) {
        return HandleWindowMessage(window, message, wparam, lparam);
      });
}

FeatureOpenWithPlugin::~FeatureOpenWithPlugin() {
  registrar_->UnregisterTopLevelWindowProcDelegate(window_proc_id_);
}

void FeatureOpenWithPlugin::HandleMethodCall(
    const flutter::MethodCall<flutter::EncodableValue>& call,
    std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
  if (call.method_name() == "launchPaths") {
    result->Success(PathsValue(launch_paths_));
  } else if (call.method_name() == "watch") {
    dart_watching_ = true;
    result->Success();
    SendPendingPaths();
  } else if (call.method_name() == "bundle") {
    result->Success(BundleValue());
  } else {
    result->NotImplemented();
  }
}

std::optional<LRESULT> FeatureOpenWithPlugin::HandleWindowMessage(
    HWND window, UINT message, WPARAM wparam, LPARAM lparam) {
  // The view isn't in its window yet when the plugin is made: the top-level
  // window is known from its first message.
  if (!window_marked_ && !AppId().empty()) {
    ::SetPropW(window, WindowMark(AppId()).c_str(),
               reinterpret_cast<HANDLE>(1));
    window_marked_ = true;
  }

  if (message != WM_COPYDATA) {
    return std::nullopt;
  }

  std::vector<std::string> paths =
      ReceivedPaths(reinterpret_cast<const COPYDATASTRUCT*>(lparam));
  if (paths.empty()) {
    return std::nullopt;
  }

  pending_paths_.insert(pending_paths_.end(), paths.begin(), paths.end());
  SendPendingPaths();
  return TRUE;
}

void FeatureOpenWithPlugin::SendPendingPaths() {
  if (!dart_watching_ || pending_paths_.empty()) {
    return;
  }
  channel_->InvokeMethod("openPaths", std::make_unique<flutter::EncodableValue>(
                                          PathsValue(pending_paths_)));
  pending_paths_.clear();
}

}  // namespace feature_open_with

void FeatureOpenWithPluginCApiRegisterWithRegistrar(
    FlutterDesktopPluginRegistrarRef registrar) {
  feature_open_with::FeatureOpenWithPlugin::RegisterWithRegistrar(
      flutter::PluginRegistrarManager::GetInstance()
          ->GetRegistrar<flutter::PluginRegistrarWindows>(registrar));
}

bool FeatureOpenWithSendToRunningApp(const wchar_t* app_id) {
  feature_open_with::AppId() = app_id;

  // Held for the life of the process: it is what makes this copy the one.
  ::CreateMutexW(nullptr, FALSE, app_id);
  if (::GetLastError() != ERROR_ALREADY_EXISTS) {
    return false;
  }

  // The first start may still be making its window.
  feature_open_with::FindWindowSearch search;
  search.mark = feature_open_with::WindowMark(app_id);
  for (int tries = 0; search.window == nullptr && tries < 50; tries++) {
    ::EnumWindows(feature_open_with::FindMarkedWindow,
                  reinterpret_cast<LPARAM>(&search));
    if (search.window == nullptr) {
      ::Sleep(100);
    }
  }
  if (search.window == nullptr) {
    return false;
  }

  std::vector<std::string> paths = feature_open_with::LaunchPaths();
  if (!paths.empty()) {
    std::string joined;
    for (const std::string& path : paths) {
      joined += path;
      joined += '\n';
    }
    COPYDATASTRUCT data;
    data.dwData = feature_open_with::kCopyDataMark;
    data.cbData = static_cast<DWORD>(joined.size());
    data.lpData = joined.data();
    ::SendMessageW(search.window, WM_COPYDATA, 0,
                   reinterpret_cast<LPARAM>(&data));
  }

  if (::IsIconic(search.window)) {
    ::ShowWindow(search.window, SW_RESTORE);
  }
  ::ShowWindow(search.window, SW_SHOW);
  ::SetForegroundWindow(search.window);
  return true;
}
