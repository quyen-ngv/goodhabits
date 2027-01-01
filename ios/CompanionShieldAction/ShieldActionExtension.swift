import ManagedSettings
import UserNotifications

/// Handles the two buttons on the pause screen.
///
/// Main button: go and do something from the list. From iOS 26.5 the system
/// can open Companion on its own pause screen; before that the paused app
/// is closed and a notification offers the way to the list.
///
/// Second button: open anyway. The first tap starts a wait, a tap after it
/// lets the app through for a few minutes. The wait grows with each
/// opening of the day, and nothing opens once the day's openings are used
/// up or while a focus session runs, as the user set it in the app.
final class ShieldActionExtension: ShieldActionDelegate {
  override func handle(
    action: ShieldAction,
    for application: ApplicationToken,
    completionHandler: @escaping (ShieldActionResponse) -> Void
  ) {
    respond(
      to: action,
      target: .app(application),
      name: Application(token: application).localizedDisplayName,
      completionHandler: completionHandler
    )
  }

  override func handle(
    action: ShieldAction,
    for webDomain: WebDomainToken,
    completionHandler: @escaping (ShieldActionResponse) -> Void
  ) {
    respond(
      to: action,
      target: .site(webDomain),
      name: WebDomain(token: webDomain).domain,
      completionHandler: completionHandler
    )
  }

  override func handle(
    action: ShieldAction,
    for category: ActivityCategoryToken,
    completionHandler: @escaping (ShieldActionResponse) -> Void
  ) {
    // The system reports the category, not the app inside it, so the name
    // of the app is unknown here.
    respond(to: action, target: .category(category), name: nil, completionHandler: completionHandler)
  }

  private func respond(
    to action: ShieldAction,
    target: BlockTarget,
    name: String?,
    completionHandler: @escaping (ShieldActionResponse) -> Void
  ) {
    guard let key = target.key else {
      completionHandler(.close)
      return
    }
    BlockerStore.rememberName(name, for: key)
    let content = BlockerStore.loadContent()

    switch action {
    case .primaryButtonPressed:
      BlockerStore.clearWait()
      if #available(iOS 26.5, *) {
        // Companion records the choice the user makes on its own screen.
        BlockerStore.setPendingIntercept(key: key)
        completionHandler(.openParentalControlsApp)
      } else {
        BlockerStore.appendEvent(key: key, outcome: "resisted")
        postNudge(content: content) { completionHandler(.close) }
      }

    case .secondaryButtonPressed:
      // A focus session or a used-up day keeps it shut; the shield is
      // drawn again and says why.
      if content.lockText() != nil {
        BlockerStore.clearWait()
        completionHandler(.defer)
        return
      }
      switch BlockerStore.waitState(for: key, waitSeconds: content.wait()) {
      case .idle:
        BlockerStore.startWait(key: key)
        // Redraws the shield, which now shows the wait.
        completionHandler(.defer)
      case .waiting:
        completionHandler(.defer)
      case .ready:
        BlockerStore.clearWait()
        BlockerStore.appendEvent(key: key, outcome: "continued")
        // Taking the shield away is what lets the app through.
        BlockerStore.grantPass(key: key, minutes: content.passMinutes)
        completionHandler(.none)
      }

    default:
      completionHandler(.none)
    }
  }

  /// A way back to the list for systems where the shield cannot open the
  /// app. It is only a bonus: it shows nothing when notifications are off
  /// or a Focus silences them.
  private func postNudge(content: ShieldContent, then done: @escaping () -> Void) {
    let title = content.text("nudgeTitle")
    guard !title.isEmpty else {
      done()
      return
    }
    let notification = UNMutableNotificationContent()
    notification.title = title
    notification.body = content.text("nudgeBody")
    // One identifier, so repeated taps replace the nudge instead of piling up.
    let request = UNNotificationRequest(
      identifier: "companion.nudge",
      content: notification,
      trigger: nil
    )
    UNUserNotificationCenter.current().add(request) { _ in
      // The extension can be torn down as soon as it answers; give the
      // notification a moment to be registered first.
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.4, execute: done)
    }
  }
}
