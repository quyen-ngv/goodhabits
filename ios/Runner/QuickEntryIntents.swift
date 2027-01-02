import AppIntents
import Flutter
import Foundation
import UIKit
import UniformTypeIdentifiers

/// Lines written outside the app (by a Shortcut, or an automation that
/// runs when Apple Pay is used) wait here until the app is next opened.
/// The app reads them on the phone itself; nothing is sent anywhere.
enum QuickEntryQueue {
  private static let key = "quick_entry.pending"
  private static let defaults = UserDefaults(suiteName: SurfaceConfig.appGroup) ?? .standard

  static func add(_ text: String) {
    let line = text.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !line.isEmpty else { return }
    var lines = defaults.array(forKey: key) as? [[String: Any]] ?? []
    lines.append(["text": line, "at": Int(Date().timeIntervalSince1970 * 1000)])
    defaults.set(lines, forKey: key)
  }

  /// The waiting lines, which are then forgotten.
  static func take() -> [[String: Any]] {
    let lines = defaults.array(forKey: key) as? [[String: Any]] ?? []
    defaults.removeObject(forKey: key)
    return lines
  }
}

/// "Log spending": an amount and what it was for. In the Shortcuts app it
/// can be put on the automation "When I tap a card or pass", with the
/// automation's Amount and Merchant as its two values.
@available(iOS 16.0, *)
struct LogSpendingIntent: AppIntent {
  static var title: LocalizedStringResource = "Log spending"
  static var description = IntentDescription(
    "Writes an amount into your spending. It stays on this phone.")
  static var openAppWhenRun = false

  @Parameter(title: "Amount")
  var amount: String

  @Parameter(title: "What for")
  var note: String?

  func perform() async throws -> some IntentResult & ProvidesDialog {
    // The amount goes last: a shop's name may have a number of its own.
    let parts = ["spend", note ?? "", amount]
    QuickEntryQueue.add(parts.filter { !$0.isEmpty }.joined(separator: " "))
    let line = [amount, note ?? ""].filter { !$0.isEmpty }.joined(separator: " · ")
    return .result(dialog: "Saved for your spending: \(line). It shows when you open Socius.")
  }
}

/// "Add to-do": one line such as "call mum tomorrow 9am".
@available(iOS 16.0, *)
struct AddTodoIntent: AppIntent {
  static var title: LocalizedStringResource = "Add to-do"
  static var description = IntentDescription(
    "Adds a to-do. A day or a time in the line is understood.")
  static var openAppWhenRun = false

  @Parameter(title: "To-do")
  var text: String

  func perform() async throws -> some IntentResult & ProvidesDialog {
    QuickEntryQueue.add("todo " + text)
    return .result(dialog: "Saved for your to-dos: \(text). It shows when you open Socius.")
  }
}

/// The picture for the lock screen: the app draws it in layers (the scenery
/// and the companion for each part of the day, the words for the next days)
/// and they are put together when a Shortcut asks for it.
enum LockPicture {
  private static var folder: URL? {
    FileManager.default
      .containerURL(forSecurityApplicationGroupIdentifier: SurfaceConfig.appGroup)?
      .appendingPathComponent("lock_screen", isDirectory: true)
  }

  static func save(_ arguments: [String: Any]) -> Bool {
    guard let folder else { return false }
    let files = FileManager.default
    do {
      try files.createDirectory(at: folder, withIntermediateDirectories: true)
      // Days gone by are never shown again.
      for old in try files.contentsOfDirectory(atPath: folder.path) where old.hasPrefix("day_") {
        try files.removeItem(at: folder.appendingPathComponent(old))
      }
      for (key, prefix) in [("backs", "back_"), ("companions", "companion_"), ("days", "day_")] {
        for (name, bytes) in arguments[key] as? [String: FlutterStandardTypedData] ?? [:] {
          // Names are parts of the day and day keys, nothing else.
          guard name.allSatisfy({ $0.isLetter || $0.isNumber || $0 == "-" }) else { continue }
          // Readable while the phone is locked: that is when it is changed.
          try bytes.data.write(
            to: folder.appendingPathComponent("\(prefix)\(name).png"),
            options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication]
          )
        }
      }
      return true
    } catch {
      NSLog("Socius: could not keep the lock screen picture: \(error)")
      return false
    }
  }

  static func clear() {
    if let folder { try? FileManager.default.removeItem(at: folder) }
  }

  private static func layer(_ name: String) -> UIImage? {
    guard let folder else { return nil }
    return UIImage(contentsOfFile: folder.appendingPathComponent("\(name).png").path)
  }

  /// The picture for `date`, or nil before the app has drawn any.
  static func compose(at date: Date) -> Data? {
    let phase = SurfaceStore.phase(at: date)
    guard let back = layer("back_\(phase)") else { return nil }
    // After days without the app there are no words; better none than old ones.
    let words = layer("day_\(SurfaceStore.dayKey(date))")
    let size = words?.size ?? CGSize(width: 1179, height: 1179 * back.size.height / back.size.width)
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    format.opaque = true
    return UIGraphicsImageRenderer(size: size, format: format).pngData { _ in
      let all = CGRect(origin: .zero, size: size)
      back.draw(in: all)
      if let companion = layer("companion_\(phase)") {
        // As `lockCompanionBox` on the Dart side: standing at its foot.
        let box = CGRect(
          x: size.width * 0.2, y: size.height * 0.745,
          width: size.width * 0.6, height: size.height * 0.18)
        let scale = min(box.width / companion.size.width, box.height / companion.size.height)
        let width = companion.size.width * scale
        let height = companion.size.height * scale
        companion.draw(
          in: CGRect(x: box.midX - width / 2, y: box.maxY - height, width: width, height: height))
      }
      words?.draw(in: all)
    }
  }
}

/// "Lock screen picture": hands today's picture to the next action of a
/// Shortcut, "Set Wallpaper".
@available(iOS 16.0, *)
struct LockPictureIntent: AppIntent {
  static var title: LocalizedStringResource = "Lock screen picture"
  static var description = IntentDescription(
    "Today's to-dos and your week on your companion's scenery, to set as the wallpaper.")
  static var openAppWhenRun = false

  enum Problem: Error, CustomLocalizedStringResourceConvertible {
    case notReady

    var localizedStringResource: LocalizedStringResource {
      "Open Socius and switch on the lock screen picture in Settings first."
    }
  }

  func perform() async throws -> some IntentResult & ReturnsValue<IntentFile> {
    guard let data = LockPicture.compose(at: Date()) else { throw Problem.notReady }
    return .result(value: IntentFile(data: data, filename: "socius-lock.png", type: .png))
  }
}

@available(iOS 16.0, *)
struct SociusShortcuts: AppShortcutsProvider {
  static var appShortcuts: [AppShortcut] {
    AppShortcut(
      intent: LogSpendingIntent(),
      phrases: ["Log spending in \(.applicationName)"],
      shortTitle: "Log spending",
      systemImageName: "creditcard"
    )
    AppShortcut(
      intent: AddTodoIntent(),
      phrases: ["Add a to-do in \(.applicationName)"],
      shortTitle: "Add to-do",
      systemImageName: "checklist"
    )
    AppShortcut(
      intent: LockPictureIntent(),
      phrases: ["Lock screen picture from \(.applicationName)"],
      shortTitle: "Lock screen picture",
      systemImageName: "lock.iphone"
    )
  }
}
