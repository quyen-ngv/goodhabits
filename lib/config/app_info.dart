/// The version shown in the settings. A test keeps it equal to the one in
/// `pubspec.yaml`.
const appVersion = '0.1.0';

/// Where "Contact support" writes to. Given when the app is built, with
/// `--dart-define=SUPPORT_EMAIL=…`; without it the row is not shown.
const supportEmail = String.fromEnvironment('SUPPORT_EMAIL');
