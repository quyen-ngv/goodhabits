import AppIntents
import Flutter
import LocalAuthentication
import SwiftUI
import UIKit

#if canImport(AlarmKit)
  import AlarmKit
#endif

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    keepPhotosOutOfBackups()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  /// Photos of papers and bills stay on the phone: their folders are left
  /// out of iCloud and computer backups.
  private func keepPhotosOutOfBackups() {
    let files = FileManager.default
    guard let documents = files.urls(for: .documentDirectory, in: .userDomainMask).first
    else { return }
    for name in ["wallet", "expenses"] {
      var folder = documents.appendingPathComponent(name, isDirectory: true)
      try? files.createDirectory(at: folder, withIntermediateDirectories: true)
      var values = URLResourceValues()
      values.isExcludedFromBackup = true
      try? folder.setResourceValues(values)
    }
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    BlockerPlugin.register(messenger: engineBridge.applicationRegistrar.messenger())
    SurfacesPlugin.register(messenger: engineBridge.applicationRegistrar.messenger())
    AuthPlugin.register(messenger: engineBridge.applicationRegistrar.messenger())
    AlarmPlugin.register(messenger: engineBridge.applicationRegistrar.messenger())
  }
}

/// Asks for Face ID, Touch ID or the passcode before the papers show.
enum AuthPlugin {
  static func register(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "companion/auth", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "authenticate":
        authenticate(reason: call.arguments as? String ?? "", result: result)
      case "setPrivate":
        // The app covers the papers itself when it leaves the front.
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  /// True when the owner was recognised, and when the phone has no passcode
  /// at all, since there is then nothing to ask for.
  private static func authenticate(reason: String, result: @escaping FlutterResult) {
    let context = LAContext()
    var error: NSError?
    guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else {
      result((error as? LAError)?.code == .passcodeNotSet)
      return
    }
    context.evaluatePolicy(
      .deviceOwnerAuthentication,
      localizedReason: reason.isEmpty ? " " : reason
    ) { isOwner, _ in
      DispatchQueue.main.async { result(isOwner) }
    }
  }
}

// MARK: Alarms

/// Alarms rung by the system itself (AlarmKit, from iOS 26): they sound
/// through silent mode and a Focus and show on the Lock Screen and in the
/// Dynamic Island. Where that is missing or not allowed, `setAlarm`
/// answers false and the Flutter side rings with a notification instead.
///
/// The system's own Stop button always quiets an alarm; the second button
/// opens the app on the alarm's task, where the usual way to turn it off
/// and the "are you up?" check go on.
enum AlarmPlugin {
  private static var channel: FlutterMethodChannel?
  private static let openedKey = "alarms.opened"
  static let opened = Notification.Name("socius.alarmOpened")

  static func register(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "companion/alarms", binaryMessenger: messenger)
    self.channel = channel
    channel.setMethodCallHandler { call, result in
      let arguments = call.arguments as? [String: Any] ?? [:]
      switch call.method {
      case "setAlarm":
        #if canImport(AlarmKit)
          if #available(iOS 26.0, *) {
            Task { @MainActor in result(await SystemAlarms.set(arguments)) }
            return
          }
        #endif
        result(false)
      case "cancelAlarm":
        #if canImport(AlarmKit)
          if #available(iOS 26.0, *), let task = (arguments["taskId"] as? NSNumber)?.intValue {
            SystemAlarms.cancel(task: task)
          }
        #endif
        result(nil)
      case "ringingAlarm":
        if let task = takeOpened() {
          result(["taskId": task])
          return
        }
        #if canImport(AlarmKit)
          if #available(iOS 26.0, *), let task = SystemAlarms.ringingTask() {
            result(["taskId": task])
            return
          }
        #endif
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    NotificationCenter.default.addObserver(forName: opened, object: nil, queue: .main) { _ in
      guard let task = takeOpened() else { return }
      channel.invokeMethod("onAlarm", arguments: task)
    }
  }

  /// Remembers that the alarm of [task] was opened from its alert, for the
  /// moment the Flutter side is listening.
  static func putOpened(_ task: Int) {
    let stored: [String: Any] = ["task": task, "at": Date().timeIntervalSince1970]
    UserDefaults.standard.set(stored, forKey: openedKey)
  }

  private static func takeOpened() -> Int? {
    guard let stored = UserDefaults.standard.dictionary(forKey: openedKey) else { return nil }
    UserDefaults.standard.removeObject(forKey: openedKey)
    guard let task = stored["task"] as? Int, let at = stored["at"] as? Double,
      Date().timeIntervalSince1970 - at < 15 * 60
    else { return nil }
    return task
  }
}

/// Opens the app on the task whose alarm is ringing.
@available(iOS 17.0, *)
struct OpenAlarmIntent: LiveActivityIntent {
  static var title: LocalizedStringResource = "Open the alarm"
  static var openAppWhenRun: Bool = true
  static var isDiscoverable: Bool = false

  @Parameter(title: "Task")
  var task: Int

  init() {}

  init(task: Int) {
    self.task = task
  }

  func perform() async throws -> some IntentResult {
    AlarmPlugin.putOpened(task)
    await MainActor.run {
      NotificationCenter.default.post(name: AlarmPlugin.opened, object: nil)
    }
    return .result()
  }
}

#if canImport(AlarmKit)
  @available(iOS 26.0, *)
  struct SociusAlarmMetadata: AlarmMetadata {}

  @available(iOS 26.0, *)
  enum SystemAlarms {
    /// One alarm per task, so setting it again replaces it. The task is
    /// written into the id and read back from it.
    private static func id(task: Int) -> UUID {
      UUID(uuidString: String(format: "50C105A1-0000-4000-8000-%012d", task)) ?? UUID()
    }

    private static func task(of id: UUID) -> Int? {
      let text = id.uuidString
      guard text.hasPrefix("50C105A1-0000-4000-8000-") else { return nil }
      return Int(text.suffix(12))
    }

    /// True when the system took the alarm.
    static func set(_ arguments: [String: Any]) async -> Bool {
      guard let task = (arguments["taskId"] as? NSNumber)?.intValue,
        let minutes = (arguments["minutes"] as? NSNumber)?.intValue,
        // Days left out by hand cannot be told to the system; those alarms
        // stay notifications.
        arguments["hasSkipDays"] as? Bool != true
      else { return false }
      do {
        let manager = AlarmManager.shared
        if manager.authorizationState == .notDetermined {
          _ = try await manager.requestAuthorization()
        }
        guard manager.authorizationState == .authorized else { return false }

        let schedule: Alarm.Schedule
        if let millis = (arguments["onDay"] as? NSNumber)?.doubleValue {
          let day = Calendar.current.startOfDay(for: Date(timeIntervalSince1970: millis / 1000))
          // By the clock: on the day it changes, minutes since midnight are
          // an hour off.
          guard
            let date = Calendar.current.date(
              bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: day),
            date > Date()
          else { return false }
          schedule = .fixed(date)
        } else {
          let days = (arguments["weekdays"] as? [NSNumber])?.map(\.intValue) ?? []
          let all: [Locale.Weekday] = [
            .monday, .tuesday, .wednesday, .thursday, .friday, .saturday, .sunday,
          ]
          let chosen = days.isEmpty ? all : days.filter { (1...7).contains($0) }.map { all[$0 - 1] }
          schedule = .relative(
            .init(
              time: .init(hour: minutes / 60, minute: minutes % 60),
              repeats: .weekly(chosen)
            )
          )
        }

        let alert = AlarmPresentation.Alert(
          title: LocalizedStringResource(stringLiteral: arguments["title"] as? String ?? "Socius"),
          stopButton: AlarmButton(
            text: LocalizedStringResource(stringLiteral: arguments["stop"] as? String ?? "Stop"),
            textColor: .white,
            systemImageName: "stop.circle"
          ),
          secondaryButton: AlarmButton(
            text: LocalizedStringResource(stringLiteral: arguments["open"] as? String ?? "Open"),
            textColor: .white,
            systemImageName: "arrow.up.forward.app"
          ),
          secondaryButtonBehavior: .custom
        )
        let attributes = AlarmAttributes<SociusAlarmMetadata>(
          presentation: AlarmPresentation(alert: alert),
          tintColor: Color(red: 0.30, green: 0.85, blue: 0.55)
        )
        let configuration = AlarmManager.AlarmConfiguration<SociusAlarmMetadata>(
          schedule: schedule,
          attributes: attributes,
          secondaryIntent: OpenAlarmIntent(task: task)
        )
        try? manager.cancel(id: id(task: task))
        _ = try await manager.schedule(id: id(task: task), configuration: configuration)
        return true
      } catch {
        NSLog("Socius: the system alarm was not set: \(error)")
        return false
      }
    }

    static func cancel(task: Int) {
      try? AlarmManager.shared.cancel(id: id(task: task))
    }

    /// The task whose alarm is sounding now, if any.
    static func ringingTask() -> Int? {
      guard let alarms = try? AlarmManager.shared.alarms else { return nil }
      return alarms.first { $0.state == .alerting }.flatMap { task(of: $0.id) }
    }
  }
#endif
