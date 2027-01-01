import 'package:flutter/foundation.dart';

/// An installed app the companion can step in front of.
@immutable
class BlockTarget {
  const BlockTarget({
    required this.package,
    required this.label,
    this.isTempting = false,
    this.isSocial = false,
  });

  final String package;
  final String label;

  /// Whether it is the kind of app people lose time in: a feed, videos,
  /// games, shopping. Those are offered first.
  final bool isTempting;

  /// Whether it is social media: a feed of other people's posts or short
  /// videos. Those are chosen for the user at the start.
  final bool isSocial;
}

/// One change to the list of paused apps: an app put on it or taken off.
@immutable
class BlockChange {
  const BlockChange({
    required this.package,
    required this.label,
    required this.isBlocked,
    required this.at,
  });

  /// What stands in [package] when it was no app that changed: blocking as
  /// a whole was switched off for a while, [label] minutes, or back on.
  static const breakPackage = '~break';

  bool get isBreak => package == breakPackage;

  /// Empty where the system hides which app it was.
  final String package;
  final String label;

  /// Whether the app was put on the list; false when it was taken off.
  final bool isBlocked;
  final DateTime at;
}

/// What the user chose when the companion stepped in.
enum InterceptOutcome {
  resisted,
  continued,

  /// Opened at once with an emergency pass, without the wait.
  emergency,
}

/// How firmly the pause holds. A level fixes everything at once: how often
/// paused apps may be opened in a day, how long each opening waits, the
/// emergency passes, and the wait before blocking can be switched off.
///
/// Even the softest level waits about ten seconds: a short wait with a way
/// to turn back is what changes minds, and much longer ones mostly make
/// people give the app up. Passes are few, or they become the usual way in.
enum Strictness {
  gentle(
    opens: 0,
    waits: [10, 15, 20, 30, 45, 60],
    emergencyPasses: 3,
    breakWaitSeconds: 0,
  ),
  balanced(
    opens: 10,
    waits: [15, 30, 60, 120, 180, 300],
    emergencyPasses: 2,
    breakWaitSeconds: 10,
  ),
  strict(
    opens: 5,
    waits: [30, 60, 120, 240, 300],
    emergencyPasses: 1,
    breakWaitSeconds: 60,
  ),
  locked(
    opens: 3,
    waits: [60, 180, 300],
    emergencyPasses: 0,
    breakWaitSeconds: 180,
  );

  const Strictness({
    required this.opens,
    required this.waits,
    required this.emergencyPasses,
    required this.breakWaitSeconds,
  });

  /// How many times a day paused apps may be opened, or 0 for no limit.
  final int opens;

  /// Seconds to wait before the first, second, third… opening of a day, of
  /// all paused apps together. Past the end, the last one holds.
  final List<int> waits;

  /// Emergency passes in one day.
  final int emergencyPasses;

  /// Seconds to wait before blocking can be switched off for a while.
  /// Without it that would be a quicker way in than any opening.
  final int breakWaitSeconds;

  /// Seconds to wait once paused apps were opened [openedToday] times today.
  int waitAfter(int openedToday) =>
      waits[openedToday.clamp(0, waits.length - 1)];

  static Strictness byName(String? name) =>
      values.asNameMap()[name] ?? Strictness.balanced;
}

/// How often the user skipped or went ahead on one day.
@immutable
class InterceptCounts {
  const InterceptCounts({
    this.resisted = 0,
    this.continued = 0,
    this.emergency = 0,
    this.minutes = 0,
  });

  final int resisted;
  final int continued;

  /// Emergency passes used.
  final int emergency;

  /// Minutes of use asked for when going ahead, added up.
  final int minutes;
}

/// How much the user picked in the system's own app picker. Where that
/// picker is used (iOS) the app is never told which apps they are, only how
/// many.
@immutable
class BlockSelection {
  const BlockSelection({this.apps = 0, this.categories = 0, this.sites = 0});

  final int apps;
  final int categories;
  final int sites;

  int get total => apps + categories + sites;
}

/// A choice made on a pause screen the system drew, reported afterwards.
@immutable
class InterceptEvent {
  const InterceptEvent({
    required this.package,
    required this.outcome,
    required this.at,
  });

  final String package;
  final InterceptOutcome outcome;
  final DateTime at;
}

/// What a pause screen drawn by the system shows: today's list and the
/// texts around it, already in the language the app is using.
@immutable
class ShieldContent {
  const ShieldContent({
    required this.day,
    required this.items,
    required this.habits,
    required this.texts,
    this.quotes = const [],
    this.theme = '',
    this.rules = const ShieldRules(),
  });

  /// How hard the pause screen holds, as the user set it.
  final ShieldRules rules;

  /// The day [items] belongs to, as a day key.
  final String day;

  /// Titles of what is still open on [day].
  final List<String> items;

  /// Titles of the habits, which are all open again once [day] is over.
  final List<String> habits;

  /// Sayings in the user's language, each ready to show on one line.
  final List<String> quotes;

  /// The look the user chose: light, dark, or empty for the phone's own.
  final String theme;

  /// Texts by the name the platform code looks them up under.
  final Map<String, String> texts;

  Map<String, Object> toMap() => {
    'day': day,
    'items': items,
    'habits': habits,
    'quotes': quotes,
    'theme': theme,
    'texts': texts,
    'waitSeconds': interceptWaitSeconds,
    'passMinutes': passMinutes,
    ...rules.toMap(),
  };
}

/// What the system's pause screen needs to hold as hard as the app's own:
/// the pause screen is drawn while the app is not running, so it has to
/// work these out from what it was handed.
@immutable
class ShieldRules {
  const ShieldRules({
    this.waits = const [],
    this.opensLimit = 0,
    this.openedToday = 0,
    this.focusUntil,
  });

  /// The rules for [strictness] on a day with [openedToday] openings so
  /// far, with waits [penaltyFactor] times as long.
  factory ShieldRules.of({
    required Strictness strictness,
    required int openedToday,
    int penaltyFactor = 1,
    DateTime? focusUntil,
  }) => ShieldRules(
    waits: [
      for (final wait in strictness.waits)
        _capped(wait * penaltyFactor, penaltyFactor),
    ],
    opensLimit: strictness.opens,
    openedToday: openedToday,
    focusUntil: focusUntil,
  );

  static int _capped(int wait, int penaltyFactor) =>
      penaltyFactor > 1 && wait > penaltyWaitCeiling
      ? penaltyWaitCeiling
      : wait;

  /// Seconds to wait before the first, second, third… opening of a day.
  /// Past the end, the last one holds. Empty means the usual short wait.
  final List<int> waits;

  /// Openings allowed in one day, or 0 for no limit.
  final int opensLimit;

  /// Openings the app knows of today. The pause screen adds its own since.
  final int openedToday;

  /// While a focus session runs, nothing opens until then.
  final DateTime? focusUntil;

  /// Seconds to wait before the next opening.
  int get nextWait => waits.isEmpty
      ? interceptWaitSeconds
      : waits[openedToday.clamp(0, waits.length - 1)];

  /// Whether today's openings are used up.
  bool get isAtLimit => opensLimit > 0 && openedToday >= opensLimit;

  Map<String, Object> toMap() => {
    'waits': waits,
    'opensLimit': opensLimit,
    'openedToday': openedToday,
    'focusUntil': focusUntil?.millisecondsSinceEpoch ?? 0,
  };
}

/// Apps known to be easy to lose time in, offered first when installed.
/// Any other installed app can be chosen as well.
const temptingPackages = <String>{
  'com.instagram.android',
  'com.instagram.barcelona',
  'com.zhiliaoapp.musically',
  'com.zhiliaoapp.musically.go',
  'com.ss.android.ugc.trill',
  'com.ss.android.ugc.trill.go',
  'com.ss.android.ugc.aweme',
  'com.google.android.youtube',
  'com.facebook.katana',
  'com.facebook.lite',
  'com.twitter.android',
  'com.snapchat.android',
  'com.reddit.frontpage',
  'com.pinterest',
  'com.tumblr',
  'com.linkedin.android',
  'com.bereal.ft',
  'com.discord',
  'tv.twitch.android.app',
  'com.netflix.mediaclient',
  'tv.danmaku.bili',
  'com.bilibili.app.in',
  'com.smile.gifmaker',
  'com.kwai.video',
  'com.sina.weibo',
  'com.xingin.xhs',
  'com.vkontakte.android',
  'com.shopee.vn',
  'com.shopee.id',
  'com.shopee.ph',
  'com.shopee.th',
  'com.shopee.my',
  'com.shopee.sg',
  'com.lazada.android',
  'vn.tiki.app.tikiandroid',
  'com.amazon.mShop.android.shopping',
  'com.zzkko',
  'com.einnovation.temu',
  'com.alibaba.aliexpresshd',
};

/// Social media among them: what the app is first of all for. Only this
/// list decides it. The system's "social" category cannot: it also holds
/// mail and messaging apps, which nobody means to pause.
const socialPackages = <String>{
  'com.instagram.android',
  'com.instagram.barcelona',
  'com.zhiliaoapp.musically',
  'com.zhiliaoapp.musically.go',
  'com.ss.android.ugc.trill',
  'com.ss.android.ugc.trill.go',
  'com.ss.android.ugc.aweme',
  'com.google.android.youtube',
  'com.facebook.katana',
  'com.facebook.lite',
  'com.twitter.android',
  'com.snapchat.android',
  'com.reddit.frontpage',
  'com.pinterest',
  'com.tumblr',
  'com.bereal.ft',
  'tv.danmaku.bili',
  'com.bilibili.app.in',
  'com.smile.gifmaker',
  'com.kwai.video',
  'com.sina.weibo',
  'com.xingin.xhs',
  'com.vkontakte.android',
};

/// The system's own app categories that count as tempting: games, video,
/// social and news (the values of `ApplicationInfo.category` on Android).
const temptingCategories = <int>{0, 2, 4, 5};

/// Minutes of use granted when the user decides to open the app anyway,
/// unless they pick another of [passChoices].
const passMinutes = 5;

/// How long the user can ask to open a paused app for, in minutes.
const passChoices = [1, 5, 15];

/// Seconds the system's pause screen waits when it was handed no rules.
const interceptWaitSeconds = 15;

/// The longest a wait gets once a penalty has made it longer.
const penaltyWaitCeiling = 1200;

/// Walking away counts once in this many minutes. Opening a paused app and
/// skipping it over and over is one decision, not many.
const resistWindowMinutes = 15;
