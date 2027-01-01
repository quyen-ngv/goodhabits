import 'package:companion/domain/models/heads_up.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  DateTime at(int hour, [int minute = 0]) =>
      DateTime(2026, 3, 10, hour, minute);

  test('the companion writes a quarter of an hour ahead', () {
    expect(headsUpAt(at(14), isAlarm: false), at(13, 45));
  });

  test('it stays quiet early and late', () {
    expect(headsUpAt(at(7, 30), isAlarm: false), isNull);
    expect(headsUpAt(at(23), isAlarm: false), isNull);
    expect(headsUpAt(at(0, 5), isAlarm: false), isNull);
  });

  test('it never wakes somebody before their alarm does', () {
    expect(headsUpAt(at(8, 30), isAlarm: true), isNull);
    expect(headsUpAt(at(8, 30), isAlarm: false), isNotNull);
    expect(headsUpAt(at(14), isAlarm: true), isNotNull);
  });
}
