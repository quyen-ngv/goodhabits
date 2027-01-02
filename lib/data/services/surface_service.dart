import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// What the home-screen widget shows. It is drawn while the app is not
/// running, so it also carries what to show once [day] is over.
@immutable
class WidgetContent {
  const WidgetContent({
    required this.day,
    required this.name,
    required this.kind,
    required this.title,
    required this.titleNext,
    required this.items,
    required this.habits,
    required this.footer,
    required this.emptyText,
    required this.image,
    required this.imageNext,
    this.itemIds = const [],
    this.titles = const [],
    this.scenes = const {},
    this.spendToday = '',
    this.spendMonth = '',
    this.labels = const {},
    this.guard = const {},
    this.done = 0,
    this.total = 0,
    this.isLive = false,
  });

  /// Items done and items in all on [day].
  final int done;
  final int total;

  /// Whether today's list is kept on the Lock Screen and in the Dynamic
  /// Island for as long as something is open. Only iOS has such a place.
  final bool isLive;

  /// The day [items] belongs to, as a day key.
  final String day;

  /// The companion's name.
  final String name;

  /// The name of the character the user chose; the icon on the home
  /// screen follows it.
  final String kind;

  /// Headline on [day], and the one for the day after.
  final String title;
  final String titleNext;

  /// Titles of what is still open on [day].
  final List<String> items;

  /// Titles of the habits, all open again once [day] is over.
  final List<String> habits;

  /// A small line under the list; may be empty.
  final String footer;

  /// Shown in place of the list when nothing is open.
  final String emptyText;

  /// The companion as a PNG with today's plant, and with a fresh seed for
  /// the day after.
  final Uint8List image;
  final Uint8List imageNext;

  /// The task behind each of [items], so one can be ticked off from the
  /// widget.
  final List<int> itemIds;

  /// The title for each number of items still open, from none upwards,
  /// so the widget can count down as items are ticked off on it.
  final List<String> titles;

  /// The scenery behind the companion, as a PNG for each part of the day
  /// by its name ("morning", "day", "evening", "night").
  final Map<String, Uint8List> scenes;

  /// What was spent today and this month, written out with the currency.
  final String spendToday;
  final String spendMonth;

  /// The words on the widgets, in the language of the app: "spendToday",
  /// "spendMonth", "expense", "todo", "voice".
  final Map<String, String> labels;

  /// Today's numbers about the paused apps, which are what the widget is
  /// about: "walks" (times walked away), "opens" (times opened anyway),
  /// "waitedSeconds" (waited at the pause before opening), "savedMinutes"
  /// (an estimate: one visit not made for each walk away) and "openItems"
  /// (to-dos still open, for the small line).
  final Map<String, int> guard;

  Map<String, Object> toMap() => {
    'day': day,
    'name': name,
    'kind': kind,
    'title': title,
    'titleNext': titleNext,
    'items': items,
    'habits': habits,
    'footer': footer,
    'emptyText': emptyText,
    'image': image,
    'imageNext': imageNext,
    'itemIds': itemIds,
    'titles': titles,
    'scenes': scenes,
    'spendToday': spendToday,
    'spendMonth': spendMonth,
    'labels': labels,
    'guard': guard,
    'done': done,
    'total': total,
    'live': isLive,
  };
}

/// The places outside the app where the companion shows up: the widget on
/// the home screen, and the countdown while a paused app is open for a few
/// minutes (a quiet notification on Android, a Live Activity on iOS).
abstract interface class SurfaceService {
  /// Whether the screen is lit. A focus session asks when the app goes out
  /// of sight: a dark screen means the phone was put down, not another app.
  Future<bool> isScreenOn();

  /// Tells the platform a focus session runs until [until], so the paused
  /// apps stay shut for that long; null when no session is running.
  Future<void> setFocusUntil(DateTime? until);

  /// Whether the session was stopped outside the app (the button on the
  /// Live Activity). Asking takes it away.
  Future<bool> takeFocusStop();

  /// Fires when that happens while the app is running; [takeFocusStop] then
  /// answers true.
  Stream<void> get focusStops;

  Future<void> updateWidget(WidgetContent content);

  /// Shows the countdown until [endsAt].
  Future<void> startPass({
    required int minutes,
    required DateTime endsAt,
    required String title,
    required String body,
    required String name,
    required String channelName,
  });

  /// Pins a notification with a box to type an expense or a to-do into
  /// without opening the app. Does nothing where the platform has none.
  /// The `guide` shows how to write a line once it is pulled open. The
  /// `notYet` texts are for the platform to show by itself when a line
  /// could not be saved without the app being opened.
  Future<void> showQuickEntry({
    required String title,
    required String body,
    required String action,
    required String hint,
    required String guide,
    required String notYetTitle,
    required String notYetBody,
    required String channelName,
    required String resultChannelName,
  });

  Future<void> hideQuickEntry();

  /// The lines typed outside the app since the last call, oldest first:
  /// into the notification on Android, through Shortcuts on iOS.
  Future<List<({String text, DateTime at})>> takeQuickEntries();

  /// Fires when a line was typed into the notification while the app is
  /// running. [finishQuickEntry] must follow once it is dealt with.
  Stream<void> get quickEntries;

  /// Tells the user, outside the app, what became of a typed line.
  Future<void> showQuickResult({
    required String title,
    required String body,
    required bool isAdded,
  });

  /// Says that all typed lines were dealt with.
  Future<void> finishQuickEntry();

  /// The tasks ticked off on a widget since the last call.
  Future<List<int>> takeWidgetTicks();

  /// What the app was opened for from outside (a widget's button, a tile,
  /// a shortcut), or null when it was just opened. Asking takes it away.
  Future<LaunchAction?> takeLaunchAction();

  /// The same, for when the app was already running.
  Stream<LaunchAction> get launchActions;
}

/// What a button outside the app asks it to open at once.
enum LaunchAction {
  /// The sheet that notes an expense.
  expense,

  /// The sheet that adds a to-do.
  todo,

  /// The screen where the companion listens.
  voice,

  /// The line on the home screen, with the keyboard up.
  note;

  static LaunchAction? named(Object? name) =>
      name is String ? values.asNameMap()[name] : null;
}

class MethodChannelSurfaceService implements SurfaceService {
  static const _channel = MethodChannel('companion/surfaces');

  @override
  Future<void> setFocusUntil(DateTime? until) async {
    try {
      await _channel.invokeMethod<void>('setFocusUntil', {
        'until': until?.millisecondsSinceEpoch ?? 0,
      });
    } on MissingPluginException {
      // This platform keeps no apps shut during a session.
    }
  }

  @override
  Future<bool> isScreenOn() async {
    try {
      return await _channel.invokeMethod<bool>('isScreenOn') ?? false;
    } on MissingPluginException {
      // Where the platform cannot say, the session is left alone.
      return false;
    }
  }

  @override
  Future<void> updateWidget(WidgetContent content) =>
      _channel.invokeMethod<void>('updateWidget', content.toMap());

  @override
  Future<void> startPass({
    required int minutes,
    required DateTime endsAt,
    required String title,
    required String body,
    required String name,
    required String channelName,
  }) => _channel.invokeMethod<void>('startPass', {
    'minutes': minutes,
    'endsAt': endsAt.millisecondsSinceEpoch,
    'title': title,
    'body': body,
    'name': name,
    'channelName': channelName,
  });

  @override
  Future<void> showQuickEntry({
    required String title,
    required String body,
    required String action,
    required String hint,
    required String guide,
    required String notYetTitle,
    required String notYetBody,
    required String channelName,
    required String resultChannelName,
  }) async {
    try {
      await _channel.invokeMethod<void>('showQuickEntry', {
        'title': title,
        'body': body,
        'action': action,
        'hint': hint,
        'guide': guide,
        'notYetTitle': notYetTitle,
        'notYetBody': notYetBody,
        'channelName': channelName,
        'resultChannelName': resultChannelName,
      });
    } on MissingPluginException {
      // iOS has no notification to type into; Shortcuts does that there.
    }
  }

  @override
  Future<void> hideQuickEntry() async {
    try {
      await _channel.invokeMethod<void>('hideQuickEntry');
    } on MissingPluginException {
      // Nothing was shown.
    }
  }

  @override
  Future<List<({String text, DateTime at})>> takeQuickEntries() async {
    try {
      final lines = await _channel.invokeListMethod<Map<Object?, Object?>>(
        'takeQuickEntries',
      );
      return [
        for (final line in lines ?? const <Map<Object?, Object?>>[])
          if (line['text'] case final String text)
            (
              text: text,
              at: DateTime.fromMillisecondsSinceEpoch(
                (line['at'] as num?)?.toInt() ?? 0,
              ),
            ),
      ];
    } on MissingPluginException {
      return const [];
    }
  }

  @override
  Stream<void> get quickEntries {
    _listen();
    return _quickEntries.stream;
  }

  @override
  Future<void> showQuickResult({
    required String title,
    required String body,
    required bool isAdded,
  }) async {
    try {
      await _channel.invokeMethod<void>('showQuickResult', {
        'title': title,
        'body': body,
        'isAdded': isAdded,
      });
    } on MissingPluginException {
      // Shortcuts on iOS answers by itself.
    }
  }

  @override
  Future<void> finishQuickEntry() async {
    try {
      await _channel.invokeMethod<void>('finishQuickEntry');
    } on MissingPluginException {
      // Nothing is waiting for it.
    }
  }

  @override
  Future<List<int>> takeWidgetTicks() async {
    try {
      final ids = await _channel.invokeListMethod<Object?>('takeWidgetTicks');
      return [
        for (final id in ids ?? const [])
          if (id is num) id.toInt(),
      ];
    } on MissingPluginException {
      return const [];
    }
  }

  @override
  Future<LaunchAction?> takeLaunchAction() async {
    try {
      return LaunchAction.named(
        await _channel.invokeMethod<String>('takeLaunchAction'),
      );
    } on MissingPluginException {
      return null;
    }
  }

  @override
  Future<bool> takeFocusStop() async {
    try {
      return await _channel.invokeMethod<bool>('takeFocusStop') ?? false;
    } on MissingPluginException {
      // No button outside the app stops a session here.
      return false;
    }
  }

  final _launches = StreamController<LaunchAction>.broadcast();
  final _focusStops = StreamController<void>.broadcast();
  final _quickEntries = StreamController<void>.broadcast();
  bool _isListening = false;

  /// One handler takes everything the platform says by itself.
  void _listen() {
    if (_isListening) return;
    _isListening = true;
    _channel.setMethodCallHandler((call) async {
      switch (call.method) {
        case 'onLaunchAction':
          final action = LaunchAction.named(call.arguments);
          if (action != null) _launches.add(action);
        case 'onFocusStop':
          _focusStops.add(null);
        case 'onQuickEntry':
          _quickEntries.add(null);
      }
    });
  }

  @override
  Stream<LaunchAction> get launchActions {
    _listen();
    return _launches.stream;
  }

  @override
  Stream<void> get focusStops {
    _listen();
    return _focusStops.stream;
  }
}

/// Used where there is no widget and no countdown.
class NoSurfaceService implements SurfaceService {
  @override
  Future<bool> isScreenOn() async => false;

  @override
  Future<void> setFocusUntil(DateTime? until) async {}

  @override
  Future<bool> takeFocusStop() async => false;

  @override
  Stream<void> get focusStops => const Stream.empty();

  @override
  Future<void> updateWidget(WidgetContent content) async {}

  @override
  Future<void> startPass({
    required int minutes,
    required DateTime endsAt,
    required String title,
    required String body,
    required String name,
    required String channelName,
  }) async {}

  @override
  Future<void> showQuickEntry({
    required String title,
    required String body,
    required String action,
    required String hint,
    required String guide,
    required String notYetTitle,
    required String notYetBody,
    required String channelName,
    required String resultChannelName,
  }) async {}

  @override
  Future<void> hideQuickEntry() async {}

  @override
  Future<List<({String text, DateTime at})>> takeQuickEntries() async =>
      const [];

  @override
  Stream<void> get quickEntries => const Stream.empty();

  @override
  Future<void> showQuickResult({
    required String title,
    required String body,
    required bool isAdded,
  }) async {}

  @override
  Future<void> finishQuickEntry() async {}

  @override
  Future<List<int>> takeWidgetTicks() async => const [];

  @override
  Future<LaunchAction?> takeLaunchAction() async => null;

  @override
  Stream<LaunchAction> get launchActions => const Stream.empty();
}
