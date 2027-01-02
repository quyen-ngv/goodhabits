import DeviceActivity
import FamilyControls
import Foundation
import ManagedSettings

// Shared by the app and its three Screen Time extensions. They are separate
// processes, so everything they agree on lives in the App Group and is
// re-derived from it (see `BlockerStore.reconcile`) instead of being passed
// along as events that could be lost.

enum BlockerConfig {
  /// Must match the App Group in every target's `.entitlements` file.
  static let appGroup = "group.com.luxofons.socius"

  static let store = ManagedSettingsStore.Name("companion.blocker")

  /// The user's companion as the widgets show it; `SurfaceConfig.imageFile`
  /// where the app writes it.
  static let companionImage = "surfaces_companion.png"

  /// Ends when the earliest pass runs out.
  static let passEnd = DeviceActivityName("companion.pass.end")

  /// Starts when the earliest pass runs out, in case the end above is missed.
  static let passAfter = DeviceActivityName("companion.pass.after")

  /// The whole day, every day: the system says when the chosen apps have
  /// been used for so many minutes of it.
  static let usage = DeviceActivityName("companion.usage")

  /// The minutes it says so at: close together in the first hour, where a
  /// few minutes matter, then every quarter of an hour up to six hours.
  static let usageMarks = Array(stride(from: 5, through: 60, by: 5))
    + Array(stride(from: 75, through: 360, by: 15))

  /// Days of use kept until the app has read them.
  static let usageDays = 40

  /// One for each set of quiet hours, by its place in the list.
  static func window(_ index: Int) -> DeviceActivityName {
    DeviceActivityName("companion.window.\(index)")
  }

  /// A wait the user started and then walked away from is forgotten.
  static let waitLifetime: TimeInterval = 60

  /// How long after the shield button the app still shows the pause screen.
  static let pendingInterceptLifetime: TimeInterval = 120

  static let maxStoredEvents = 200
}

/// One thing the shield stands in front of, with a text form that can be
/// stored and sent to Flutter and turned back into the same token.
enum BlockTarget {
  case app(ApplicationToken)
  case category(ActivityCategoryToken)
  case site(WebDomainToken)

  var key: String? {
    switch self {
    case .app(let token): return Self.encode("app", token)
    case .category(let token): return Self.encode("cat", token)
    case .site(let token): return Self.encode("web", token)
    }
  }

  init?(key: String) {
    let parts = key.split(separator: ".", maxSplits: 1)
    guard parts.count == 2, let data = Self.decodeBase64URL(String(parts[1])) else {
      return nil
    }
    let decoder = JSONDecoder()
    switch parts[0] {
    case "app":
      guard let token = try? decoder.decode(ApplicationToken.self, from: data) else { return nil }
      self = .app(token)
    case "cat":
      guard let token = try? decoder.decode(ActivityCategoryToken.self, from: data) else {
        return nil
      }
      self = .category(token)
    case "web":
      guard let token = try? decoder.decode(WebDomainToken.self, from: data) else { return nil }
      self = .site(token)
    default:
      return nil
    }
  }

  // Base64 without "+", "/" and "=" so the key is safe inside a route path.
  private static func encode<Token: Encodable>(_ prefix: String, _ token: Token) -> String? {
    guard let data = try? JSONEncoder().encode(token) else { return nil }
    let text = data.base64EncodedString()
      .replacingOccurrences(of: "+", with: "-")
      .replacingOccurrences(of: "/", with: "_")
      .replacingOccurrences(of: "=", with: "")
    return prefix + "." + text
  }

  private static func decodeBase64URL(_ text: String) -> Data? {
    var base64 = text
      .replacingOccurrences(of: "-", with: "+")
      .replacingOccurrences(of: "_", with: "/")
    while base64.count % 4 != 0 { base64.append("=") }
    return Data(base64Encoded: base64)
  }
}

/// Where the user is in "open anyway": the first tap starts a short wait,
/// a tap after it opens the app.
enum WaitState {
  case idle
  case waiting(secondsLeft: Int)
  case ready
}

enum BlockerStore {
  private enum Key {
    static let selection = "selection"
    static let passes = "passes"
    static let scheduledExpiry = "scheduledExpiry"
    static let wait = "wait"
    static let events = "events"
    static let pendingIntercept = "pendingIntercept"
    static let names = "names"
    static let content = "content"
    static let suspended = "suspended"
    static let focusUntil = "focusUntil"
    static let grants = "grants"
    static let windows = "windows"
    static let pausedUntil = "pausedUntil"
    // The widgets read it too: `SurfaceStore.usedMinutes`.
    static let usage = "usageMinutes"
    static let usageFor = "usageFor"
  }

  private static let defaults = UserDefaults(suiteName: BlockerConfig.appGroup) ?? .standard

  // MARK: What the user chose to cut down on

  static func loadSelection() -> FamilyActivitySelection {
    guard let data = defaults.data(forKey: Key.selection),
      let selection = try? PropertyListDecoder().decode(FamilyActivitySelection.self, from: data)
    else {
      return FamilyActivitySelection()
    }
    return selection
  }

  static func saveSelection(_ selection: FamilyActivitySelection) {
    guard let data = try? PropertyListEncoder().encode(selection) else { return }
    defaults.set(data, forKey: Key.selection)
    measureUsage()
  }

  // MARK: How long the chosen apps were used

  /// Asks the system to say, every day, each time the chosen apps have been
  /// used for another of `usageMarks`. It never says more than that, so the
  /// minutes are rough. Does nothing when that is already arranged for the
  /// same apps, because starting again may count the day from now on only.
  static func measureUsage() {
    let chosen = defaults.data(forKey: Key.selection)
    if defaults.data(forKey: Key.usageFor) == chosen { return }
    let center = DeviceActivityCenter()
    center.stopMonitoring([BlockerConfig.usage])
    defaults.removeObject(forKey: Key.usageFor)
    let selection = loadSelection()
    if selection.applicationTokens.isEmpty && selection.categoryTokens.isEmpty
      && selection.webDomainTokens.isEmpty
    {
      return
    }
    var events: [DeviceActivityEvent.Name: DeviceActivityEvent] = [:]
    for minutes in BlockerConfig.usageMarks {
      let threshold = DateComponents(hour: minutes / 60, minute: minutes % 60)
      let event: DeviceActivityEvent
      if #available(iOS 17.4, *) {
        event = DeviceActivityEvent(
          applications: selection.applicationTokens,
          categories: selection.categoryTokens,
          webDomains: selection.webDomainTokens,
          threshold: threshold,
          includesPastActivity: true
        )
      } else {
        event = DeviceActivityEvent(
          applications: selection.applicationTokens,
          categories: selection.categoryTokens,
          webDomains: selection.webDomainTokens,
          threshold: threshold
        )
      }
      events[DeviceActivityEvent.Name(String(minutes))] = event
    }
    do {
      try center.startMonitoring(
        BlockerConfig.usage,
        during: DeviceActivitySchedule(
          intervalStart: DateComponents(hour: 0, minute: 0),
          intervalEnd: DateComponents(hour: 23, minute: 59),
          repeats: true
        ),
        events: events
      )
      defaults.set(chosen, forKey: Key.usageFor)
    } catch {
      // The minutes the apps were opened for are counted instead.
      NSLog("Companion: could not measure the use of apps: \(error)")
    }
  }

  /// The system said the chosen apps have now been used this long today.
  static func noteUsage(event: String, now: Date = Date()) {
    guard let minutes = Int(event) else { return }
    var days = measuredMinutes()
    let today = ShieldContent.dayKey(now)
    guard minutes > days[today] ?? 0 else { return }
    days[today] = minutes
    // The keys sort by date.
    for old in days.keys.sorted().dropLast(BlockerConfig.usageDays) { days[old] = nil }
    defaults.set(days, forKey: Key.usage)
  }

  /// Minutes the chosen apps were used, by day, as far as the system said.
  static func measuredMinutes() -> [String: Int] {
    defaults.dictionary(forKey: Key.usage) as? [String: Int] ?? [:]
  }

  static func setSuspended(_ suspended: Bool) {
    defaults.set(suspended, forKey: Key.suspended)
    reconcile()
  }

  /// Switches blocking off until then; nil switches it back on. The choice
  /// of apps is kept, and the monitor extension puts the shields back.
  static func setPausedUntil(_ until: Date?, now: Date = Date()) {
    if let until {
      defaults.set(until.timeIntervalSince1970, forKey: Key.pausedUntil)
    } else {
      defaults.removeObject(forKey: Key.pausedUntil)
    }
    reconcile(now: now)
    schedulePassEnd(now: now)
  }

  /// When the user's break from blocking ends, or nil when none runs.
  private static func pausedUntil(now: Date) -> Double? {
    let stored = defaults.double(forKey: Key.pausedUntil)
    // A callback may arrive a moment before the second it was set for.
    return stored > now.timeIntervalSince1970 + 2 ? stored : nil
  }

  // MARK: Shields

  /// Makes the shields match what is stored: everything the user chose,
  /// minus what currently has a pass. Safe to call at any time and from any
  /// of the four processes; calling it twice changes nothing.
  static func reconcile(now: Date = Date()) {
    // With the free days over and no plan, nothing is shielded; the choice
    // of apps is kept for when a plan starts.
    // The same while the user has switched blocking off for a while, unless
    // a focus session runs.
    if defaults.bool(forKey: Key.suspended)
      || (pausedUntil(now: now) != nil && focusUntil(now: now) == nil)
    {
      ManagedSettingsStore(named: BlockerConfig.store).shield = ShieldSettings()
      return
    }
    let selection = loadSelection()
    var apps = selection.applicationTokens
    var categories = selection.categoryTokens
    var sites = selection.webDomainTokens

    // While a focus session runs, a pass opens nothing; in quiet hours only
    // one given since they began does.
    let passes = focusUntil(now: now) == nil ? activePasses(now: now) : [:]
    let began = window(now: now)?.start.timeIntervalSince1970 ?? 0
    let grants = defaults.dictionary(forKey: Key.grants) as? [String: Double] ?? [:]
    for key in passes.keys where began == 0 || (grants[key] ?? 0) >= began {
      switch BlockTarget(key: key) {
      case .app(let token)?: apps.remove(token)
      case .category(let token)?: categories.remove(token)
      case .site(let token)?: sites.remove(token)
      case nil: break
      }
    }

    let store = ManagedSettingsStore(named: BlockerConfig.store)
    store.shield.applications = apps.isEmpty ? nil : apps
    store.shield.applicationCategories = categories.isEmpty ? nil : .specific(categories)
    store.shield.webDomains = sites.isEmpty ? nil : sites
    store.shield.webDomainCategories = categories.isEmpty ? nil : .specific(categories)
  }

  // MARK: Passes ("open anyway" for a few minutes)

  /// Passes that have not run out, after dropping the ones that have.
  private static func activePasses(now: Date) -> [String: Double] {
    let stored = defaults.dictionary(forKey: Key.passes) as? [String: Double] ?? [:]
    // A callback may arrive a moment before the second it was set for.
    let cutoff = now.timeIntervalSince1970 + 2
    let active = stored.filter { $0.value > cutoff }
    if active.count != stored.count { defaults.set(active, forKey: Key.passes) }
    return active
  }

  static func grantPass(key: String, minutes: Int, now: Date = Date()) {
    var passes = activePasses(now: now)
    passes[key] = (now.timeIntervalSince1970 + Double(minutes) * 60).rounded(.up)
    defaults.set(passes, forKey: Key.passes)
    var grants = defaults.dictionary(forKey: Key.grants) as? [String: Double] ?? [:]
    grants = grants.filter { passes[$0.key] != nil }
    grants[key] = now.timeIntervalSince1970
    defaults.set(grants, forKey: Key.grants)
    reconcile(now: now)
    schedulePassEnd(now: now)
  }

  /// Asks the system to wake the monitor extension when the earliest pass,
  /// or the break from blocking, runs out, so the shield comes back while the app is still open.
  ///
  /// The system refuses intervals shorter than fifteen minutes, so the
  /// interval is made long enough by starting it in the past; only its end
  /// matters. A second interval that starts at the same moment is a spare in
  /// case that end is not delivered.
  static func schedulePassEnd(now: Date = Date()) {
    let ends = Array(activePasses(now: now).values) + [pausedUntil(now: now)].compactMap { $0 }
    guard let earliest = ends.min() else {
      defaults.removeObject(forKey: Key.scheduledExpiry)
      return
    }
    // Restarting an activity makes the system report its end, which calls
    // back into here; without this check that would never stop.
    if defaults.double(forKey: Key.scheduledExpiry) == earliest { return }
    defaults.set(earliest, forKey: Key.scheduledExpiry)

    let expiry = Date(timeIntervalSince1970: earliest)
    let span: TimeInterval = 16 * 60
    let center = DeviceActivityCenter()
    do {
      try center.startMonitoring(
        BlockerConfig.passEnd,
        during: DeviceActivitySchedule(
          intervalStart: components(expiry.addingTimeInterval(-span)),
          intervalEnd: components(expiry),
          repeats: false
        )
      )
      try center.startMonitoring(
        BlockerConfig.passAfter,
        during: DeviceActivitySchedule(
          intervalStart: components(expiry),
          intervalEnd: components(expiry.addingTimeInterval(span)),
          repeats: false,
          // Fires half a minute after the pass ran out: a third chance.
          warningTime: DateComponents(minute: 15, second: 30)
        )
      )
    } catch {
      // The shield then comes back the next time anything reconciles: when
      // Companion is opened or any shield button is pressed.
      defaults.removeObject(forKey: Key.scheduledExpiry)
      NSLog("Companion: could not schedule the end of a pass: \(error)")
    }
  }

  private static func components(_ date: Date) -> DateComponents {
    // The system reads the year as an ordinary one, whatever calendar the
    // phone is set to.
    Calendar(identifier: .gregorian)
      .dateComponents([.year, .month, .day, .hour, .minute, .second], from: date)
  }

  // MARK: Quiet hours

  /// Keeps the quiet hours and asks the system to wake the monitor extension
  /// when each begins, so an app still open on a pass is covered again.
  ///
  /// The activities repeat every day: which weekdays count is decided when
  /// the shields are worked out, as the system only takes a few activities.
  static func setWindows(_ windows: [[String: Int]]) {
    let before = defaults.array(forKey: Key.windows) as? [[String: Int]] ?? []
    if before == windows { return }
    defaults.set(windows, forKey: Key.windows)

    let center = DeviceActivityCenter()
    center.stopMonitoring(before.indices.map(BlockerConfig.window))
    for (index, window) in windows.enumerated() {
      guard let start = window["start"], let end = window["end"] else { continue }
      do {
        try center.startMonitoring(
          BlockerConfig.window(index),
          during: DeviceActivitySchedule(
            intervalStart: DateComponents(hour: start / 60, minute: start % 60),
            intervalEnd: DateComponents(hour: end / 60, minute: end % 60),
            repeats: true
          )
        )
      } catch {
        // The hours still hold on the shield; only an app already open on a
        // pass stays open until the pass runs out.
        NSLog("Companion: could not schedule quiet hours: \(error)")
      }
    }
    reconcile()
  }

  /// The quiet hours running at [now]: when the newest of them began and
  /// when the last of them ends. Nil when none run.
  static func window(now: Date = Date()) -> (start: Date, end: Date)? {
    let windows = defaults.array(forKey: Key.windows) as? [[String: Int]] ?? []
    let calendar = Calendar.current
    // A callback may arrive a moment before the minute it was set for.
    let moment = now.addingTimeInterval(2)
    var found: (start: Date, end: Date)?
    for window in windows {
      guard let start = window["start"], let end = window["end"],
        let weekdays = window["weekdays"]
      else { continue }
      // One that began yesterday may still be running.
      for back in 0...1 {
        guard let day = calendar.date(byAdding: .day, value: -back, to: moment),
          let endDay = calendar.date(byAdding: .day, value: end <= start ? 1 : 0, to: day)
        else { continue }
        // Sunday is 1 in the calendar; bit 0 is Monday.
        let bit = (calendar.component(.weekday, from: day) + 5) % 7
        guard weekdays & (1 << bit) != 0,
          let begins = calendar.date(
            bySettingHour: start / 60, minute: start % 60, second: 0, of: day),
          let ends = calendar.date(
            bySettingHour: end / 60, minute: end % 60, second: 0, of: endDay),
          begins <= moment, moment < ends
        else { continue }
        found = (max(found?.start ?? begins, begins), max(found?.end ?? ends, ends))
      }
    }
    return found
  }

  // MARK: The wait before "open anyway"

  static func startWait(key: String, now: Date = Date()) {
    let wait: [String: Any] = ["key": key, "at": now.timeIntervalSince1970]
    defaults.set(wait, forKey: Key.wait)
  }

  static func clearWait() {
    defaults.removeObject(forKey: Key.wait)
  }

  /// [key] is nil when the system did not say which target is shielded; only
  /// one shield is on screen at a time, so the stored wait is taken to be
  /// for it.
  static func waitState(for key: String?, waitSeconds: Int, now: Date = Date()) -> WaitState {
    guard let wait = defaults.dictionary(forKey: Key.wait),
      let startedAt = wait["at"] as? Double,
      let waitKey = wait["key"] as? String,
      key == nil || key == waitKey
    else {
      return .idle
    }
    let elapsed = now.timeIntervalSince1970 - startedAt
    if elapsed < 0 || elapsed > Double(waitSeconds) + BlockerConfig.waitLifetime { return .idle }
    let left = Double(waitSeconds) - elapsed
    return left > 0 ? .waiting(secondsLeft: Int(left.rounded(.up))) : .ready
  }

  // MARK: Choices made on the shield, for the app to count

  static func appendEvent(key: String, outcome: String, now: Date = Date()) {
    var events = defaults.array(forKey: Key.events) as? [[String: Any]] ?? []
    events.append([
      "key": key,
      "outcome": outcome,
      "at": Int(now.timeIntervalSince1970 * 1000),
    ])
    defaults.set(Array(events.suffix(BlockerConfig.maxStoredEvents)), forKey: Key.events)
  }

  /// Times an app was let through today that the app has not counted yet.
  static func continuedToday(now: Date = Date()) -> Int {
    let events = defaults.array(forKey: Key.events) as? [[String: Any]] ?? []
    let dayStart = Calendar.current.startOfDay(for: now).timeIntervalSince1970 * 1000
    return events.filter {
      ($0["outcome"] as? String) == "continued"
        && (($0["at"] as? NSNumber)?.doubleValue ?? 0) >= dayStart
    }.count
  }

  // MARK: A focus session keeps everything shut

  static func setFocusUntil(_ until: Date?) {
    if let until {
      defaults.set(until.timeIntervalSince1970, forKey: Key.focusUntil)
    } else {
      defaults.removeObject(forKey: Key.focusUntil)
      // What the app published before the session was stopped still says
      // it runs; that is taken back too.
      if var content = defaults.dictionary(forKey: Key.content) {
        content["focusUntil"] = 0
        defaults.set(content, forKey: Key.content)
      }
    }
    // A pass granted before the session does not outlast its start.
    reconcile()
  }

  /// When the running focus session ends, or nil when none runs.
  static func focusUntil(now: Date = Date()) -> Date? {
    let stored = defaults.double(forKey: Key.focusUntil)
    return stored > now.timeIntervalSince1970 ? Date(timeIntervalSince1970: stored) : nil
  }

  static func drainEvents() -> [[String: Any]] {
    let events = defaults.array(forKey: Key.events) as? [[String: Any]] ?? []
    defaults.removeObject(forKey: Key.events)
    return events
  }

  // MARK: Handing over to the app's own pause screen

  static func setPendingIntercept(key: String, now: Date = Date()) {
    let pending: [String: Any] = ["key": key, "at": now.timeIntervalSince1970]
    defaults.set(pending, forKey: Key.pendingIntercept)
  }

  /// The target whose shield just sent the user to the app. Returned once.
  static func consumePendingIntercept(now: Date = Date()) -> String? {
    guard let pending = defaults.dictionary(forKey: Key.pendingIntercept) else { return nil }
    defaults.removeObject(forKey: Key.pendingIntercept)
    guard let key = pending["key"] as? String, let at = pending["at"] as? Double,
      now.timeIntervalSince1970 - at <= BlockerConfig.pendingInterceptLifetime
    else {
      return nil
    }
    return key
  }

  // MARK: Names

  // The system only tells some extensions what a target is called, so a
  // name is kept whenever one is seen.
  static func rememberName(_ name: String?, for key: String) {
    guard let name, !name.isEmpty else { return }
    var names = defaults.dictionary(forKey: Key.names) as? [String: String] ?? [:]
    if names[key] == name { return }
    names[key] = name
    defaults.set(names, forKey: Key.names)
  }

  static func name(for key: String) -> String? {
    (defaults.dictionary(forKey: Key.names) as? [String: String])?[key]
  }

  // MARK: What the shield says

  /// Texts and today's list, written by the Flutter side in the language
  /// the app is using.
  static func saveContent(_ content: [String: Any]) {
    defaults.set(content.filter { !($0.value is NSNull) }, forKey: Key.content)
  }

  static func loadContent() -> ShieldContent {
    ShieldContent(defaults.dictionary(forKey: Key.content) ?? [:])
  }
}

/// What the Flutter side last published for the shield.
struct ShieldContent {
  private let texts: [String: String]
  private let day: String?
  private let openItems: [String]
  private let habits: [String]
  private let quotes: [String]

  /// The look chosen in the app: light, dark, or empty for the phone's own.
  let theme: String

  let waitSeconds: Int
  let passMinutes: Int

  // How hard the user set the pause screen to hold. All empty or zero when
  // an earlier version of the app published, which means the short wait
  // and no limit, as before.
  private let waits: [Int]
  let opensLimit: Int
  private let openedAtPublish: Int
  private let focusUntilAtPublish: Double

  init(_ raw: [String: Any]) {
    texts = raw["texts"] as? [String: String] ?? [:]
    day = raw["day"] as? String
    openItems = raw["items"] as? [String] ?? []
    habits = raw["habits"] as? [String] ?? []
    quotes = raw["quotes"] as? [String] ?? []
    theme = raw["theme"] as? String ?? ""
    waitSeconds = raw["waitSeconds"] as? Int ?? 5
    passMinutes = raw["passMinutes"] as? Int ?? 5
    waits = (raw["waits"] as? [NSNumber])?.map(\.intValue) ?? []
    opensLimit = (raw["opensLimit"] as? NSNumber)?.intValue ?? 0
    openedAtPublish = (raw["openedToday"] as? NSNumber)?.intValue ?? 0
    focusUntilAtPublish = ((raw["focusUntil"] as? NSNumber)?.doubleValue ?? 0) / 1000
  }

  /// Times a paused app was let through today: what the app knew when it
  /// published, and what happened on the shield since.
  func opened(now: Date = Date()) -> Int {
    (day == Self.dayKey(now) ? openedAtPublish : 0) + BlockerStore.continuedToday(now: now)
  }

  /// Seconds to wait before the next opening: longer each time.
  func wait(now: Date = Date()) -> Int {
    guard !waits.isEmpty else { return waitSeconds }
    return waits[min(opened(now: now), waits.count - 1)]
  }

  /// Whether a focus session keeps everything shut.
  func isFocusing(now: Date = Date()) -> Bool {
    max(focusUntilAtPublish, BlockerStore.focusUntil(now: now)?.timeIntervalSince1970 ?? 0)
      > now.timeIntervalSince1970
  }

  /// Why nothing opens right now, in words for the shield, or nil when the
  /// second button may be used.
  func lockText(now: Date = Date()) -> String? {
    if isFocusing(now: now) { return text("focusLocked") }
    if let window = BlockerStore.window(now: now) {
      let time = DateFormatter.localizedString(from: window.end, dateStyle: .none, timeStyle: .short)
      return text("windowLocked", ["time": time])
    }
    if opensLimit > 0 && opened(now: now) >= opensLimit {
      return text("limitReached", ["count": String(opensLimit)])
    }
    return nil
  }

  /// Things the user could do instead. On a day the app has not been opened
  /// yet, yesterday's ticks no longer count, so the habits are all open
  /// again and the one-off to-dos are unknown.
  func suggestions(now: Date = Date()) -> [String] {
    day == Self.dayKey(now) ? openItems : habits
  }

  /// A saying to read on the shield. It changes every few minutes rather
  /// than at random, so redrawing the shield during the wait keeps it.
  func quote(now: Date = Date()) -> String? {
    guard !quotes.isEmpty else { return nil }
    let bucket = Int(now.timeIntervalSince1970 / Self.quoteLifetime)
    return quotes[bucket % quotes.count]
  }

  private static let quoteLifetime: TimeInterval = 180

  /// The text for [key] with `{name}` placeholders filled in. The fallbacks
  /// are only seen if the shield appears before the app ever published.
  func text(_ key: String, _ values: [String: String] = [:]) -> String {
    var text = texts[key] ?? Self.fallbacks[key] ?? ""
    for (name, value) in values {
      text = text.replacingOccurrences(of: "{\(name)}", with: value)
    }
    return text
  }

  private static let fallbacks = [
    "titleNamed": "Before you open {app}…",
    "titleGeneric": "Before you scroll…",
    "intro": "How about one of these instead?",
    "emptyIntro": "Take a breath. Do you really want to scroll right now?",
    "primaryOpen": "See my list",
    "primaryLeave": "I'll skip it",
    "secondary": "Open anyway",
    "secondaryWaiting": "Wait {time}",
    "secondaryReady": "Open {minutes} min",
    "waitHint": "Take a breath. Tap again in {seconds}s to open it for {minutes} min.",
    "limitReached": "You have used today's {count} openings. It opens again tomorrow.",
    "focusTitle": "This app opens when your session is over",
    "focusLocked": "In a focus session",
    "windowLocked": "Your paused apps open again at {time}.",
  ]

  // Same form as `dayKey` on the Dart side: yyyy-MM-dd in local time,
  // whatever calendar the phone is set to.
  static func dayKey(_ date: Date) -> String {
    let parts = Calendar(identifier: .gregorian).dateComponents([.year, .month, .day], from: date)
    return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
  }
}
