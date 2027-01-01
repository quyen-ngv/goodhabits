import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// Pages outside the app. The terms and the privacy policy are given at
/// build time (`--dart-define=TERMS_URL=…`, `PRIVACY_URL=…`) so they can
/// move without a change here; a link that was not given is not shown.
abstract final class Links {
  static const terms = String.fromEnvironment('TERMS_URL');
  static const privacy = String.fromEnvironment('PRIVACY_URL');

  /// Where the store lets a subscription be changed or ended.
  static String get manageSubscription =>
      defaultTargetPlatform == TargetPlatform.iOS
      ? 'https://apps.apple.com/account/subscriptions'
      : 'https://play.google.com/store/account/subscriptions'
            '?package=com.luxofons.socius';

  /// Opens [url] outside the app. False when nothing could open it.
  static Future<bool> open(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme) return false;
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Exception catch (error) {
      debugPrint('Opening $url failed: $error');
      return false;
    }
  }
}
