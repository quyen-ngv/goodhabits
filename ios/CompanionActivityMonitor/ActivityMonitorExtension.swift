import DeviceActivity
import WidgetKit

/// Woken by the system when a pass runs out, to put the shield back while
/// the app is still open. Every callback but the one about use does the same
/// thing: make the shields match what is stored, then schedule the next pass, if any.
final class ActivityMonitorExtension: DeviceActivityMonitor {
  override func intervalDidStart(for activity: DeviceActivityName) {
    super.intervalDidStart(for: activity)
    refresh()
  }

  override func intervalDidEnd(for activity: DeviceActivityName) {
    super.intervalDidEnd(for: activity)
    refresh()
  }

  override func intervalWillEndWarning(for activity: DeviceActivityName) {
    super.intervalWillEndWarning(for: activity)
    refresh()
  }

  override func eventDidReachThreshold(
    _ event: DeviceActivityEvent.Name, activity: DeviceActivityName
  ) {
    super.eventDidReachThreshold(event, activity: activity)
    guard activity == BlockerConfig.usage else { return }
    BlockerStore.noteUsage(event: event.rawValue)
    // The widget shows these minutes.
    WidgetCenter.shared.reloadAllTimelines()
  }

  private func refresh() {
    BlockerStore.reconcile()
    BlockerStore.schedulePassEnd()
  }
}
