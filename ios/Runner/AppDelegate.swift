import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var localChannel: FlutterMethodChannel?
  private var pendingTap: [String: Any]?
  private var dartReady = false

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    UNUserNotificationCenter.current().delegate = self
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    guard let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "AtchaLocalNotifications") else { return }
    let channel = FlutterMethodChannel(name: "app.atcha/local_notifications", binaryMessenger: registrar.messenger())
    localChannel = channel
    channel.setMethodCallHandler { [weak self] call, result in
      let center = UNUserNotificationCenter.current()
      func permission() {
        center.getNotificationSettings { settings in
          let state: String
          switch settings.authorizationStatus {
          case .authorized, .provisional, .ephemeral: state = "granted"
          case .denied: state = "denied"
          case .notDetermined: state = "notDetermined"
          @unknown default: state = "unavailable"
          }
          DispatchQueue.main.async { result(state) }
        }
      }
      switch call.method {
      case "permission": permission()
      case "request":
        center.requestAuthorization(options: [.alert, .badge, .sound]) { _, error in
          if let error = error {
            DispatchQueue.main.async { result(FlutterError(code: "authorization", message: error.localizedDescription, details: nil)) }
          } else { permission() }
        }
      case "settings":
        if let url = URL(string: UIApplication.openSettingsURLString) {
          UIApplication.shared.open(url) { opened in result(opened ? nil : FlutterError(code: "settings", message: "Settings could not open", details: nil)) }
        } else { result(nil) }
      case "initialTap":
        self?.dartReady = true
        result(self?.pendingTap)
        self?.pendingTap = nil
      case "reminder":
        center.removePendingNotificationRequests(withIdentifiers: ["atcha.daily"])
        center.removeDeliveredNotifications(withIdentifiers: ["atcha.daily"])
        guard let args = call.arguments as? [String: Any], args["enabled"] as? Bool == true else { result(nil); return }
        center.getNotificationSettings { settings in
          guard [.authorized, .provisional, .ephemeral].contains(settings.authorizationStatus) else {
            DispatchQueue.main.async { result(nil) }; return
          }
          // The copy comes from the app (its ARB files, in the language chosen there).
          let content = UNMutableNotificationContent()
          content.title = "Atcha HS"
          content.body = args["body"] as? String ?? "A little moment for today's questions?"
          content.sound = .default
          content.userInfo = ["kind": "daily_question", "target_type": "today"]
          var date = DateComponents()
          date.hour = args["hour"] as? Int ?? 20
          date.minute = 0
          let request = UNNotificationRequest(identifier: "atcha.daily", content: content,
            trigger: UNCalendarNotificationTrigger(dateMatching: date, repeats: true))
          center.add(request) { error in
            DispatchQueue.main.async {
              result(error.map { FlutterError(code: "reminder", message: $0.localizedDescription, details: nil) })
            }
          }
        }
      default: result(FlutterMethodNotImplemented)
      }
    }
  }

  override func userNotificationCenter(_ center: UNUserNotificationCenter,
    willPresent notification: UNNotification,
    withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
    completionHandler([.banner, .list, .sound])
  }

  override func userNotificationCenter(_ center: UNUserNotificationCenter,
    didReceive response: UNNotificationResponse,
    withCompletionHandler completionHandler: @escaping () -> Void) {
    let data = response.notification.request.content.userInfo.reduce(into: [String: Any]()) { result, entry in
      if let key = entry.key as? String { result[key] = entry.value }
    }
    if dartReady { localChannel?.invokeMethod("tap", arguments: data) }
    else { pendingTap = data }
    completionHandler()
  }
}
