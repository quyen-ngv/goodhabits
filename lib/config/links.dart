import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// Pages outside the app. The app's own server has the terms and the
/// privacy policy; `--dart-define=TERMS_URL=…` and `PRIVACY_URL=…` name
/// another place. A build with neither shows no link.
abstract final class Links {
  static const _server = String.fromEnvironment('ASSISTANT_BASE_URL');

  static const terms = String.fromEnvironment(
    'TERMS_URL',
    defaultValue: _server == '' ? '' : '$_server/terms',
  );
  static const privacy = String.fromEnvironment(
    'PRIVACY_URL',
    defaultValue: _server == '' ? '' : '$_server/privacy',
  );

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
