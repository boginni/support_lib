import Cocoa
import FlutterMacOS

// macOS runs one copy of the app and gives it what is opened with it, also
// what it starts with, through FlutterAppDelegate's application(_:open:),
// which hands the URLs to this plugin. The ones it starts with arrive just
// before the app finishes launching, which can be after Dart first asks for
// them ("launchPaths"), so that answer waits for
// didFinishLaunchingNotification. AppKit may hand the same launch path over
// twice: it is kept once. Later ones are held until Dart listens ("watch"),
// then sent as "openPaths".
public final class FeatureOpenWithPlugin: NSObject, FlutterPlugin,
  FlutterAppLifecycleDelegate
{
  private let channel: FlutterMethodChannel
  private var launchPaths: [String] = []
  private var pendingPaths: [String] = []
  private var launchFinished = false
  private var launchAnswer: FlutterResult?
  private var launchAsked = false
  private var dartWatching = false

  init(channel: FlutterMethodChannel) {
    self.channel = channel
  }

  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "feature_open_with", binaryMessenger: registrar.messenger)
    let instance = FeatureOpenWithPlugin(channel: channel)
    registrar.addMethodCallDelegate(instance, channel: channel)
    registrar.addApplicationDelegate(instance)
    NotificationCenter.default.addObserver(
      instance, selector: #selector(finishLaunching),
      name: NSApplication.didFinishLaunchingNotification, object: nil)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "launchPaths":
      if launchFinished {
        answerLaunchPaths(result)
      } else {
        launchAnswer = result
      }
    case "watch":
      dartWatching = true
      result(nil)
      sendPendingPaths()
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  @objc(handleOpenURLs:)
  public func handleOpen(_ urls: [URL]) -> Bool {
    let files = urls.filter { $0.isFileURL }
    if files.isEmpty { return false }

    open(files.map { $0.path })
    return files.count == urls.count
  }

  @objc private func finishLaunching() {
    launchFinished = true
    if let answer = launchAnswer {
      launchAnswer = nil
      answerLaunchPaths(answer)
    }
  }

  private func open(_ paths: [String]) {
    let known = Set(launchPaths + pendingPaths)
    let paths = paths.filter { !known.contains($0) }
    if paths.isEmpty { return }

    if launchAsked {
      pendingPaths.append(contentsOf: paths)
      NSApp.activate(ignoringOtherApps: true)
      sendPendingPaths()
    } else {
      launchPaths.append(contentsOf: paths)
    }
  }

  private func answerLaunchPaths(_ result: FlutterResult) {
    launchAsked = true
    result(pathsValue(launchPaths))
    launchPaths.removeAll()
  }

  private func sendPendingPaths() {
    guard dartWatching, !pendingPaths.isEmpty else { return }
    channel.invokeMethod("openPaths", arguments: pathsValue(pendingPaths))
    pendingPaths.removeAll()
  }

  private func pathsValue(_ paths: [String]) -> [[String: Any]] {
    return paths.map { path in
      var isFolder: ObjCBool = false
      FileManager.default.fileExists(atPath: path, isDirectory: &isFolder)
      return ["path": path, "folder": isFolder.boolValue]
    }
  }
}
