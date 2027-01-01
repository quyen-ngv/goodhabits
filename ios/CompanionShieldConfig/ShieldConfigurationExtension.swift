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

  /// The colours of the app's own pause screen (`AppTheme` on the Dart
  /// side), so that both read as one. The system decides the layout.
  private struct Palette {
    let isDark: Bool
    let page: UIColor
    let title: UIColor
    let body: UIColor
    let ink: UIColor

    static let light = Palette(
      isDark: false,
      page: ShieldConfigurationExtension.rgb(0xF3EDFC),
      title: ShieldConfigurationExtension.rgb(0x1C1A2E),
      body: ShieldConfigurationExtension.rgb(0x57536B),
      ink: ShieldConfigurationExtension.rgb(0x453B75))
    static let dark = Palette(
      isDark: true,
      page: ShieldConfigurationExtension.rgb(0x1A1830),
      title: .white,
      body: ShieldConfigurationExtension.rgb(0xB4AFCB),
      ink: ShieldConfigurationExtension.rgb(0xD9D3F5))

    static func chosen(_ theme: String) -> Palette {
      switch theme {
      case "light": return light
      case "dark": return dark
      default: return UITraitCollection.current.userInterfaceStyle == .dark ? dark : light
      }
    }
  }

  /// The main button, the same in both looks.
  private static let lead = rgb(0x5B43E6)

  private static func rgb(_ hex: Int) -> UIColor {
    UIColor(
      red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
      blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
  }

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
    if content.isFocusing() {
      title = content.text("focusTitle")
    } else if let name, !name.isEmpty {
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
      secondary = content.text(
        "secondaryWaiting",
        ["time": String(format: "%d:%02d", secondsLeft / 60, secondsLeft % 60)])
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

    let palette = Palette.chosen(content.theme)
    return ShieldConfiguration(
      backgroundBlurStyle: palette.isDark ? .dark : .light,
      backgroundColor: palette.page,
      icon: Self.companion() ?? UIImage(named: "momo"),
      title: ShieldConfiguration.Label(text: title, color: palette.title),
      subtitle: ShieldConfiguration.Label(
        text: lines.joined(separator: "\n"), color: palette.body),
      primaryButtonLabel: ShieldConfiguration.Label(text: primary, color: .white),
      primaryButtonBackgroundColor: Self.lead,
      secondaryButtonLabel: secondary.map {
        ShieldConfiguration.Label(text: $0, color: palette.ink)
      }
    )
  }

  /// The user's own companion with today's plant, as the app last drew it.
  private static func companion() -> UIImage? {
    FileManager.default
      .containerURL(forSecurityApplicationGroupIdentifier: BlockerConfig.appGroup)
      .flatMap { UIImage(contentsOfFile: $0.appendingPathComponent(BlockerConfig.companionImage).path) }
  }

  /// The same words as the app's pause screen: things to do instead, or a
  /// saying when there are none.
  private func body(content: ShieldContent, bullets: [String]) -> [String] {
    guard bullets.isEmpty else { return [content.text("intro"), ""] + bullets }
    var lines = [content.text("emptyIntro")]
    if let quote = content.quote() { lines += ["", quote] }
    return lines
  }
}
