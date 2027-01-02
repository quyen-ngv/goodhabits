abstract final class Routes {
  static const home = '/';
  static const onboarding = '/onboarding';
  static const settings = '/settings';
  static const apps = '/apps';

  /// The wallet, which opens on the money that went out.
  static const wallet = '/wallet';
  static const spending = wallet;

  /// The wallet, opened on the papers kept at hand.
  static const papers = '/wallet?tab=papers';
  static const summary = '/summary';

  /// The last finished week, told by the companion.
  static const week = '/week';

  /// Today's one mission, and the plan for using the paused apps less.
  static const cutback = '/cutback';
  static const pet = '/pet';

  /// The same room, opened where the garden is.
  static const garden = '/pet?at=garden';
  static const focus = '/focus';
  static const calendar = '/calendar';

  /// What the app did or noticed lately.
  static const notices = '/notices';
  static const notes = '/notes';

  /// The plans: the free trial and what comes after it.
  static const plan = '/plan';
  static const alarmPattern = '/alarm/:task';
  static const alarmTest = '/alarm-test';
  static const interceptPattern = '/intercept/:package';

  static String alarm(int taskId) => '/alarm/$taskId';

  static String intercept(String package) =>
      '/intercept/${Uri.encodeComponent(package)}';
}
