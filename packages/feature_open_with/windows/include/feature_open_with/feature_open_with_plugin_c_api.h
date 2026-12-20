#ifndef FLUTTER_PLUGIN_FEATURE_OPEN_WITH_PLUGIN_C_API_H_
#define FLUTTER_PLUGIN_FEATURE_OPEN_WITH_PLUGIN_C_API_H_

#include <flutter_plugin_registrar.h>

#ifdef FLUTTER_PLUGIN_IMPL
#define FLUTTER_PLUGIN_EXPORT __declspec(dllexport)
#else
#define FLUTTER_PLUGIN_EXPORT __declspec(dllimport)
#endif

#if defined(__cplusplus)
extern "C" {
#endif

FLUTTER_PLUGIN_EXPORT void FeatureOpenWithPluginCApiRegisterWithRegistrar(
    FlutterDesktopPluginRegistrarRef registrar);

// Call it in wWinMain before the window is made. |app_id| names the app's
// one copy (a mutex). Returns true when a copy already runs and was given
// this start's paths (or brought to the front): wWinMain then ends. Not
// called, the app may run more than once (as a debug build beside the
// installed one).
FLUTTER_PLUGIN_EXPORT bool FeatureOpenWithSendToRunningApp(
    const wchar_t* app_id);

#if defined(__cplusplus)
}  // extern "C"
#endif

#endif  // FLUTTER_PLUGIN_FEATURE_OPEN_WITH_PLUGIN_C_API_H_
