import FamilyControls
import Flutter
import SwiftUI
import UIKit

/// The Flutter side of app blocking on iOS: asks for Screen Time access,
/// shows the system's app picker and passes today's list to the shield.
/// The shield itself is drawn and handled by the extensions.
final class BlockerPlugin: NSObject {
  private static var instance: BlockerPlugin?

  static func register(messenger: FlutterBinaryMessenger) {
    let plugin = BlockerPlugin()
    let channel = FlutterMethodChannel(name: "companion/blocker", binaryMessenger: messenger)
    channel.setMethodCallHandler(plugin.handle)
    NotificationCenter.default.addObserver(
      plugin,
      selector: #selector(refreshShields),
      name: UIApplication.didBecomeActiveNotification,
      object: nil
    )
    instance = plugin
  }

  /// A pass may have run out while nothing was running to notice.
  @objc private func refreshShields() {
    BlockerStore.reconcile()
    BlockerStore.schedulePassEnd()
    BlockerStore.measureUsage()
  }

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let arguments = call.arguments as? [String: Any] ?? [:]
    switch call.method {
    case "isAuthorized":
      result(AuthorizationCenter.shared.authorizationStatus == .approved)

    case "requestAuthorization":
      Task { @MainActor in result(await self.authorize()) }

    case "selection":
      result(Self.summary(BlockerStore.loadSelection()))

    case "pickTargets":
      Task { @MainActor in
        // The picker is empty without Screen Time access.
        guard await self.authorize() else {
          result(nil)
          return
        }
        self.presentPicker(result: result)
      }

    case "syncShieldContent":
      BlockerStore.saveContent(arguments)
      result(nil)

    case "consumePendingIntercept":
      result(BlockerStore.consumePendingIntercept())

    case "setSuspended":
      BlockerStore.setSuspended(arguments["suspended"] as? Bool ?? false)
      result(nil)

    case "setPausedUntil":
      let until = (arguments["until"] as? NSNumber)?.doubleValue ?? 0
      BlockerStore.setPausedUntil(until > 0 ? Date(timeIntervalSince1970: until / 1000) : nil)
      result(nil)

    case "setWindows":
      BlockerStore.setWindows(arguments["windows"] as? [[String: Int]] ?? [])
      result(nil)

    case "clearSelection":
      BlockerStore.saveSelection(FamilyActivitySelection())
      BlockerStore.reconcile()
      result(nil)

    case "drainEvents":
      result(BlockerStore.drainEvents())

    case "measuredMinutes":
      result(BlockerStore.measuredMinutes())

    case "grantPass":
      guard let key = arguments["key"] as? String, let minutes = arguments["minutes"] as? Int
      else {
        result(FlutterError(code: "bad_args", message: "key and minutes are required", details: nil))
        return
      }
      BlockerStore.grantPass(key: key, minutes: minutes)
      result(nil)

    case "labelFor":
      result((arguments["key"] as? String).flatMap(BlockerStore.name(for:)))

    default:
      result(FlutterMethodNotImplemented)
    }
  }

  @MainActor
  private func authorize() async -> Bool {
    let center = AuthorizationCenter.shared
    if center.authorizationStatus == .approved { return true }
    do {
      try await center.requestAuthorization(for: .individual)
      return true
    } catch {
      return false
    }
  }

  @MainActor
  private func presentPicker(result: @escaping FlutterResult) {
    guard let presenter = Self.topViewController() else {
      result(nil)
      return
    }
    var host: UIViewController?
    let sheet = TargetPickerSheet(selection: BlockerStore.loadSelection()) { picked in
      host?.dismiss(animated: true)
      host = nil
      guard let picked else {
        result(nil)
        return
      }
      BlockerStore.saveSelection(picked)
      BlockerStore.reconcile()
      result(Self.summary(picked))
    }
    let controller = UIHostingController(rootView: sheet)
    // Swiping the sheet away would leave Flutter waiting for an answer.
    controller.isModalInPresentation = true
    host = controller
    presenter.present(controller, animated: true)
  }

  // The app is only told how many were picked; which apps they are stays
  // hidden behind tokens.
  private static func summary(_ selection: FamilyActivitySelection) -> [String: Int] {
    [
      "apps": selection.applicationTokens.count,
      "categories": selection.categoryTokens.count,
      "sites": selection.webDomainTokens.count,
    ]
  }

  private static func topViewController() -> UIViewController? {
    let window = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .flatMap(\.windows)
      .first(where: \.isKeyWindow)
    var top = window?.rootViewController
    while let presented = top?.presentedViewController { top = presented }
    return top
  }
}

/// The system's own list of apps, categories and websites. Symbols are used
/// for the two buttons so they need no translation.
private struct TargetPickerSheet: View {
  @State var selection: FamilyActivitySelection
  let onFinish: (FamilyActivitySelection?) -> Void

  var body: some View {
    NavigationStack {
      FamilyActivityPicker(selection: $selection)
        .toolbar {
          ToolbarItem(placement: .cancellationAction) {
            Button {
              onFinish(nil)
            } label: {
              Image(systemName: "xmark")
            }
          }
          ToolbarItem(placement: .confirmationAction) {
            Button {
              onFinish(selection)
            } label: {
              Image(systemName: "checkmark")
            }
          }
        }
    }
  }
}
