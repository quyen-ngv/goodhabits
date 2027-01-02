import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

/// What money was spent on. The names are also what the assistant uses.
enum ExpenseCategory { food, transport, shopping, bills, fun, health, other }

@immutable
class Expense {
  const Expense({
    required this.id,
    required this.amount,
    required this.note,
    required this.category,
    required this.day,
    required this.createdAt,
    this.photoPath,
    this.minutes,
    this.billId,
    this.taskId,
  });

  final int id;

  /// A plain number in the user's own currency.
  final double amount;
  final String note;
  final ExpenseCategory category;

  /// The calendar day it was spent on.
  final DateTime day;
  final DateTime createdAt;

  /// A photo of the bill, if one was kept.
  final String? photoPath;

  /// The time of day it was spent at, in minutes after midnight, when the
  /// user set one.
  final int? minutes;

  /// The bill it is a payment of, if it comes back.
  final int? billId;

  /// The to-do that noted it when it was ticked off.
  final int? taskId;

  /// The time of day to show: the one the user set, else when it was noted.
  int get timeMinutes => minutes ?? createdAt.hour * 60 + createdAt.minute;

  /// The same expense with [photoPath] as its photo; null takes it away.
  Expense withPhoto(String? photoPath) => Expense(
    id: id,
    amount: amount,
    note: note,
    category: category,
    day: day,
    createdAt: createdAt,
    photoPath: photoPath,
    minutes: minutes,
    billId: billId,
    taskId: taskId,
  );

  /// The same expense as a payment of the bill [billId].
  Expense withBill(int billId) => Expense(
    id: id,
    amount: amount,
    note: note,
    category: category,
    day: day,
    createdAt: createdAt,
    photoPath: photoPath,
    minutes: minutes,
    billId: billId,
    taskId: taskId,
  );

  Expense edited({
    double? amount,
    String? note,
    ExpenseCategory? category,
    DateTime? day,
    int? minutes,
  }) => Expense(
    id: id,
    amount: amount ?? this.amount,
    note: note ?? this.note,
    category: category ?? this.category,
    day: day ?? this.day,
    createdAt: createdAt,
    photoPath: photoPath,
    minutes: minutes ?? this.minutes,
    billId: billId,
    taskId: taskId,
  );
}

double totalOf(Iterable<Expense> expenses) =>
    expenses.fold(0, (sum, expense) => sum + expense.amount);

/// The money the user counts in. Amounts are stored as plain numbers, so
/// changing it only changes the sign shown next to them.
enum Currency {
  vnd('đ', isAfter: true),
  usd(r'$'),
  eur('€', isAfter: true),
  gbp('£'),
  jpy('¥'),
  krw('₩'),
  thb('฿'),
  sgd(r'S$'),
  cny('元', isAfter: true),
  brl(r'R$'),
  rub('₽', isAfter: true),
  sek('kr', isAfter: true);

  const Currency(this.sign, {this.isAfter = false});

  final String sign;

  /// Whether the sign is written after the number, as in "45.000 đ".
  final bool isAfter;

  /// "VND", "USD" and so on.
  String get code => name.toUpperCase();

  /// The likeliest currency for someone using the app in [languageCode],
  /// until they choose one in Settings.
  static Currency forLanguage(String languageCode) =>
      switch (languageCode.split(RegExp('[_-]')).first) {
        'vi' => vnd,
        'de' || 'es' || 'fr' || 'it' || 'nl' => eur,
        'ja' => jpy,
        'ko' => krw,
        'zh' => cny,
        'pt' => brl,
        'ru' => rub,
        'sv' => sek,
        _ => usd,
      };

  /// The currency saved as [code], or null when there is no such one.
  static Currency? byCode(String? code) =>
      values.where((currency) => currency.code == code).firstOrNull;
}

/// [amount] in [currency], with the number the way [localeName] writes it.
String formatMoney(double amount, String localeName, Currency currency) {
  final format = NumberFormat.decimalPattern(localeName);
  // Money with cents shows both of them: "12.50", not "12.5".
  if (amount != amount.roundToDouble()) {
    format
      ..minimumFractionDigits = 2
      ..maximumFractionDigits = 2;
  }
  final text = format.format(amount);
  return currency.isAfter ? '$text ${currency.sign}' : '${currency.sign}$text';
}

/// [amount] in very few characters, for small places such as a day of the
/// calendar: "45k", "1,2tr", "3.5K".
String compactMoney(double amount, String localeName) {
  if (!localeName.startsWith('vi')) {
    return NumberFormat.compact(locale: localeName).format(amount);
  }
  String short(double value) {
    final text = value >= 100
        ? value.round().toString()
        : value.toStringAsFixed(1).replaceAll('.', ',');
    return text.endsWith(',0') ? text.substring(0, text.length - 2) : text;
  }

  return switch (amount) {
    >= 1e9 => '${short(amount / 1e9)}tỷ',
    >= 1e6 => '${short(amount / 1e6)}tr',
    >= 1e3 => '${short(amount / 1e3)}k',
    _ => amount.round().toString(),
  };
}

/// An expense as typed in one line, such as "cà phê 45k".
@immutable
class ExpenseDraft {
  const ExpenseDraft({
    required this.amount,
    required this.note,
    required this.category,
  });

  final double amount;
  final String note;

  /// A guess from the words of [note].
  final ExpenseCategory category;

  static final _amount = RegExp(
    r'(?<![\p{L}\d.,])(\d+(?:[.,]\d+)*)(?:\s?(k|nghìn|ngàn|tr|triệu|m)(\d{1,3})?)?(?![\p{L}\d])',
    caseSensitive: false,
    unicode: true,
  );

  /// Reads the amount out of [text]; what is left is the note. Understands
  /// "45k", "1tr2", "1.5tr", "45.000" and plain numbers. Null when there is
  /// no amount.
  static ExpenseDraft? parse(String text) {
    final matches = _amount.allMatches(text).toList();
    if (matches.isEmpty) return null;
    // "2 ly cà phê 45k": the number with a unit is the money.
    final match = matches.lastWhere(
      (match) => match.group(2) != null,
      orElse: () => matches.last,
    );
    final unit = switch (match.group(2)?.toLowerCase()) {
      null => 1,
      'k' || 'nghìn' || 'ngàn' => 1000,
      _ => 1000000,
    };
    var amount = number(match.group(1)!);
    final tail = match.group(3);
    if (tail != null) {
      // "1tr2" is 1.2 million.
      amount += int.parse(tail) / _pow10(tail.length);
    }
    // To the cent: 1.005 thousand is 1005, not a hair under it.
    amount = (amount * unit * 100).round() / 100;
    if (amount <= 0) return null;
    final note = (text.substring(0, match.start) + text.substring(match.end))
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return ExpenseDraft(
      amount: amount,
      note: note,
      category: guessCategory(note),
    );
  }

  /// "45.000" and "1,200,000" use the marks to group thousands; "1.5" and
  /// "1,5" as a decimal point.
  ///
  /// With both marks, as in "1,234.56" and "1.234,56", the one that comes
  /// last is the decimal point and the other groups thousands.
  static double number(String digits) {
    final lastDot = digits.lastIndexOf('.');
    final lastComma = digits.lastIndexOf(',');
    if (lastDot >= 0 && lastComma >= 0) {
      final point = lastDot > lastComma ? lastDot : lastComma;
      final whole = digits.substring(0, point).replaceAll(RegExp('[.,]'), '');
      return double.parse('$whole.${digits.substring(point + 1)}');
    }
    final parts = digits.split(RegExp('[.,]'));
    final isGrouped =
        parts.length > 1 && parts.skip(1).every((part) => part.length == 3);
    if (isGrouped || parts.length == 1) return double.parse(parts.join());
    return double.parse('${parts.first}.${parts.skip(1).join()}');
  }

  static int _pow10(int exponent) {
    var result = 1;
    for (var i = 0; i < exponent; i++) {
      result *= 10;
    }
    return result;
  }

  static const _keywords = {
    ExpenseCategory.food: [
      'ăn', 'cơm', 'phở', 'bún', 'cà phê', 'cafe', 'cf', 'trà', 'trà sữa',
      'bánh', 'coffee', 'lunch', 'dinner', 'breakfast', 'food', 'pizza',
      'tea', 'essen', 'kaffee', 'comida', 'café', 'repas', //
    ],
    ExpenseCategory.transport: [
      'xăng', 'grab', 'taxi', 'xe', 'gửi xe', 'bus', 'vé', 'fuel', 'gas',
      'train', 'parking', 'uber', 'benzin', 'essence', 'gasolina', //
    ],
    ExpenseCategory.shopping: [
      'mua', 'áo', 'quần', 'giày', 'shopee', 'lazada', 'clothes', 'shoes',
      'shopping', //
    ],
    ExpenseCategory.bills: [
      'điện', 'net', 'wifi', 'thuê', 'nhà', 'hóa đơn', 'rent', 'bill',
      'internet', 'miete', 'loyer', 'alquiler', //
    ],
    ExpenseCategory.fun: [
      'phim', 'game', 'nhậu', 'bia', 'karaoke', 'du lịch', 'movie', 'beer',
      'cinema', 'kino', //
    ],
    ExpenseCategory.health: [
      'thuốc', 'khám', 'gym', 'doctor', 'medicine', 'pharmacy', 'arzt', //
    ],
  };

  static ExpenseCategory guessCategory(String note) {
    final padded = ' ${note.toLowerCase()} ';
    for (final MapEntry(key: category, value: words) in _keywords.entries) {
      if (words.any((word) => padded.contains(' $word '))) return category;
    }
    return ExpenseCategory.other;
  }
}
