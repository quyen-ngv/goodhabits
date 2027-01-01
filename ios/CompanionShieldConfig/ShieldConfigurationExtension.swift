import ManagedSettings
import ManagedSettingsUI
import UIKit

/// Draws the pause screen the system puts in front of a chosen app. This is
/// where the companion shows what the user planned for today, so it works
/// even without opening Companion.
///
/// It only reads: the system drops what this extension writes to the App
/// Group.
final class ShieldConfigurationExtension: ShieldConfigurationDataSource {
  private static let maxSuggestions = 3

  private static let background = UIColor(red: 0.051, green: 0.090, blue: 0.165, alpha: 1)
  private static let cream = UIColor(red: 1.0, green: 0.976, blue: 0.925, alpha: 1)
  private static let muted = UIColor(red: 0.639, green: 0.702, blue: 0.671, alpha: 1)
  private static let accent = UIColor(red: 0.204, green: 0.827, blue: 0.600, alpha: 1)
  private static let onAccent = UIColor(red: 0.020, green: 0.180, blue: 0.133, alpha: 1)

  override func configuration(shielding application: Application) -> ShieldConfiguration {
    make(name: application.localizedDisplayName, target: application.token.map(BlockTarget.app))
  }

  override func configuration(
    shielding application: Application,
    in category: ActivityCategory
  ) -> ShieldConfiguration {
    // Buttons on this shield are reported for the category, so the wait is
    // looked up under the category too.
    make(name: application.localizedDisplayName, target: category.token.map(BlockTarget.category))
  }

  override func configuration(shielding webDomain: WebDomain) -> ShieldConfiguration {
    make(name: webDomain.domain, target: webDomain.token.map(BlockTarget.site))
  }

  override func configuration(
    shielding webDomain: WebDomain,
    in category: ActivityCategory
  ) -> ShieldConfiguration {
    make(name: webDomain.domain, target: category.token.map(BlockTarget.category))
  }

  private func make(name: String?, target: BlockTarget?) -> ShieldConfiguration {
    let content = BlockerStore.loadContent()
    let minutes = String(content.passMinutes)
    let suggestions = Array(content.suggestions().prefix(Self.maxSuggestions))
    let bullets = suggestions.map { "•  " + $0 }

    let title: String
    if let name, !name.isEmpty {
      title = content.text("titleNamed", ["app": name])
    } else {
      title = content.text("titleGeneric")
    }

    var lines: [String]
    var secondary = content.text("secondary")
    if let locked = content.lockText() {
      // Nothing opens now, so there is no second button to press.
      lines = [locked]
      if !bullets.isEmpty { lines += [""] + bullets }
      return configuration(content: content, title: title, lines: lines, secondary: nil)
    }
    switch BlockerStore.waitState(for: target?.key, waitSeconds: content.wait()) {
    case .waiting(let secondsLeft):
      // The list stays up while they wait: that is the moment it can win.
      lines = [content.text("waitHint", ["seconds": String(secondsLeft), "minutes": minutes])]
      if !bullets.isEmpty { lines += [""] + bullets }
      // Last, so it is the saying that goes if the shield runs out of room.
      if let quote = content.quote() { lines += ["", quote] }
    case .ready:
      secondary = content.text("secondaryReady", ["minutes": minutes])
      lines = body(content: content, bullets: bullets)
    case .idle:
      lines = body(content: content, bullets: bullets)
    }

    return configuration(content: content, title: title, lines: lines, secondary: secondary)
  }

  private func configuration(
    content: ShieldContent, title: String, lines: [String], secondary: String?
  ) -> ShieldConfiguration {
    let primary: String
    if #available(iOS 26.5, *) {
      primary = content.text("primaryOpen")
    } else {
      primary = content.text("primaryLeave")
    }

    return ShieldConfiguration(
      backgroundBlurStyle: .dark,
      backgroundColor: Self.background,
      icon: UIImage(named: "momo"),
      title: ShieldConfiguration.Label(text: title, color: Self.cream),
      subtitle: ShieldConfiguration.Label(text: lines.joined(separator: "\n"), color: Self.muted),
      primaryButtonLabel: ShieldConfiguration.Label(text: primary, color: Self.onAccent),
      primaryButtonBackgroundColor: Self.accent,
      secondaryButtonLabel: secondary.map { ShieldConfiguration.Label(text: $0, color: Self.muted) }
    )
  }

  private func body(content: ShieldContent, bullets: [String]) -> [String] {
    if bullets.isEmpty {
      var lines = [content.text("emptyIntro")]
      if let quote = content.quote() { lines += ["", quote] }
      return lines + ["", content.text("plantHint")]
    }
    var lines = [content.text("intro"), ""] + bullets
    if let note = content.note, !note.isEmpty {
      lines += ["", "✎  " + note]
    }
    return lines
  }
}
