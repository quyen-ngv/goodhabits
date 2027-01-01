import 'package:companion/domain/models/quick_entry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // A Thursday, ten in the morning.
  final now = DateTime(2026, 12, 31, 10);

  QuickTodo todo(String text, {bool isCapture = false}) =>
      parseQuickEntry(text, now, isCapture: isCapture)! as QuickTodo;
  QuickExpense expense(String text, {bool isCapture = false}) =>
      parseQuickEntry(text, now, isCapture: isCapture)! as QuickExpense;

  test('"mai" alone is tomorrow, in a chat too', () {
    final entry = todo('Mai ăn trưa 12h');
    expect(entry.title, 'ăn trưa');
    expect(entry.day, DateTime(2027, 1, 1));
    expect(entry.minutes, 12 * 60);

    expect(todo('họp nhóm 9h mai').day, DateTime(2027, 1, 1));
    expect(todo('mốt đi khám răng', isCapture: true).day, DateTime(2027, 1, 2));
    // In the middle of a line it is somebody's name.
    final call = todo('gọi chị Mai lấy đồ 15h');
    expect(call.title, 'gọi chị Mai lấy đồ');
    expect(call.day, isNull);
  });

  test('the part of the day sets the hour without eating the title', () {
    final dinner = todo('ăn tối 7h');
    expect(dinner.title, 'ăn tối');
    expect(dinner.minutes, 19 * 60);

    final gym = todo('tập gym 6h sáng mai');
    expect(gym.title, 'tập gym');
    expect(gym.minutes, 6 * 60);
    expect(gym.day, DateTime(2027, 1, 1));

    expect(todo('ngủ trưa 1h').minutes, 13 * 60);
    final call = todo('call the bank at 3 in the afternoon');
    expect(call.title, 'call the bank');
    expect(call.minutes, 15 * 60);
    expect(todo('午後3時 歯医者').title, '歯医者');
  });

  test('half hours and counted times', () {
    expect(todo('đón con 4h rưỡi chiều').minutes, 16 * 60 + 30);
    expect(todo('họp 7 giờ 30').minutes, 7 * 60 + 30);
    expect(todo('half past 7 run').minutes, 7 * 60 + 30);

    final soon = todo('uống thuốc 30 phút nữa');
    expect(soon.title, 'uống thuốc');
    expect(soon.minutes, 10 * 60 + 30);
    expect(soon.day, DateTime(2026, 12, 31));
    expect(todo('check the oven in 2 hours').minutes, 12 * 60);

    expect(
      todo('nộp báo cáo 3 ngày nữa', isCapture: true).day,
      DateTime(2027, 1, 3),
    );
    expect(
      todo('pay rent in 5 days', isCapture: true).day,
      DateTime(2027, 1, 5),
    );
  });

  test('next week', () {
    expect(todo('họp thứ 2 tuần sau 9h').day, DateTime(2027, 1, 4));
    expect(
      todo('dentist next week', isCapture: true).day,
      DateTime(2027, 1, 7),
    );
    expect(todo('họp vào thứ 2', isCapture: true).title, 'họp');
  });

  test('money with a day', () {
    final coffee = expense('cà phê 45k hôm qua');
    expect(coffee.draft.amount, 45000);
    expect(coffee.draft.note, 'cà phê');
    expect(coffee.day, DateTime(2026, 12, 30));
    expect(expense('chi 300k ăn trưa').day, isNull);
    // Money still to be paid is something to do.
    final rent = todo('mai trả 3tr tiền nhà');
    expect(rent.day, DateTime(2027, 1, 1));
  });

  test('a chat line that is talk stays talk', () {
    expect(parseQuickEntry('mai trời có mưa không?', now), isNull);
    expect(parseQuickEntry('hôm nay mình mệt quá', now), isNull);
    expect(parseQuickEntry('cảm ơn nhé', now), isNull);
  });

  group('lines that only look like money or a day', () {
    // A Tuesday in March, half past nine.
    final march = DateTime(2026, 3, 10, 9, 30);
    QuickEntry? read(String text, {bool isCapture = false}) =>
        parseQuickEntry(text, march, isCapture: isCapture);

    test('"am" is a word unless it follows an hour', () {
      final lunch = read('I am at lunch at 12', isCapture: true)! as QuickTodo;
      expect(lunch.minutes, 12 * 60);
      final early = read('meeting at 7 am')! as QuickTodo;
      expect(early.minutes, 7 * 60);
      final night = read('call at 12 am tomorrow')! as QuickTodo;
      expect(night.minutes, 0);
    });

    test('a distance is not spending', () {
      expect(read('ran 5k'), isNull);
      expect(read('chạy bộ 10k'), isNull);
      expect(read('ran 5k', isCapture: true), isA<QuickTodo>());
      // The same number after something bought is money.
      expect(read('shoes 5k'), isA<QuickExpense>());
    });

    test('a count of things bought is not their price', () {
      expect(read('mua 2 hộp sữa'), isNull);
      expect(read('bought 2 tickets'), isNull);
      expect(read('mua 2 hộp sữa', isCapture: true), isA<QuickTodo>());
      // With a price it is spending again, and after "spent" always.
      final milk = read('mua 2 hộp sữa 60k')! as QuickExpense;
      expect(milk.draft.amount, 60000);
      final coffee = read('spent 5 on coffee')! as QuickExpense;
      expect(coffee.draft.amount, 5);
    });

    test('a greeting is not something to do tomorrow', () {
      for (final line in ['Guten Morgen', 'hasta mañana', 'à demain!']) {
        expect(read(line), isNull, reason: line);
        final kept = read(line, isCapture: true)! as QuickTodo;
        expect(kept.day, isNull, reason: line);
        expect(kept.title, line, reason: line);
      }
      // What follows the greeting is still read.
      final call = read('Guten Morgen, todo Zahnarzt anrufen')! as QuickTodo;
      expect(call.title, 'Zahnarzt anrufen');
      expect(call.day, isNull);
    });

    test('spending with a date behind us was on that day', () {
      final coffee = read('coffee 45k 3/1')! as QuickExpense;
      expect(coffee.draft.note, 'coffee');
      expect(coffee.day, DateTime(2026, 1, 3));
      final lunch =
          read('lunch 12.50 on 2 Jan', isCapture: true)! as QuickExpense;
      expect(lunch.draft.amount, 12.5);
      expect(lunch.day, DateTime(2026, 1, 2));
      // A date still to come is a plan.
      final rent = read('pay rent 3tr 25/12')! as QuickTodo;
      expect(rent.day, DateTime(2026, 12, 25));
      // And one far behind is nearer as next year's.
      final later =
          parseQuickEntry('pay rent 3tr 5/1', DateTime(2026, 12, 31, 10))!
              as QuickTodo;
      expect(later.day, DateTime(2027, 1, 5));
    });
  });
}
