import ActivityKit
import AppIntents
import Foundation
import UIKit
import UserNotifications
import WidgetKit

// Shared by the app and the widget extension. Kept apart from
// BlockerShared.swift so the widget does not pull in the Screen Time
// frameworks, which need an entitlement it has no use for.

enum SurfaceConfig {
  /// Must match the App Group in every target's `.entitlements` file (and
  /// `BlockerConfig.appGroup`).
  static let appGroup = "group.com.luxofons.socius"

  /// One JSON blob with the texts of the widget.
  static let contentKey = "surfaces.widget"

  /// The companion as it looks on the day the content belongs to, and as it
  /// looks once that day is over (its plant is a seed again).
  static let imageFile = "surfaces_companion.png"
  static let imageNextFile = "surfaces_companion_next.png"

  /// Only one activity of an app is in the Dynamic Island: a countdown, and
  /// today's list when nothing counts down.
  static let dayRelevance: Double = 10
  static let countdownRelevance: Double = 100
}

/// What the Flutter side last published for the widgets, already in the
/// language the app is using.
struct SurfaceContent: Codable {
  /// The day `title` and `items` belong to, yyyy-MM-dd in local time.
  var day: String
  var name: String
  var title: String

  /// The headline once `day` is over and the app has not been opened yet.
  var titleNext: String
  var items: [String]

  /// Habits are all open again once `day` is over.
  var habits: [String]
  var footer: String
  var emptyText: String

  // Added later, so a blob saved by an earlier version still reads.

  /// The task behind each of `items`, to tick one off outside the app.
  var itemIds: [Int]?

  /// The headline for each number of items still open, from none upwards.
  var titles: [String]?
  var spendToday: String?
  var spendMonth: String?

  /// Words for the widgets and activities, in the app's language.
  var labels: [String: String]?
  var done: Int?
  var total: Int?

  /// Whether today's list is kept on the Lock Screen and in the Dynamic
  /// Island.
  var live: Bool?

  /// Today's numbers about the paused apps: "walks", "opens",
  /// "waitedSeconds", "savedMinutes" and "openItems".
  var guardNumbers: [String: Int]?

  init(_ raw: [String: Any]) {
    day = raw["day"] as? String ?? ""
    name = raw["name"] as? String ?? ""
    title = raw["title"] as? String ?? ""
    titleNext = raw["titleNext"] as? String ?? ""
    items = raw["items"] as? [String] ?? []
    habits = raw["habits"] as? [String] ?? []
    footer = raw["footer"] as? String ?? ""
    emptyText = raw["emptyText"] as? String ?? ""
    itemIds = (raw["itemIds"] as? [NSNumber])?.map(\.intValue)
    titles = raw["titles"] as? [String]
    spendToday = raw["spendToday"] as? String
    spendMonth = raw["spendMonth"] as? String
    labels = raw["labels"] as? [String: String]
    done = (raw["done"] as? NSNumber)?.intValue
    total = (raw["total"] as? NSNumber)?.intValue
    live = raw["live"] as? Bool
    guardNumbers = (raw["guard"] as? [String: Any])?.compactMapValues {
      ($0 as? NSNumber)?.intValue
    }
  }

  /// What to show at [date]: the day's own list, or the next day's start.
  func snapshot(at date: Date) -> SurfaceSnapshot {
    let isNext = !day.isEmpty && SurfaceStore.dayKey(date) > day
    if isNext {
      return SurfaceSnapshot(
        name: name,
        title: titleNext,
        lines: habits,
        ids: [],
        // The footer speaks about the day that is over.
        footer: "",
        emptyText: emptyText,
        isNext: true,
        done: 0,
        total: habits.count
      )
    }
    // What was ticked off outside the app since it last published is
    // already gone from the list here.
    let ticked = SurfaceStore.ticked(on: day)
    let known = itemIds ?? []
    var lines: [String] = []
    var ids: [Int] = []
    for (index, line) in items.enumerated() {
      let id = index < known.count ? known[index] : -1
      if id >= 0 && ticked.contains(id) { continue }
      lines.append(line)
      ids.append(id)
    }
    let tickedHere = items.count - lines.count
    var headline = title
    if tickedHere > 0, let titles, !titles.isEmpty {
      // `titles[n]` is the headline with n items open; the last one is the
      // headline the app published.
      headline = titles[max(0, titles.count - 1 - tickedHere)]
    }
    let all = total ?? items.count
    return SurfaceSnapshot(
      name: name,
      title: headline,
      lines: lines,
      ids: ids,
      footer: footer,
      emptyText: emptyText,
      isNext: false,
      done: min(all, (done ?? 0) + tickedHere),
      total: all
    )
  }
}

struct SurfaceSnapshot {
  var name: String
  var title: String
  var lines: [String]

  /// The task behind each line, or -1 where it is not known.
  var ids: [Int]
  var footer: String
  var emptyText: String
  var isNext: Bool
  var done: Int
  var total: Int

  /// Shown before the app has published anything.
  static let blank = SurfaceSnapshot(
    name: "Socius", title: "Socius", lines: [], ids: [], footer: "", emptyText: "",
    isNext: false, done: 0, total: 0)
}

enum SurfaceStore {
  private static let defaults = UserDefaults(suiteName: SurfaceConfig.appGroup) ?? .standard

  private static func fileURL(_ name: String) -> URL? {
    FileManager.default
      .containerURL(forSecurityApplicationGroupIdentifier: SurfaceConfig.appGroup)?
      .appendingPathComponent(name)
  }

  static func save(_ content: SurfaceContent, image: Data?, imageNext: Data?) {
    if let data = try? JSONEncoder().encode(content) {
      defaults.set(data, forKey: SurfaceConfig.contentKey)
    }
    write(image, to: SurfaceConfig.imageFile)
    write(imageNext, to: SurfaceConfig.imageNextFile)
    // The app took the ticks made outside it before it published, so its
    // list is the truth again.
    defaults.removeObject(forKey: tickedKey)
  }

  // MARK: Ticking an item off outside the app

  private static let tickedKey = "surfaces.ticked"
  private static let pendingTicksKey = "surfaces.ticks"

  /// The tasks ticked off outside the app on [day] since it last published.
  static func ticked(on day: String) -> Set<Int> {
    guard let stored = defaults.dictionary(forKey: tickedKey),
      stored["day"] as? String == day,
      let ids = stored["ids"] as? [Int]
    else { return [] }
    return Set(ids)
  }

  /// Ticks [id] off: it leaves the widgets at once, and waits for the app
  /// to write it down when it is next opened.
  static func tick(_ id: Int) {
    guard id >= 0 else { return }
    let day = load()?.day ?? dayKey(Date())
    var ids = ticked(on: day)
    ids.insert(id)
    let stored: [String: Any] = ["day": day, "ids": Array(ids)]
    defaults.set(stored, forKey: tickedKey)
    var pending = defaults.array(forKey: pendingTicksKey) as? [Int] ?? []
    if !pending.contains(id) { pending.append(id) }
    defaults.set(pending, forKey: pendingTicksKey)
  }

  /// The ticks the app has not written down yet, which are then forgotten.
  static func takeTicks() -> [Int] {
    let pending = defaults.array(forKey: pendingTicksKey) as? [Int] ?? []
    defaults.removeObject(forKey: pendingTicksKey)
    return pending
  }

  /// A word for the widgets in the app's language, or [fallback] before
  /// the app has published any.
  static func label(_ key: String, _ fallback: String) -> String {
    let text = load()?.labels?[key] ?? ""
    return text.isEmpty ? fallback : text
  }

  // MARK: What a button outside the app asked it to open

  private static let launchKey = "surfaces.launch"

  /// Posted in the app when a button outside it asked for something.
  static let launchArrived = Notification.Name("socius.launchArrived")

  static func putLaunch(_ action: String) {
    let stored: [String: Any] = ["action": action, "at": Date().timeIntervalSince1970]
    defaults.set(stored, forKey: launchKey)
  }

  /// The action asked for in the last minute, once.
  static func takeLaunch() -> String? {
    guard let stored = defaults.dictionary(forKey: launchKey) else { return nil }
    defaults.removeObject(forKey: launchKey)
    guard let action = stored["action"] as? String, let at = stored["at"] as? Double,
      Date().timeIntervalSince1970 - at < 60
    else { return nil }
    return action
  }

  // MARK: Stopping a focus session outside the app

  private static let focusStopKey = "surfaces.focusStop"

  /// Posted in the app when the session was stopped outside it.
  static let focusStopped = Notification.Name("socius.focusStopped")

  static func putFocusStop() {
    defaults.set(true, forKey: focusStopKey)
  }

  /// Whether the session was stopped outside the app, once.
  static func takeFocusStop() -> Bool {
    let stopped = defaults.bool(forKey: focusStopKey)
    defaults.removeObject(forKey: focusStopKey)
    return stopped
  }

  private static func write(_ data: Data?, to name: String) {
    guard let data, !data.isEmpty, let url = fileURL(name) else { return }
    try? data.write(to: url, options: .atomic)
  }

  static func load() -> SurfaceContent? {
    guard let data = defaults.data(forKey: SurfaceConfig.contentKey) else { return nil }
    return try? JSONDecoder().decode(SurfaceContent.self, from: data)
  }

  static func image(next: Bool) -> UIImage? {
    let name = next ? SurfaceConfig.imageNextFile : SurfaceConfig.imageFile
    guard let url = fileURL(name) else { return nil }
    return UIImage(contentsOfFile: url.path)
  }

  /// The part of the day at [date], named as the Dart side names it.
  static func phase(at date: Date) -> String {
    switch Calendar.current.component(.hour, from: date) {
    case 5..<11: return "morning"
    case 11..<17: return "day"
    case 17..<21: return "evening"
    default: return "night"
    }
  }

  private static func sceneFile(_ phase: String) -> String { "surfaces_scene_\(phase).png" }

  static func saveScene(_ data: Data, phase: String) {
    // Only the four names the app knows become file names.
    guard ["morning", "day", "evening", "night"].contains(phase) else { return }
    write(data, to: sceneFile(phase))
  }

  /// The scenery the app drew for the part of the day at [date], if any.
  static func scene(at date: Date) -> UIImage? {
    guard let url = fileURL(sceneFile(phase(at: date))) else { return nil }
    return UIImage(contentsOfFile: url.path)
  }

  /// Minutes the chosen apps were used on the day of [date], as far as the
  /// system said; nil while it has never said anything. Kept by
  /// `BlockerStore.noteUsage`, which this file does not know.
  static func usedMinutes(on date: Date) -> Int? {
    guard let days = defaults.dictionary(forKey: "usageMinutes") as? [String: Int],
      !days.isEmpty
    else { return nil }
    return days[dayKey(date)] ?? 0
  }

  // Same form as `dayKey` on the Dart side: yyyy-MM-dd in local time. The
  // phone's own calendar may count other years (Japanese, Buddhist).
  static func dayKey(_ date: Date) -> String {
    let parts = Calendar(identifier: .gregorian).dateComponents([.year, .month, .day], from: date)
    return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
  }
}

/// The few minutes an app is open after "open anyway", shown on the Lock
/// Screen and in the Dynamic Island so the time left is seen without
/// leaving the app.
@available(iOS 16.2, *)
struct PassAttributes: ActivityAttributes {
  struct ContentState: Codable, Hashable {
    var endsAt: Date
  }

  var title: String
  var body: String
  var name: String
  var minutes: Int
}

// MARK: Today, on the Lock Screen and in the Dynamic Island

/// What is left of today's list, kept in sight while something is open.
@available(iOS 16.2, *)
struct DayAttributes: ActivityAttributes {
  struct ContentState: Codable, Hashable {
    var title: String
    var done: Int
    var total: Int

    /// The next open item and the task behind it (-1 when not known).
    var next: String
    var nextId: Int
  }

  var name: String
}

/// A focus session: the time left, and that it is over.
@available(iOS 16.2, *)
struct FocusAttributes: ActivityAttributes {
  struct ContentState: Codable, Hashable {
    var endsAt: Date
    var isDone: Bool
  }

  var title: String
  var body: String
  var doneText: String
  var startedAt: Date
}

@available(iOS 16.2, *)
enum DayActivity {
  static func state(of content: SurfaceContent, at date: Date) -> DayAttributes.ContentState {
    let snapshot = content.snapshot(at: date)
    return DayAttributes.ContentState(
      title: snapshot.title,
      done: snapshot.done,
      total: snapshot.total,
      next: snapshot.lines.first ?? "",
      nextId: snapshot.ids.first ?? -1
    )
  }

  /// Starts, brings up to date or ends the activity, as [content] says.
  /// Starting only works while the app is in front; the system refuses it
  /// otherwise, and the next time the app is opened tries again.
  static func sync(_ content: SurfaceContent?) async {
    // One that was ended and is only waiting to leave the Lock Screen is
    // still listed; it can no longer be brought up to date.
    let all = Activity<DayAttributes>.activities
    let running = all.filter { $0.activityState == .active || $0.activityState == .stale }
    let now = Date()
    guard let content, content.live == true, content.day == SurfaceStore.dayKey(now),
      (content.total ?? 0) > 0
    else {
      for activity in all { await activity.end(nil, dismissalPolicy: .immediate) }
      return
    }
    let state = Self.state(of: content, at: now)
    let today = Calendar.current.startOfDay(for: now)
    // A day is not always 24 hours long.
    let midnight =
      Calendar.current.date(byAdding: .day, value: 1, to: today)
      ?? today.addingTimeInterval(24 * 60 * 60)
    // A running countdown goes before it in the Dynamic Island.
    let update = ActivityContent(
      state: state, staleDate: midnight, relevanceScore: SurfaceConfig.dayRelevance)
    if state.done >= state.total {
      // The finished day stays in sight for a little while, then goes.
      for activity in running {
        await activity.end(update, dismissalPolicy: .after(now.addingTimeInterval(15 * 60)))
      }
      return
    }
    if let first = running.first {
      await first.update(update)
      for extra in running.dropFirst() {
        await extra.end(nil, dismissalPolicy: .immediate)
      }
      return
    }
    guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
    for old in all where old.activityState == .ended {
      await old.end(nil, dismissalPolicy: .immediate)
    }
    do {
      _ = try Activity<DayAttributes>.request(
        attributes: DayAttributes(name: content.name),
        content: update,
        pushType: nil
      )
    } catch {
      NSLog("Socius: could not start today's activity: \(error)")
    }
  }
}

// MARK: Buttons outside the app

/// Opens the app on one thing: "expense" or "todo". Used
/// by the buttons on widgets, in the Dynamic Island and in Control Center.
@available(iOS 17.0, *)
struct OpenSociusIntent: LiveActivityIntent {
  static var title: LocalizedStringResource = "Open Socius"
  static var openAppWhenRun: Bool = true
  static var isDiscoverable: Bool = false

  @Parameter(title: "Action")
  var action: String

  init() {}

  init(_ action: String) {
    self.action = action
  }

  func perform() async throws -> some IntentResult {
    SurfaceStore.putLaunch(action)
    await MainActor.run {
      NotificationCenter.default.post(name: SurfaceStore.launchArrived, object: nil)
    }
    return .result()
  }
}

/// Ticks one item of today's list off without opening the app.
@available(iOS 17.0, *)
struct TickItemIntent: LiveActivityIntent {
  static var title: LocalizedStringResource = "Tick off"
  static var openAppWhenRun: Bool = false
  static var isDiscoverable: Bool = false

  @Parameter(title: "Item")
  var item: Int

  init() {}

  init(_ item: Int) {
    self.item = item
  }

  func perform() async throws -> some IntentResult {
    SurfaceStore.tick(item)
    WidgetCenter.shared.reloadAllTimelines()
    await DayActivity.sync(SurfaceStore.load())
    return .result()
  }
}

/// Ends the running focus session from the Lock Screen or the Dynamic
/// Island. The system runs it in the app's process, without opening the app.
@available(iOS 17.0, *)
struct StopFocusIntent: LiveActivityIntent {
  static var title: LocalizedStringResource = "Stop focus session"
  static var openAppWhenRun: Bool = false
  static var isDiscoverable: Bool = false

  func perform() async throws -> some IntentResult {
    SurfaceStore.putFocusStop()
    // The widget extension has no BlockerShared.swift and never runs this;
    // its build settings define WIDGET_EXTENSION.
    #if !WIDGET_EXTENSION
      BlockerStore.setFocusUntil(nil)
      Self.forgetSession()
    #endif
    for activity in Activity<FocusAttributes>.activities {
      await activity.end(nil, dismissalPolicy: .immediate)
    }
    await MainActor.run {
      NotificationCenter.default.post(name: SurfaceStore.focusStopped, object: nil)
    }
    return .result()
  }

  #if !WIDGET_EXTENSION
    /// The app may not run again before the session would have ended, so
    /// what would count it or announce its end is taken back here. The names
    /// are those of `FocusViewModel` (behind shared_preferences' "flutter."
    /// prefix) and the id of the end notice in `ReminderService`.
    private static func forgetSession() {
      UserDefaults.standard.removeObject(forKey: "flutter.focus_ends_at")
      UserDefaults.standard.removeObject(forKey: "flutter.focus_minutes")
      UNUserNotificationCenter.current()
        .removePendingNotificationRequests(withIdentifiers: ["999998"])
    }
  #endif
}
