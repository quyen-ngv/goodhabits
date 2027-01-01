import 'package:companion/domain/models/lunar.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('lunar new year falls where the calendars print it', () {
    for (final (date, year) in [
      (DateTime(2024, 2, 10), 2024),
      (DateTime(2025, 1, 29), 2025),
      (DateTime(2026, 2, 17), 2026),
      (DateTime(2027, 2, 6), 2027),
    ]) {
      expect(lunarDate(date), (
        day: 1,
        month: 1,
        year: year,
        isLeapMonth: false,
      ), reason: '$date');
    }
  });

  test('ordinary days and the leap month', () {
    // Mid-autumn 2025 and the day before Tết 2026.
    expect(lunarDate(DateTime(2025, 10, 6)), (
      day: 15,
      month: 8,
      year: 2025,
      isLeapMonth: false,
    ));
    expect(lunarDate(DateTime(2026, 2, 16)).month, 12);
    expect(lunarDate(DateTime(2026, 2, 16)).year, 2025);
    // 2025 has a leap sixth month, which starts on 25 July.
    expect(lunarDate(DateTime(2025, 7, 25)), (
      day: 1,
      month: 6,
      year: 2025,
      isLeapMonth: true,
    ));
  });
}
