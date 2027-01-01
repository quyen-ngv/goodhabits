import AppIntents
import Foundation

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
  }
}
