#ifndef FLUTTER_PLUGIN_FEATURE_OPEN_WITH_PLUGIN_H_
#define FLUTTER_PLUGIN_FEATURE_OPEN_WITH_PLUGIN_H_

#include <flutter/encodable_value.h>
#include <flutter/method_channel.h>
#include <flutter/plugin_registrar_windows.h>
#include <windows.h>

#include <memory>
#include <optional>
#include <string>
#include <vector>

namespace feature_open_with {

// The id FeatureOpenWithSendToRunningApp was given; empty when it wasn't.
std::wstring& AppId();

// The paths among this process's arguments, made absolute.
std::vector<std::string> LaunchPaths();

// The window property that marks the copy running, found by a second start.
std::wstring WindowMark(const std::wstring& app_id);

// Marks the WM_COPYDATA as one of this plugin's: "FOWP".
constexpr ULONG_PTR kCopyDataMark = 0x464F5750;

class FeatureOpenWithPlugin : public flutter::Plugin {
 public:
  static void RegisterWithRegistrar(flutter::PluginRegistrarWindows* registrar);

  explicit FeatureOpenWithPlugin(flutter::PluginRegistrarWindows* registrar);

  virtual ~FeatureOpenWithPlugin();

  FeatureOpenWithPlugin(const FeatureOpenWithPlugin&) = delete;
  FeatureOpenWithPlugin& operator=(const FeatureOpenWithPlugin&) = delete;

 private:
  void HandleMethodCall(
      const flutter::MethodCall<flutter::EncodableValue>& call,
      std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result);

  std::optional<LRESULT> HandleWindowMessage(HWND window, UINT message,
                                             WPARAM wparam, LPARAM lparam);

  void SendPendingPaths();

  flutter::PluginRegistrarWindows* registrar_;
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>> channel_;
  int window_proc_id_ = -1;
  std::vector<std::string> launch_paths_;
  std::vector<std::string> pending_paths_;
  bool dart_watching_ = false;
  bool window_marked_ = false;
};

}  // namespace feature_open_with

#endif  // FLUTTER_PLUGIN_FEATURE_OPEN_WITH_PLUGIN_H_
