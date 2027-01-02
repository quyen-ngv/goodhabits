/// Parts of the app that can be switched off as a whole.
abstract final class Features {
  /// The chat with the companion and everything else a model answers: the
  /// scan of a bill, the memories and the credits. Off, none of it shows and
  /// nothing is sent; the message box on today writes things down on the
  /// phone itself.
  ///
  /// Only tests change it, to keep the hidden parts working.
  static bool assistant = const bool.fromEnvironment('ASSISTANT');
}
