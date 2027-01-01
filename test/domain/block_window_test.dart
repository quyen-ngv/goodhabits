import 'package:companion/domain/models/block_window.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // The tenth of March 2026 is a Tuesday.
  final sleep = BlockWindow.suggested(BlockWindowKind.sleep);

  test('is offered switched off', () {
    for (final kind in BlockWindowKind.values) {
      expect(BlockWindow.suggested(kind).isOn, isFalse);
      expect(
        BlockWindow.suggested(kind).spanAt(DateTime(2026, 3, 10, 23)),
        isNull,
      );
    }
  });

  test('a window over midnight runs until the next morning', () {
    final on = sleep.copyWith(isOn: true);

    expect(on.length, 8 * 60 + 30);
    expect(on.spanAt(DateTime(2026, 3, 10, 22, 29)), isNull);
    expect(
      on.spanAt(DateTime(2026, 3, 10, 22, 30))!.end,
      DateTime(2026, 3, 11, 7),
    );
    expect(
      on.spanAt(DateTime(2026, 3, 11, 6, 59))!.start,
      DateTime(2026, 3, 10, 22, 30),
    );
    expect(on.spanAt(DateTime(2026, 3, 11, 7)), isNull);
  });

  test('the weekday is the one it starts on', () {
    final tuesdays = sleep.copyWith(
      isOn: true,
      weekdays: 1 << (DateTime.tuesday - 1),
    );

    expect(tuesdays.spanAt(DateTime(2026, 3, 11, 6)), isNotNull);
    expect(tuesdays.spanAt(DateTime(2026, 3, 11, 23)), isNull);
    // The only day left cannot be taken away.
    expect(tuesdays.toggleWeekday(DateTime.tuesday), tuesdays);
  });

  test('of several at once the one that lasts longest counts', () {
    final span = activeSpan([
      sleep.copyWith(isOn: true),
      BlockWindow.suggested(
        BlockWindowKind.study,
      ).copyWith(isOn: true, endMinutes: 23 * 60),
    ], DateTime(2026, 3, 10, 22, 45));

    expect(span!.kind, BlockWindowKind.sleep);
  });

  test('survives being saved, and nonsense is dropped', () {
    final on = sleep.copyWith(isOn: true, startMinutes: 21 * 60);

    expect(BlockWindow.fromJson(on.toJson()), on);
    expect(BlockWindow.fromJson({'kind': 'party'}), isNull);
    expect(BlockWindow.fromJson(null), isNull);
  });
}
