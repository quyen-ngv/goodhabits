import 'package:companion/domain/models/expense.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('money with cents shows both of them', () {
    expect(formatMoney(12.5, 'en', Currency.usd), r'$12.50');
    expect(formatMoney(12, 'en', Currency.usd), r'$12');
    expect(formatMoney(1234.56, 'de', Currency.eur), '1.234,56 €');
    expect(formatMoney(45000, 'vi', Currency.vnd), '45.000 đ');
  });

  group('ExpenseDraft.parse', () {
    ExpenseDraft parsed(String text) => ExpenseDraft.parse(text)!;

    test('reads thousands written with k', () {
      final draft = parsed('cà phê 45k');

      expect(draft.amount, 45000);
      expect(draft.note, 'cà phê');
      expect(draft.category, ExpenseCategory.food);
    });

    test('reads millions with a tail', () {
      expect(parsed('tiền nhà 1tr2').amount, 1200000);
      expect(parsed('1.5tr laptop').amount, 1500000);
      expect(parsed('2 triệu').amount, 2000000);
    });

    test('tells grouping marks from a decimal point', () {
      expect(parsed('45.000 xăng').amount, 45000);
      expect(parsed('rent 1,200,000').amount, 1200000);
      expect(parsed('coffee 4.50').amount, 4.5);
      expect(parsed('Kaffee 4,50').amount, 4.5);
    });

    test('with both marks the last one is the decimal point', () {
      expect(parsed('laptop 1,234.56').amount, 1234.56);
      expect(parsed('Laptop 1.234,56').amount, 1234.56);
      expect(parsed('car 1,234,567.5').amount, 1234567.5);
    });

    test('takes the number with a unit as the money', () {
      final draft = parsed('2 ly trà sữa 90k');

      expect(draft.amount, 90000);
      expect(draft.note, '2 ly trà sữa');
    });

    test('a number inside a word is not money', () {
      expect(ExpenseDraft.parse('grab về q7'), isNull);
    });

    test('nothing without an amount', () {
      expect(ExpenseDraft.parse('cà phê'), isNull);
      expect(ExpenseDraft.parse('free 0'), isNull);
    });

    test('guesses the category from whole words only', () {
      expect(parsed('grab 30k').category, ExpenseCategory.transport);
      expect(parsed('khăn 30k').category, ExpenseCategory.other);
    });
  });

  test('formatMoney writes Vietnamese amounts with their sign', () {
    expect(formatMoney(45000, 'vi', Currency.vnd), '45.000 đ');
    expect(formatMoney(1200.5, 'en', Currency.usd), r'$1,200.50');
    expect(formatMoney(300000, 'en', Currency.vnd), '300,000 đ');
    expect(Currency.forLanguage('vi'), Currency.vnd);
    expect(Currency.forLanguage('fr_FR'), Currency.eur);
    expect(Currency.byCode('KRW'), Currency.krw);
    expect(Currency.byCode(null), isNull);
  });
}
