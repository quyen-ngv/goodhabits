import ActivityKit
import Flutter
import UIKit
import WidgetKit

/// The Flutter side of everything shown outside the app: the Home Screen
/// and Lock Screen widgets, and the countdown in the Dynamic Island while
/// an app is open "anyway".
final class SurfacesPlugin: NSObject {
  private static var instance: SurfacesPlugin?

  static func register(messenger: FlutterBinaryMessenger) {
    let plugin = SurfacesPlugin()
    let channel = FlutterMethodChannel(name: "companion/surfaces", binaryMessenger: messenger)
    channel.setMethodCallHandler(plugin.handle)
    plugin.channel = channel
    FlutterMethodChannel(name: "companion/lock", binaryMessenger: messenger)
      .setMethodCallHandler(plugin.handleLock)
    NotificationCenter.default.addObserver(
      plugin,
      selector: #selector(passLaunchOn),
      name: SurfaceStore.launchArrived,
      object: nil
    )
    NotificationCenter.default.addObserver(
      plugin,
      selector: #selector(passFocusStopOn),
      name: SurfaceStore.focusStopped,
      object: nil
    )
    NotificationCenter.default.addObserver(
      plugin,
      selector: #selector(endFinishedPasses),
      name: UIApplication.didBecomeActiveNotification,
      object: nil
    )
    instance = plugin
  }

  /// Nothing runs when a pass is over, so a countdown that reached zero
  /// stays (marked as done) until the app is next opened and clears it.
  @objc private func endFinishedPasses() {
    if #available(iOS 16.2, *) {
      PassActivity.end(onlyFinished: true)
      FocusActivity.end(onlyFinished: true)
    }
    // A button outside the app may have been pressed before the engine
    // was listening.
    passLaunchOn()
  }

  private var channel: FlutterMethodChannel?

  /// Tells the running app what a button outside it asked for. Before the
  /// app listens, the action waits to be asked for with `takeLaunchAction`.
  @objc private func passLaunchOn() {
    DispatchQueue.main.async {
      guard UIApplication.shared.applicationState != .background,
        let channel = self.channel, let action = SurfaceStore.takeLaunch()
      else { return }
      channel.invokeMethod("onLaunchAction", arguments: action)
    }
  }

  /// Tells a running app at once that the session was stopped outside it,
  /// before its own timer can count it. In the background too: nothing is
  /// drawn. The app then asks with `takeFocusStop`.
  @objc private func passFocusStopOn() {
    DispatchQueue.main.async {
      self.channel?.invokeMethod("onFocusStop", arguments: nil)
    }
  }

  /// The picture for the lock screen. An app may not put it there itself;
  /// the layers are kept for the action in the Shortcuts app.
  private func handleLock(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "canSet":
      result(false)
    case "save":
      result(LockPicture.save(call.arguments as? [String: Any] ?? [:]))
    case "clear":
      LockPicture.clear()
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let arguments = call.arguments as? [String: Any] ?? [:]
    switch call.method {
    case "updateWidget":
      SurfaceStore.save(
        SurfaceContent(arguments),
        image: (arguments["image"] as? FlutterStandardTypedData)?.data,
        imageNext: (arguments["imageNext"] as? FlutterStandardTypedData)?.data
      )
      // The scenery of the home screen for each part of the day.
      if let scenes = arguments["scenes"] as? [String: FlutterStandardTypedData] {
        for (phase, picture) in scenes {
          SurfaceStore.saveScene(picture.data, phase: phase)
        }
      }
      WidgetCenter.shared.reloadAllTimelines()
      if #available(iOS 16.2, *) {
        Task { await DayActivity.sync(SurfaceStore.load()) }
      }
      result(nil)

    case "takeWidgetTicks":
      result(SurfaceStore.takeTicks())

    case "takeLaunchAction":
      result(SurfaceStore.takeLaunch())

    case "takeFocusStop":
      result(SurfaceStore.takeFocusStop())

    case "setFocusUntil":
      // 0 lets the paused apps go again.
      let millis = (arguments["until"] as? NSNumber)?.doubleValue ?? 0
      let until = millis > 0 ? Date(timeIntervalSince1970: millis / 1000) : nil
      BlockerStore.setFocusUntil(until)
      if #available(iOS 16.2, *) {
        if let until {
          FocusActivity.start(endsAt: until)
        } else {
          FocusActivity.end(onlyFinished: false)
        }
      }
      result(nil)

    case "isScreenOn":
      // iOS does not say whether the app was left for another app or the
      // phone was locked. Not knowing counts as locked, so a session is
      // never ended by mistake; the paused apps stay shut by the shield
      // for as long as the session runs.
      result(false)

    case "startPass":
      if #available(iOS 16.2, *),
        let millis = (arguments["endsAt"] as? NSNumber)?.doubleValue
      {
        PassActivity.start(
          attributes: PassAttributes(
            title: arguments["title"] as? String ?? "",
            body: arguments["body"] as? String ?? "",
            name: arguments["name"] as? String ?? "",
            minutes: (arguments["minutes"] as? NSNumber)?.intValue ?? 5
          ),
          endsAt: Date(timeIntervalSince1970: millis / 1000)
        )
      }
      result(nil)

    case "takeQuickEntries":
      result(QuickEntryQueue.take())

    case "endPass":
      if #available(iOS 16.2, *) { PassActivity.end(onlyFinished: false) }
      result(nil)

    default:
      result(FlutterMethodNotImplemented)
    }
  }
}

@available(iOS 16.2, *)
private enum PassActivity {
  /// Replaces any earlier countdown. Does nothing where Live Activities are
  /// switched off or the app is not in front (the system refuses then).
  static func start(attributes: PassAttributes, endsAt: Date) {
    guard ActivityAuthorizationInfo().areActivitiesEnabled, endsAt > Date() else { return }
    Task {
      for activity in Activity<PassAttributes>.activities {
        await activity.end(nil, dismissalPolicy: .immediate)
      }
      do {
        _ = try Activity<PassAttributes>.request(
          attributes: attributes,
          content: ActivityContent(
            state: PassAttributes.ContentState(endsAt: endsAt),
            staleDate: endsAt,
            relevanceScore: SurfaceConfig.countdownRelevance
          ),
          pushType: nil
        )
      } catch {
        NSLog("Companion: could not start the pass countdown: \(error)")
      }
    }
  }

  static func end(onlyFinished: Bool) {
    Task {
      let now = Date()
      for activity in Activity<PassAttributes>.activities
      where !onlyFinished || activity.content.state.endsAt <= now {
        await activity.end(nil, dismissalPolicy: .immediate)
      }
    }
  }
}

@available(iOS 16.2, *)
private enum FocusActivity {
  /// Replaces any earlier session. The words come from what the app last
  /// published, in its language.
  static func start(endsAt: Date) {
    guard ActivityAuthorizationInfo().areActivitiesEnabled, endsAt > Date() else { return }
    Task {
      for activity in Activity<FocusAttributes>.activities {
        // The same session, asked for again when the app came back.
        if abs(activity.content.state.endsAt.timeIntervalSince(endsAt)) < 2 { return }
        await activity.end(nil, dismissalPolicy: .immediate)
      }
      do {
        _ = try Activity<FocusAttributes>.request(
          attributes: FocusAttributes(
            title: SurfaceStore.label("focusTitle", "Focus"),
            body: SurfaceStore.label("focusBody", ""),
            doneText: SurfaceStore.label("focusDone", "Session finished"),
            startedAt: Date()
          ),
          content: ActivityContent(
            state: FocusAttributes.ContentState(endsAt: endsAt, isDone: false),
            // Nothing runs when the time is up; the system marks it stale
            // and the activity then shows that the session is over.
            staleDate: endsAt,
            relevanceScore: SurfaceConfig.countdownRelevance
          ),
          pushType: nil
        )
      } catch {
        NSLog("Socius: could not start the focus activity: \(error)")
      }
    }
  }

  static func end(onlyFinished: Bool) {
    Task {
      let now = Date()
      for activity in Activity<FocusAttributes>.activities
      where !onlyFinished || activity.content.state.endsAt <= now {
        await activity.end(nil, dismissalPolicy: .immediate)
      }
    }
  }
}
