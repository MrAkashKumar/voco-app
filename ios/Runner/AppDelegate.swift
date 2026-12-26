import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let channel = FlutterMethodChannel(
      name: "voco/device", binaryMessenger: engineBridge.applicationRegistrar.messenger())
    channel.setMethodCallHandler { call, result in
      do {
        switch call.method {
        case "prepare":
          try Self.excludePracticeDataFromBackup()
          result(nil)
        case "freeBytes":
          let attributes = try FileManager.default.attributesOfFileSystem(forPath: NSHomeDirectory())
          guard let bytes = attributes[.systemFreeSize] as? NSNumber else {
            result(FlutterError(code: "storage", message: "Space unavailable.", details: nil))
            return
          }
          result(bytes.int64Value)
        case "settings":
          Self.openSettings(result)
        default:
          result(FlutterMethodNotImplemented)
        }
      } catch {
        result(FlutterError(code: "storage", message: error.localizedDescription, details: nil))
      }
    }
  }

  private static func excludePracticeDataFromBackup() throws {
    var support = try FileManager.default.url(
      for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
    var values = URLResourceValues()
    values.isExcludedFromBackup = true
    try support.setResourceValues(values)
  }

  private static func openSettings(_ result: @escaping FlutterResult) {
    guard let url = URL(string: UIApplication.openSettingsURLString) else {
      result(FlutterError(code: "settings", message: "Settings unavailable.", details: nil))
      return
    }
    UIApplication.shared.open(url, options: [:]) { opened in
      if opened {
        result(nil)
      } else {
        result(FlutterError(code: "settings", message: "Open Voco in Settings.", details: nil))
      }
    }
  }
}
