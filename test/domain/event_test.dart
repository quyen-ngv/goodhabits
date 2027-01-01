import 'package:companion/domain/models/event.dart';
import 'package:companion/domain/models/lunar.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('lunar new year falls on the printed days', () {
    expect(solarDate(1, 1, 2026), DateTime(2026, 2, 17));
    expect(solarDate(1, 1, 2027), DateTime(2027, 2, 6));
    expect(solarDate(15, 8, 2026), DateTime(2026, 9, 25));
  });

  test('a lunar day and back is the same day', () {
    for (var offset = 0; offset < 800; offset += 7) {
      final day = DateTime(2025, 1, 1 + offset);
      final lunar = lunarDate(day);
      if (lunar.isLeapMonth) continue;
      expect(solarDate(lunar.day, lunar.month, lunar.year), day);
    }
  });

  test('a yearly lunar day comes round again after it has passed', () {
    const memorial = LifeEvent(
      title: 'Memorial',
      calendar: EventCalendar.lunar,
      day: 1,
      month: 1,
      repeatsYearly: true,
    );
    expect(memorial.nextOn(DateTime(2026, 2, 17)), DateTime(2026, 2, 17));
    expect(memorial.nextOn(DateTime(2026, 2, 18)), DateTime(2027, 2, 6));
    expect(memorial.isOn(DateTime(2027, 2, 6)), isTrue);
  });

  test('a single day is over once it has passed', () {
    const meeting = LifeEvent(
      title: 'Meeting',
      calendar: EventCalendar.solar,
      day: 5,
      month: 1,
      year: 2027,
    );
    expect(meeting.nextOn(DateTime(2026, 12, 31)), DateTime(2027, 1, 5));
    expect(meeting.nextOn(DateTime(2027, 1, 6)), isNull);
    expect(daysBetween(DateTime(2026, 12, 31, 23), DateTime(2027, 1, 5)), 5);
  });

  test('the year has its Vietnamese name', () {
    expect(lunarYearName(2026), 'Bính Ngọ');
  });
}
