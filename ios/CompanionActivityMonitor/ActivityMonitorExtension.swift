import DeviceActivity

/// Woken by the system when a pass runs out, to put the shield back while
/// the app is still open. Every callback does the same thing: make the
/// shields match what is stored, then schedule the next pass, if any.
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

  private func refresh() {
    BlockerStore.reconcile()
    BlockerStore.schedulePassEnd()
  }
}
