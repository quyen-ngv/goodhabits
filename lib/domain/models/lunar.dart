import 'dart:math' as math;

/// A day of the Vietnamese lunar calendar.
typedef LunarDate = ({int day, int month, int year, bool isLeapMonth});

/// The lunar day of the calendar day [date], for the time zone of Vietnam
/// (UTC+7). After the astronomical method of Hồ Ngọc Đức, which is what
/// printed Vietnamese calendars follow.
LunarDate lunarDate(DateTime date) {
  final dayNumber = _julianDay(date.day, date.month, date.year);
  final k = ((dayNumber - 2415021.076998695) / 29.530588853).floor();
  var monthStart = _newMoonDay(k + 1);
  if (monthStart > dayNumber) monthStart = _newMoonDay(k);

  var a11 = _lunarMonth11(date.year);
  var b11 = a11;
  int year;
  if (a11 >= monthStart) {
    year = date.year;
    a11 = _lunarMonth11(date.year - 1);
  } else {
    year = date.year + 1;
    b11 = _lunarMonth11(date.year + 1);
  }

  final day = dayNumber - monthStart + 1;
  final diff = ((monthStart - a11) / 29).floor();
  var isLeapMonth = false;
  var month = diff + 11;
  if (b11 - a11 > 365) {
    final leapMonthDiff = _leapMonthOffset(a11);
    if (diff >= leapMonthDiff) {
      month = diff + 10;
      isLeapMonth = diff == leapMonthDiff;
    }
  }
  if (month > 12) month -= 12;
  if (month >= 11 && diff < 4) year -= 1;
  return (day: day, month: month, year: year, isLeapMonth: isLeapMonth);
}

const _timeZone = 7.0;

int _julianDay(int day, int month, int year) {
  final a = (14 - month) ~/ 12;
  final y = year + 4800 - a;
  final m = month + 12 * a - 3;
  return day +
      (153 * m + 2) ~/ 5 +
      365 * y +
      y ~/ 4 -
      y ~/ 100 +
      y ~/ 400 -
      32045;
}

/// The day of the [k]-th new moon since 1900.
int _newMoonDay(int k) {
  final t = k / 1236.85;
  final t2 = t * t;
  final t3 = t2 * t;
  const dr = math.pi / 180;
  var jd1 = 2415020.75933 + 29.53058868 * k + 0.0001178 * t2 - 0.000000155 * t3;
  jd1 += 0.00033 * math.sin((166.56 + 132.87 * t - 0.009173 * t2) * dr);
  final m = 359.2242 + 29.10535608 * k - 0.0000333 * t2 - 0.00000347 * t3;
  final mpr = 306.0253 + 385.81691806 * k + 0.0107306 * t2 + 0.00001236 * t3;
  final f = 21.2964 + 390.67050646 * k - 0.0016528 * t2 - 0.00000239 * t3;
  var c1 =
      (0.1734 - 0.000393 * t) * math.sin(m * dr) +
      0.0021 * math.sin(2 * dr * m);
  c1 = c1 - 0.4068 * math.sin(mpr * dr) + 0.0161 * math.sin(dr * 2 * mpr);
  c1 = c1 - 0.0004 * math.sin(dr * 3 * mpr);
  c1 = c1 + 0.0104 * math.sin(dr * 2 * f) - 0.0051 * math.sin(dr * (m + mpr));
  c1 =
      c1 -
      0.0074 * math.sin(dr * (m - mpr)) +
      0.0004 * math.sin(dr * (2 * f + m));
  c1 =
      c1 -
      0.0004 * math.sin(dr * (2 * f - m)) -
      0.0006 * math.sin(dr * (2 * f + mpr));
  c1 =
      c1 +
      0.0010 * math.sin(dr * (2 * f - mpr)) +
      0.0005 * math.sin(dr * (2 * mpr + m));
  final double deltaT = t < -11
      ? 0.001 +
            0.000839 * t +
            0.0002261 * t2 -
            0.00000845 * t3 -
            0.000000081 * t * t3
      : -0.000278 + 0.000265 * t + 0.000262 * t2;
  return (jd1 + c1 - deltaT + 0.5 + _timeZone / 24).floor();
}

/// Which twelfth of its yearly path the sun is in on [dayNumber].
int _sunLongitude(int dayNumber) {
  final t = (dayNumber - 2451545.5 - _timeZone / 24) / 36525;
  final t2 = t * t;
  const dr = math.pi / 180;
  final m = 357.52910 + 35999.05030 * t - 0.0001559 * t2 - 0.00000048 * t * t2;
  final l0 = 280.46645 + 36000.76983 * t + 0.0003032 * t2;
  var dl = (1.914600 - 0.004817 * t - 0.000014 * t2) * math.sin(dr * m);
  dl +=
      (0.019993 - 0.000101 * t) * math.sin(dr * 2 * m) +
      0.000290 * math.sin(dr * 3 * m);
  var l = (l0 + dl) * dr;
  l -= math.pi * 2 * (l / (math.pi * 2)).floor();
  return (l / math.pi * 6).floor();
}

/// The first day of the eleventh lunar month of [year], the month that
/// holds the winter solstice.
int _lunarMonth11(int year) {
  final off = _julianDay(31, 12, year) - 2415021;
  final k = (off / 29.530588853).floor();
  var newMoon = _newMoonDay(k);
  if (_sunLongitude(newMoon) >= 9) newMoon = _newMoonDay(k - 1);
  return newMoon;
}

/// How many months after the eleventh month starting on [a11] the leap
/// month comes.
int _leapMonthOffset(int a11) {
  final k = ((a11 - 2415021.076998695) / 29.530588853 + 0.5).floor();
  var i = 1;
  var arc = _sunLongitude(_newMoonDay(k + i));
  int last;
  do {
    last = arc;
    i++;
    arc = _sunLongitude(_newMoonDay(k + i));
  } while (arc != last && i < 14);
  return i - 1;
}

/// The calendar day the lunar [day] of [month] falls on in the lunar
/// [year]. A day the month does not have (the 30th of a 29-day month) is
/// its last day; in a year with a leap month the ordinary month is meant.
DateTime solarDate(int day, int month, int year) {
  final int a11;
  final int b11;
  if (month < 11) {
    a11 = _lunarMonth11(year - 1);
    b11 = _lunarMonth11(year);
  } else {
    a11 = _lunarMonth11(year);
    b11 = _lunarMonth11(year + 1);
  }
  final k = (0.5 + (a11 - 2415021.076998695) / 29.530588853).floor();
  var offset = month - 11;
  if (offset < 0) offset += 12;
  if (b11 - a11 > 365 && offset >= _leapMonthOffset(a11)) offset += 1;
  final monthStart = _newMoonDay(k + offset);
  final length = _newMoonDay(k + offset + 1) - monthStart;
  final dayNumber = monthStart + (day < length ? day : length) - 1;
  // Day number 2451545 is the first of January 2000.
  return DateTime(2000, 1, 1 + (dayNumber - 2451545));
}

const _stems = [
  'Giáp',
  'Ất',
  'Bính',
  'Đinh',
  'Mậu',
  'Kỷ',
  'Canh',
  'Tân',
  'Nhâm',
  'Quý',
];
const _branches = [
  'Tý',
  'Sửu',
  'Dần',
  'Mão',
  'Thìn',
  'Tỵ',
  'Ngọ',
  'Mùi',
  'Thân',
  'Dậu',
  'Tuất',
  'Hợi',
];

/// The Vietnamese name of the lunar [year], such as "Bính Ngọ" for 2026.
String lunarYearName(int year) =>
    '${_stems[(year + 6) % 10]} ${_branches[(year + 8) % 12]}';
