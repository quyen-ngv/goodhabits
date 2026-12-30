abstract final class Routes {
  static const home = '/';
  static const onboarding = '/onboarding';
  static const settings = '/settings';
  static const apps = '/apps';
  static const notes = '/notes';
  static const summary = '/summary';
  static const interceptPattern = '/intercept/:package';

  static String intercept(String package) =>
      '/intercept/${Uri.encodeComponent(package)}';
}
