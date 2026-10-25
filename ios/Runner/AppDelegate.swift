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
      case "tonight":
        // 1.0.9: one reminder today at the couple's hour while a topic is
        // saved for tonight (no remote push on this build: no paid account).
        center.removePendingNotificationRequests(withIdentifiers: ["atcha.tonight"])
        guard let args = call.arguments as? [String: Any], args["enabled"] as? Bool == true,
              let hour = args["hour"] as? Int else { result(nil); return }
        center.getNotificationSettings { settings in
          guard [.authorized, .provisional, .ephemeral].contains(settings.authorizationStatus) else {
            DispatchQueue.main.async { result(nil) }; return
          }
          var date = Calendar.current.dateComponents([.year, .month, .day], from: Date())
          date.hour = hour
          date.minute = 0
          guard let fire = Calendar.current.date(from: date), fire > Date() else {
            DispatchQueue.main.async { result(nil) }; return
          }
          let content = UNMutableNotificationContent()
          content.title = "Atcha HS"
          content.body = args["body"] as? String ?? "You saved something to talk about tonight."
          content.sound = .default
          content.userInfo = ["kind": "talk_reminder", "target_type": "today"]
          let request = UNNotificationRequest(identifier: "atcha.tonight", content: content,
            trigger: UNCalendarNotificationTrigger(dateMatching: date, repeats: false))
          center.add(request) { error in
            DispatchQueue.main.async {
              result(error.map { FlutterError(code: "tonight", message: $0.localizedDescription, details: nil) })
            }
          }
        }
      case "badge":
        // What waits for you in Atcha, on the icon (in-app state; no push).
        let count = (call.arguments as? [String: Any])?["count"] as? Int ?? 0
        if #available(iOS 16.0, *) {
          center.setBadgeCount(count) { _ in DispatchQueue.main.async { result(nil) } }
        } else {
          DispatchQueue.main.async {
            UIApplication.shared.applicationIconBadgeNumber = count
            result(nil)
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
