import 'package:flutter/foundation.dart';

/// An installed app the companion can step in front of.
@immutable
class BlockTarget {
  const BlockTarget({required this.package, required this.label});

  final String package;
  final String label;
}

/// What the user chose when the companion stepped in.
enum InterceptOutcome { resisted, continued }

/// How often the user skipped or went ahead on one day.
@immutable
class InterceptCounts {
  const InterceptCounts({this.resisted = 0, this.continued = 0});

  final int resisted;
  final int continued;
}

/// Apps the companion knows how to step in front of.
const supportedBlockPackages = <String>[
  'com.instagram.android',
  'com.zhiliaoapp.musically',
  'com.ss.android.ugc.trill',
  'com.google.android.youtube',
  'com.facebook.katana',
  'com.twitter.android',
  'com.snapchat.android',
  'com.reddit.frontpage',
  'com.instagram.barcelona',
];

/// Minutes of use granted when the user decides to open the app anyway.
const passMinutes = 5;

/// Seconds the user waits before "open anyway" becomes available.
const interceptWaitSeconds = 5;
