import 'package:companion/domain/models/expense.dart';
import 'package:companion/domain/models/quick_entry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // A Thursday.
  final now = DateTime(2026, 12, 31, 10);

  QuickExpense expense(String text, {bool isCapture = false}) =>
      parseQuickEntry(text, now, isCapture: isCapture)! as QuickExpense;
  QuickTodo todo(String text, {bool isCapture = false}) =>
      parseQuickEntry(text, now, isCapture: isCapture)! as QuickTodo;

  group('spending', () {
    test('a line that says it is spending', () {
      final entry = expense('spend 300k lunch with An');
      expect(entry.draft.amount, 300000);
      expect(entry.draft.note, 'lunch with An');
      expect(entry.draft.category, ExpenseCategory.food);
    });

    test('in other languages', () {
      expect(expense('chi 45k cà phê').draft.amount, 45000);
      expect(expense('mua áo 1tr2').draft.amount, 1200000);
      expect(expense('bezahlt 12,50 Kaffee').draft.amount, 12.5);
      expect(expense('gasté 8 café').draft.note, 'café');
      expect(expense('支出 500円 コーヒー').draft.amount, 500);
      expect(expense('купил 300 хлеб').draft.note, 'хлеб');
    });

    test('an amount that says it is money needs no word', () {
      expect(expense('cafe 45k').draft.amount, 45000);
      expect(expense(r'coffee $5').draft.note, 'coffee');
      expect(expense('コーヒー500円').draft.amount, 500);
      expect(expense('午餐 3万').draft.amount, 30000);
      expect(expense('커피 4500원').draft.note, '커피');
    });

    test('a bare number is spending only in a box for entries', () {
      expect(parseQuickEntry('15 cafe', now), isNull);
      expect(expense('15 cafe', isCapture: true).draft.amount, 15);
    });
  });

  group('to-dos', () {
    test('with a day and a time', () {
      final entry = todo('todo call mum tomorrow 9am');
      expect(entry.title, 'call mum');
      expect(entry.day, DateTime(2027, 1, 1));
      expect(entry.minutes, 9 * 60);
    });

    test('Vietnamese', () {
      final entry = todo('nhắc họp nhóm lúc 12h30 ngày 3');
      expect(entry.title, 'họp nhóm');
      expect(entry.day, DateTime(2027, 1, 3));
      expect(entry.minutes, 12 * 60 + 30);
      expect(todo('việc nộp báo cáo chiều mai 3h').minutes, 15 * 60);
    });

    test('other languages', () {
      expect(todo('Aufgabe Zahnarzt morgen um 15 Uhr').minutes, 15 * 60);
      expect(todo('tarea llamar a Ana el 5').day, DateTime(2027, 1, 5));
      expect(todo('タスク 買い物 明日 9時').day, DateTime(2027, 1, 1));
      expect(todo('할 일 운동 내일 오후 7시').minutes, 19 * 60);
      expect(todo('提醒 开会 1月3日 下午3点').day, DateTime(2027, 1, 3));
      expect(todo('задача купить хлеб завтра').title, 'купить хлеб');
    });

    test('a weekday is the next one', () {
      expect(todo('todo gym monday').day, DateTime(2027, 1, 4));
      expect(todo('todo gym thursday').day, DateTime(2027, 1, 7));
    });

    test('a date written out', () {
      expect(todo('todo dentist 15/1 14:00').day, DateTime(2027, 1, 15));
      expect(todo('todo pay rent 12 am').minutes, 0);
    });

    test('a chat line that says nothing of the kind is left alone', () {
      expect(parseQuickEntry('I feel tired today', now), isNull);
      expect(todo('buy milk', isCapture: true).title, 'buy milk');
    });
  });
}
