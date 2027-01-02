import 'package:flutter/foundation.dart';

import 'event.dart';
import 'expense.dart';
import 'lunar.dart';

/// One line the user typed, read on the phone without any server:
/// "spend 300k lunch", "todo call mum tomorrow 9am", "コーヒー 500円".
@immutable
sealed class QuickEntry {
  const QuickEntry();
}

class QuickExpense extends QuickEntry {
  const QuickExpense(this.draft, {this.day});

  final ExpenseDraft draft;

  /// The day it was spent on when the line says so ("yesterday").
  final DateTime? day;
}

class QuickTodo extends QuickEntry {
  const QuickTodo({required this.title, this.day, this.minutes, this.weekdays});

  final String title;

  /// The day it is for; null for one that is simply open.
  final DateTime? day;

  /// The time to be reminded at, as minutes after midnight.
  final int? minutes;

  /// The days of the week it comes back on, one bit each with Monday first
  /// as in `Schedule.weekdays`; null for one that is done once.
  final int? weekdays;
}

/// A day for the calendar: "mum's birthday 12/3".
class QuickEvent extends QuickEntry {
  const QuickEvent(this.event);

  final LifeEvent event;
}

class QuickNote extends QuickEntry {
  const QuickNote(this.body);

  final String body;
}

/// Reads [text] as an expense or a to-do, or returns null when it is neither.
///
/// It needs no setting for the language: the words of every language the
/// app speaks are tried. In a chat a line has to say what it is ("spend",
/// "todo", or an amount such as "45k"); with [isCapture], for a box that
/// only takes entries, every line is one. [isMonthFirst] is for places
/// that write "1/3" for January the 3rd.
QuickEntry? parseQuickEntry(
  String text,
  DateTime now, {
  bool isCapture = false,
  bool isMonthFirst = false,
}) {
  var line = text.trim().split('\n').first.trim();
  if (line.isEmpty) return null;

  // "Guten Morgen" and "hasta mañana" are said, not planned: the morning
  // and the tomorrow in them are no day to do something on.
  final greeting = _greeting.firstMatch(line);
  if (greeting != null) {
    final rest =
        '${line.substring(0, greeting.start)} ${line.substring(greeting.end)}'
            .replaceAll(_edges, '');
    if (rest.isEmpty) return isCapture ? QuickTodo(title: line) : null;
    line = rest;
  }

  final when = _When.read(line, now, isMonthFirst: isMonthFirst);
  final today = DateTime(now.year, now.month, now.day);
  final afterSpend = _stripLead(line, _spendWords);
  // "ran 5k" is a distance, not five thousand of anything.
  final hasMoney = _hasMoney(line);
  // "coffee 45k 3/1" in March was bought in January, not planned for the
  // January to come.
  final passed = afterSpend != null || hasMoney || isCapture
      ? when.passed
      : null;
  // "salary 10tr" came in; it was not spent.
  final isIncome = _stripLead(line, _incomeWords) != null;
  final isLater =
      passed == null && when.day != null && when.day!.isAfter(today);

  // "pay rent in 5 days" is still to do.
  if (afterSpend != null && !isLater) {
    // "buy milk" has no amount, and "buy 2 cartons of milk" only a count:
    // neither is spending after all.
    final isCount = _stripLead(line, _buyWords) != null && _isCount(afterSpend);
    final spending = isCount ? null : _spending(afterSpend, now, isMonthFirst);
    if (spending != null) return spending;
  }
  final afterTodo = _stripLead(line, _todoWords);
  if (afterTodo != null) return _todo(afterTodo, now, isMonthFirst);
  if (_todoTail.hasMatch(line) && !_question.hasMatch(line)) {
    return _todo(line, now, isMonthFirst);
  }
  // "coffee 45k yesterday" was spent; "pay rent 3tr tomorrow" is to do.
  if (hasMoney && !isIncome && !isLater && when.minutes == null) {
    final spending = _spending(line, now, isMonthFirst);
    if (spending != null && spending.draft.note.isNotEmpty) return spending;
  }
  if (isCapture) {
    if (!isIncome &&
        (when.day == null || passed != null) &&
        when.minutes == null) {
      final written = passed == null ? line : when.rest.replaceAll(_edges, '');
      final draft = _expense(written);
      if (draft != null &&
          draft.note.isNotEmpty &&
          RegExp(r'^\d|\d$').hasMatch(written)) {
        return QuickExpense(draft, day: passed);
      }
    }
    return _todo(line, now, isMonthFirst);
  }
  // In a chat, a line that names a later day or a time is a to-do, unless
  // it asks something. A time today that is already behind us is a diary
  // line ("woke up at 7 today"), not something to do.
  final isQuestion = _question.hasMatch(line);
  final minutes = when.minutes;
  final isBehind =
      when.day == today &&
      minutes != null &&
      minutes <= now.hour * 60 + now.minute;
  final isAhead = minutes != null && !isBehind && !_yesterday.hasMatch(line);
  if ((isLater || isAhead) && !isQuestion) {
    return _todo(line, now, isMonthFirst);
  }
  return null;
}

final _question = RegExp('[?？]');

/// Whether [text] names an amount of money. "ran 5k" is a distance, not
/// five thousand of anything.
bool _hasMoney(String text) =>
    _moneyMark.hasMatch(text) && !_distance.hasMatch(text);

/// Words left hanging at the end once the day and time are out: "họp vào".
final _dangling = RegExp(
  r'\s+(?:vào|lúc|at|on|um|am|a las|a la|às|à|el|le|il|op|om|в|на|på)$',
  caseSensitive: false,
  unicode: true,
);

QuickTodo? _todo(String text, DateTime now, bool isMonthFirst) {
  final repeat = _repeat(text, now);
  final when = _When.read(
    repeat?.rest ?? text,
    now,
    isMonthFirst: isMonthFirst,
    // "every evening at 9" is nine in the evening.
    dayPartIn: text,
  );
  final title = when.rest
      .replaceAll(RegExp(r'\s+'), ' ')
      .replaceAll(RegExp(r'^[\s,;:.\-–]+|[\s,;:\-–]+$'), '')
      .replaceFirst(_dangling, '');
  return title.isEmpty
      ? null
      : QuickTodo(
          title: title,
          day: repeat == null ? when.day : null,
          minutes: when.minutes,
          weekdays: repeat?.weekdays,
        );
}

final _yesterday = _words([
  'yesterday', 'hôm qua', 'gestern', 'ayer', 'hier', '昨日', '어제', '昨天', //
  'ontem', 'ieri', 'gisteren', 'вчера', 'igår', 'i går',
  'hqua', 'bữa qua', 'tối qua', 'đêm qua', 'sáng qua', 'trưa qua',
  'chiều qua', 'last night', 'gestern abend', 'anoche', 'hier soir', '昨晚',
  '昨夜', '어젯밤', 'ontem à noite', 'ieri sera', 'gisteravond',
  'вчера вечером', 'igår kväll', 'i går kväll',
]);

final _dayBefore = _words([
  'day before yesterday', 'hôm kia', 'vorgestern', 'anteayer', 'avant-hier', //
  '一昨日', 'おととい', '그저께', '前天', 'anteontem', "l'altro ieri", 'eergisteren',
  'позавчера', 'i förrgår',
]);

/// Marks and spaces at either end of a line.
final _edges = RegExp(r'^[\s,;:.!¡\-–]+|[\s,;:.!\-–]+$');

/// Things people say to each other that hold a word for a day or a time.
final _greeting = _words([
  'good morning', 'good night', 'see you tomorrow', 'see you tmr', //
  'guten morgen', 'bis morgen', 'buenos días', 'hasta mañana',
  'à demain', 'a demain', 'a domani', 'até amanhã', 'tot morgen',
  'goedemorgen', 'до завтра', 'vi ses imorgon', 'god morgon', 'hẹn mai',
  'hẹn gặp ngày mai', 'mai gặp', 'また明日', 'おはよう', '明天见', '明天見',
  '내일 봐', '내일 봐요',
]);

/// A distance covered: "ran 5k", "chạy bộ 10k".
final _distance = _pattern(
  r'(?<![\p{L}])(?:run|ran|running|jog|jogged|jogging|walk|walked|walking|'
  r'hike|hiked|bike|biked|cycle|cycled|swim|swam|row|rowed|chạy bộ|chạy|đi bộ|'
  r'đạp xe|bơi|laufen|gelaufen|joggen|gejoggt|correr|corrí|courir|couru|'
  r'corri|correre|corso|gelopen|rennen|бег|пробежал|пробежала|sprang|löpte)'
  r'\s+(?:[\p{L}]+\s+)?\d+(?:[.,]\d+)?\s?(?:k|km)(?![\p{L}])',
);

/// Words that lead from an amount to what it was for: "spent 5 on coffee".
const _forWords =
    'on|for|at|in|to|cho|vào|ở|für|bei|im|en|por|para|pour|sur|chez|per|da|'
    'voor|bij|op|на|за|в|på|för';

/// Whether the only number in [text] counts things ("2 cartons of milk")
/// instead of saying what they cost.
bool _isCount(String text) {
  if (_moneyMark.hasMatch(text)) return false;
  final numbers = RegExp(r'\d+(?:[.,]\d+)*').allMatches(text).toList();
  if (numbers.length != 1) return false;
  final number = numbers.single;
  final value = int.tryParse(number.group(0)!);
  if (value == null || value > 12) return false;
  final after = text.substring(number.end);
  // Nothing after it, or a word that leads on to what it was for.
  if (!RegExp(r'^\s+[\p{L}]', unicode: true).hasMatch(after)) return false;
  return !RegExp(
    '^\\s+(?:$_forWords)(?![\\p{L}])',
    caseSensitive: false,
    unicode: true,
  ).hasMatch(after);
}

/// An expense out of [text], on the day it names if it names a past one.
/// With [isSpent], when the line is known to be spending, a weekday is the
/// one just past: "thứ 2 đổ xăng 80k".
QuickExpense? _spending(
  String text,
  DateTime now,
  bool isMonthFirst, {
  bool isSpent = false,
}) {
  // A date written out that is behind us: the day it was spent on.
  final when = _When.read(text, now, isMonthFirst: isMonthFirst);
  if (when.passed case final passed? when when.minutes == null) {
    final draft = _expense(when.rest.replaceAll(_edges, ''));
    return draft == null ? null : QuickExpense(draft, day: passed);
  }
  var rest = text;
  DateTime? day;
  for (final (pattern, back) in [
    (_dayBefore, 2),
    (_yesterday, 1),
    (_today, 0),
  ]) {
    final match = pattern.firstMatch(rest);
    if (match == null) continue;
    day ??= DateTime(now.year, now.month, now.day - back);
    rest = '${rest.substring(0, match.start)} ${rest.substring(match.end)}';
  }
  if (isSpent && day == null) {
    for (final (index, pattern) in _weekdays.indexed) {
      final match = pattern.firstMatch(rest);
      if (match == null) continue;
      final back = (now.weekday - 1 - index) % 7;
      day = DateTime(now.year, now.month, now.day - back);
      rest =
          '${rest.substring(0, match.start).replaceFirst(_leadIn, '')} '
          '${rest.substring(match.end)}';
      break;
    }
  }
  final draft = _expense(rest);
  return draft == null ? null : QuickExpense(draft, day: day);
}

const _spendWords = [
  'spend', 'spent', 'paid', 'pay', 'bought', 'buy', 'expense', //
  'chi tiêu', 'chi', 'tiêu', 'mua', 'trả',
  'ausgabe', 'bezahlt', 'gezahlt', 'gekauft',
  'gasto', 'gasté', 'pagué', 'compré',
  'dépense', 'payé', 'acheté',
  '支出', '使った', '買った', '花了', '花', '买了', '买',
  '지출', '썼어', '결제',
  'gastei', 'paguei', 'comprei', 'despesa',
  'spesa', 'speso', 'pagato', 'comprato',
  'uitgave', 'betaald', 'gekocht',
  'потратил', 'потратила', 'купил', 'купила', 'расход',
  'utgift', 'köpte', 'betalade',
  'i spent', 'i paid', 'i bought', 'just spent', 'just paid', 'just bought',
  'mình chi', 'mình tiêu', 'mình mua', 'mình trả', 'em mua', 'tôi mua',
  'vừa mua', 'vừa chi', 'vừa tiêu', 'vừa trả', 'mới mua', 'mới trả', 'đã mua',
  'đã chi', 'đã trả', 'trả tiền', 'đóng tiền', 'tốn', 'mất', 'hết',
  'ausgegeben', 'ich habe', 'kosten',
  'gasté en', 'he gastado', 'he pagado', 'he comprado', 'gastos',
  "j'ai dépensé", "j'ai payé", "j'ai acheté", 'dépensé',
  '払った', '支払った', '支払い', '出費', '花費', '花费', '花掉', '買了', '付了', '支付',
  '消费', '消費', '샀어', '냈어', '썼다', '샀다', '지불',
  'gastei com', 'eu gastei', 'eu paguei', 'eu comprei',
  'ho speso', 'ho pagato', 'ho comprato',
  'uitgegeven', 'ik heb',
  'заплатил', 'заплатила', 'оплатил', 'оплатила', 'я потратил', 'я потратила',
  'я купил', 'я купила', 'траты',
  'jag köpte', 'jag betalade', 'spenderade', 'betalat', 'köpt',
];

/// Money that came in, which looks like spending but is not.
const _incomeWords = [
  'salary', 'income', 'received', 'refund', 'got paid', 'earned', //
  'lương', 'nhận lương', 'nhận', 'được tặng', 'hoàn tiền', 'thu nhập',
  'gehalt', 'erhalten', 'einnahme', 'salario', 'sueldo', 'nómina', 'cobré',
  'ingreso', 'salaire', 'revenu', 'stipendio', 'ricevuto', 'entrata',
  'salário', 'recebi', 'receita', 'salaris', 'ontvangen', 'inkomen',
  'зарплата', 'получил', 'получила', 'доход', 'lön', 'inkomst',
  '給料', '収入', '工资', '工資', '收入', '월급', '수입',
];

/// The ones among [_spendWords] for buying, where a small number may count
/// what was bought: "bought 2 tickets". After "spent" or "paid" a number is
/// always money.
const _buyWords = [
  'bought', 'buy', 'mua', 'gekauft', 'compré', 'acheté', '買った', '买了', '买', //
  'comprei', 'comprato', 'gekocht', 'купил', 'купила', 'köpte',
  'i bought', 'just bought', 'mình mua', 'em mua', 'tôi mua', 'vừa mua',
  'mới mua', 'đã mua', 'he comprado', "j'ai acheté", 'eu comprei',
  'ho comprato', 'я купил', 'я купила', 'jag köpte', 'köpt', '買了', '샀어', '샀다',
  'ich habe', 'ik heb',
];

const _todoWords = [
  'to-do', 'todo', 'to do', 'task', 'remind me to', 'remind me', 'remind', //
  'reminder', "don't forget to", 'remember to', 'need to',
  'nhắc tôi', 'nhắc mình', 'nhắc em', 'nhắc anh', 'nhắc', 'việc cần làm',
  'việc', 'đừng quên', 'cần',
  'nicht vergessen', 'no olvidar', 'ne pas oublier de', "ne pas oublier d'",
  'ne pas oublier', "rappelle-moi d'",
  'não esquecer de', 'não esquecer', 'non dimenticare di', 'non dimenticare',
  'niet vergeten', 'не забыть', 'glöm inte att', 'glöm inte', '忘れずに',
  '别忘了', '記得', '记得', '잊지 말고',
  'aufgabe', 'erinnere mich an', 'erinnere mich', 'erinnerung',
  'tarea', 'recuérdame', 'recordatorio',
  'tâche', 'rappelle-moi de', 'rappelle-moi', 'rappel',
  'タスク', 'やること', 'リマインド',
  '할 일', '할일', '알림',
  '待办', '任务', '提醒我', '提醒',
  'tarefa', 'lembrete', 'lembra-me de', 'lembre-me de',
  'promemoria', 'ricordami di', 'ricordami', 'attività',
  'taak', 'herinner me aan', 'herinnering',
  'задача', 'напомни мне', 'напомни',
  'uppgift', 'påminn mig om', 'påminn mig', 'påminnelse',
  'i need to', 'i have to', 'gotta', 'i gotta', 'add task', 'add todo',
  'add a task', 'add to-do', 'do not forget to', 'dont forget to',
  'nhắc tớ', 'nhắc tui', 'nhắc mik', 'nhớ phải', 'cần phải', 'cần làm',
  'mình cần', 'tôi cần', 'em cần', 'mình phải', 'tôi phải', 'em phải',
  'thêm việc', 'đừng có quên',
  'ich muss noch', 'ich muss', 'muss noch', 'denk an', 'vergiss nicht',
  'tengo que', 'hay que', 'no olvides', 'pendiente', 'acuérdate de',
  'je dois', 'il faut', 'penser à', 'à faire', "n'oublie pas de",
  'tenho que', 'preciso', 'não esqueças de', 'não esqueça de', 'lembrar de',
  'devo', 'da fare', 'bisogna', 'ricordati di', 'non scordare di',
  'ik moet', 'te doen', 'vergeet niet', 'herinner me eraan',
  'нужно', 'надо', 'мне нужно', 'мне надо', 'не забудь', 'напоминание',
  'jag måste', 'kom ihåg att', 'kom ihåg', 'att göra',
  '忘れないで', 'リマインダー', '해야 할 일', '까먹지 말고',
  '待辦', '任務', '別忘了', '要做', '需要',
];

/// Endings that say something has to be done: "牛乳を買わなきゃ".
final _todoTail = RegExp(
  r'(?:なきゃ|なくちゃ|ないと|なければ|해야 ?해|해야 ?돼|해야 ?됨|해야지|해야 ?함)[。.!！]?\s*$',
);

/// Whether [word] is written without spaces between words (Chinese,
/// Japanese, Korean), so nothing marks where it ends.
bool _isUnspaced(String word) => word.codeUnitAt(0) >= 0x2E80;

final _letterOrDigit = RegExp(r'^[\p{L}\d]', unicode: true);

/// What follows the first of [words] that [text] starts with, or null when
/// it starts with none of them.
///
/// A word typed without its accents is the same word: "nhac minh".
String? _stripLead(String text, List<String> words) {
  final lower = text.toLowerCase();
  String? best;
  for (final word in words) {
    final plain = foldAccents(word);
    if (!lower.startsWith(word) &&
        (plain.length < 4 || !lower.startsWith(plain))) {
      continue;
    }
    final rest = lower.substring(word.length);
    if (!_isUnspaced(word) &&
        !word.endsWith("'") &&
        _letterOrDigit.hasMatch(rest)) {
      continue;
    }
    if (best == null || word.length > best.length) best = word;
  }
  if (best == null) return null;
  return text.substring(best.length).replaceFirst(RegExp(r'^[\s:：\-–,]+'), '');
}

const _cjk = r'\u3040-\u30ff\u3400-\u9fff\uac00-\ud7af';

const _currencySigns = r'€$£¥₩฿₽₫';

/// A currency written out after the amount.
const _currencyWords =
    r'(?:円|元|块|塊|圓|圆|원|ドル|ユーロ|달러|유로|美元|欧元|歐元|港币|港幣|'
    r'(?:руб\.?|рубл(?:ей|я|ь)|р\.?|доллар(?:ов|а)?|евро|kr|zł|'
    r'đồng|dong|đ|vnđ|vnd|usd|eur|gbp|jpy|krw|cny|rmb|hkd|aud|cad|thb|sgd|'
    r'brl|rub|sek|chf|dollars?|bucks?|euros?|reais|pesos?|pounds?|quid|yen|'
    r'yuan|won|baht|dólares?|dolares|francs?|kronor|kronen|franken)'
    r'(?![\p{L}]))';

/// Currency codes that may stand before the amount: "USD 5", "CHF 12".
const _currencyCodes =
    r'usd|eur|gbp|chf|sek|brl|rub|cny|jpy|krw|vnd|aud|cad|hkd|thb|sgd';

/// What the words for thousands and millions are worth.
final _unitWords = <(String, double)>[
  (
    r'k|nghìn|nghin|ngàn|ngan|thousand|grand|tausend|tsd|mille|mila|mil|'
        r'duizend|tusen|тысяч[аиу]?|тыс',
    1e3,
  ),
  (
    r'triệu|trieu|tr|millionen|millions?|millones|millón|millon|milhões|'
        r'milhão|milioni|milione|miljoenen|miljoen|miljoner|miljon|mio|'
        r'миллион(?:ов|а)?|млн',
    1e6,
  ),
  (r'tỷ|tỉ|ty', 1e9),
];

const _cjkUnits = {
  '億': 1e8, '亿': 1e8, '억': 1e8, '千万': 1e7, '천만': 1e7, '百万': 1e6, //
  '백만': 1e6, '십만': 1e5, '万': 1e4, '萬': 1e4, '만': 1e4, '千': 1e3, '천': 1e3,
  '百': 1e2, '백': 1e2,
};

final _moneyMark = _pattern(
  '\\d\\s?(?:${[for (final (words, _) in _unitWords) words].join('|')})(?![\\p{L}])'
  '|\\d\\s?$_currencyWords'
  // "5 củ" is slang for five million; "5 củ hành" are onions.
  r'|\d\s?củ(?![\p{L}]|\s+[\p{L}])'
  '|\\d\\s?(?:${_alternatives(_cjkUnits.keys)})(?![年月日天回人個个])'
  '|[$_currencySigns]\\s?\\d|\\d\\s?[$_currencySigns]'
  '|(?<![\\p{L}])(?:$_currencyCodes)\\s?\\d',
);

/// Where a number may begin: not inside a word or another number, though
/// Chinese and Japanese put no space before it.
const _apart = r'(?<![\d.,])(?<![\p{Script=Latin}\p{Script=Cyrillic}])';

const _number = r'\d+(?:[.,]\d+)*';

/// "1 200 €" and "1'200 CHF": thousands set apart by a space or a stroke.
final _spacedThousands = _pattern(
  "(?<![\\d.,])\\d{1,3}(?:[ \\u00a0\\u202f'’]\\d{3})+"
  '(?=(?:[.,]\\d{1,2})?\\s?(?:[$_currencySigns]|$_currencyWords))',
);

/// "45k", "1tr2", "1tr200k", "1 triệu 200", "2 triệu rưỡi".
final _unitAmount = _pattern(
  '$_apart($_number)\\s?'
  '(?:${[for (final (words, _) in _unitWords) '($words)'].join('|')}'
  r'|(củ)(?![\p{L}]|\s+[\p{L}]))\.?'
  r'(?:(\d{1,3})(?:\s?(k|nghìn|nghin|ngàn|ngan))?(?![\p{L}\d])'
  r'|\s(\d{3})(?![\p{L}\d.,])'
  r'|\s(\d{1,3})\s?(?:k|nghìn|nghin|ngàn|ngan)(?![\p{L}\d])'
  r'|\s?(rưỡi|ruoi)(?![\p{L}])'
  r'|(?![\p{L}\d]))',
);

/// "3万", "1万5千", "2.5만", "3万5".
final _cjkAmount = _pattern(
  '(?<![\\d.,])(?:\\d+(?:[.,]\\d+)?\\s?(?:${_alternatives(_cjkUnits.keys)})'
  '(?:\\s(?=\\d+\\s?(?:${_alternatives(_cjkUnits.keys)})))?)+'
  '(?:(\\d{1,4})(?=\\s|\$|[$_currencySigns]|$_currencyWords))?',
);

final _cjkPart = _pattern(
  '(\\d+(?:[.,]\\d+)?)\\s?(${_alternatives(_cjkUnits.keys)})',
);

/// An amount next to its currency: "$5", "5 euros", "3€50", "USD 12".
/// "R$ 8" and "US$5": the letters belong to the sign.
final _signedAmount = _pattern(
  '(?:(?<![\\p{L}])(?:R|US|A|C|S|HK|NZ|NT)?[$_currencySigns]'
  '|(?<![\\p{L}])(?:$_currencyCodes))\\s?($_number)(?![\\p{L}\\d])'
  '|$_apart($_number)\\s?[€£](\\d{2})(?!\\d)'
  '|$_apart($_number)\\s?'
  '(?:[$_currencySigns]|$_currencyWords)',
);

/// What an amount looks like once it is known to be money: see [_marked].
final _markedSum = RegExp(r'\d+\.\d{6}k(?:\s*\+\s*\d+\.\d{6}k)+');

/// [value] written so that [ExpenseDraft.parse] takes it for the money,
/// whatever other numbers are in the line.
String _marked(double value) => ' ${(value / 1000).toStringAsFixed(6)}k ';

ExpenseDraft? _expense(String text) {
  final plain = text
      .replaceAllMapped(
        _spacedThousands,
        (match) => match.group(0)!.replaceAll(RegExp(r'\D'), ''),
      )
      .replaceAllMapped(_cjkAmount, (match) {
        var value = 0.0;
        var unit = 1.0;
        for (final part in _cjkPart.allMatches(match.group(0)!)) {
          unit = _cjkUnits[part.group(2)]!;
          value += ExpenseDraft.number(part.group(1)!) * unit;
        }
        // "3万5" is 35 thousand, "3万5000" says it in full.
        if (match.group(1) case final tail?) {
          value += int.parse(tail) * (tail.length == 1 ? unit / 10 : 1);
        }
        return _marked(value);
      })
      .replaceAllMapped(_unitAmount, (match) {
        final index = [
          for (var group = 2; group <= 5; group++)
            if (match.group(group) != null) group,
        ].single;
        final unit = index == 5 ? 1e6 : _unitWords[index - 2].$2;
        var value = ExpenseDraft.number(match.group(1)!) * unit;
        if (match.group(6) case final tail?) {
          // "1tr2" is 1.2 million, "1tr200k" says it in full.
          value += match.group(7) != null
              ? int.parse(tail) * 1e3
              : double.parse('0.$tail') * unit;
        }
        if (match.group(8) ?? match.group(9) case final thousands?
            when unit > 1e3) {
          value += int.parse(thousands) * 1e3;
        }
        if (match.group(10) != null) value += unit / 2;
        return _marked(value);
      })
      .replaceAllMapped(
        _signedAmount,
        (match) => _marked(
          match.group(3) != null
              ? double.parse(
                  '${ExpenseDraft.number(match.group(2)!).round()}'
                  '.${match.group(3)}',
                )
              : ExpenseDraft.number(match.group(1) ?? match.group(4)!),
        ),
      )
      // "45k + 20k" is one sum.
      .replaceAllMapped(
        _markedSum,
        (match) => _marked(
          [
            for (final part in match.group(0)!.split('+'))
              double.parse(part.trim().replaceFirst('k', '')) * 1000,
          ].reduce((a, b) => a + b),
        ),
      )
      // What is left of currencies says nothing the amount does not.
      .replaceAll(RegExp('[$_currencySigns]'), ' ')
      .replaceAll(_pattern('(?<=\\dk )\\s?$_currencyWords'), ' ')
      // "コーヒー500" has no space for the amount to stand apart.
      .replaceAll(RegExp('(?<=\\d)(?=[$_cjk])|(?<=[$_cjk])(?=\\d)'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  final draft = ExpenseDraft.parse(plain);
  if (draft == null) return null;
  final note = draft.note
      .replaceAll(_edges, '')
      .replaceFirst(_priceWords, '')
      .replaceAll(_edges, '');
  return ExpenseDraft(
    amount: draft.amount,
    note: note,
    category: ExpenseDraft.guessCategory(note),
  );
}

/// Words that led up to the amount and hang at the end without it:
/// "cà phê hết 45k", "lunch cost $12".
final _priceWords = _pattern(
  r'\s+(?:hết|tốn|mất|giá|là|cost|costs|was|for|kostet|kostete|costó|cuesta|'
  r'coûte|a coûté|custou|custa|costa|è costato|kostte|kost|стоит|стоил|'
  r'kostade|kostar)$',
);

/// The letters of the Latin alphabet without what is put on and under
/// them, one for one: "nhắc mình" is "nhac minh".
String foldAccents(String text) {
  if (!_accented.hasMatch(text)) return text;
  return String.fromCharCodes([
    for (final unit in text.codeUnits) _folded[unit] ?? unit,
  ]);
}

final _accented = RegExp('[\u00c0-\u024f\u1e00-\u1eff]');

final _folded = {
  for (final MapEntry(key: plain, value: letters) in const {
    'a': 'àáảãạăằắẳẵặâầấẩẫậäå',
    'e': 'èéẻẽẹêềếểễệë',
    'i': 'ìíỉĩịîï',
    'o': 'òóỏõọôồốổỗộơờớởỡợö',
    'u': 'ùúủũụưừứửữựüû',
    'y': 'ỳýỷỹỵ',
    'd': 'đ',
    'n': 'ñ',
    'c': 'ç',
  }.entries)
    for (final unit in letters.codeUnits) unit: plain.codeUnitAt(0),
};

/// [words], and those of them that are still clear without their accents
/// as people type them in a hurry: "ngay mai", "manana".
Iterable<String> _withPlain(Iterable<String> words) => {
  for (final word in words) ...[
    word,
    if (foldAccents(word) case final plain when plain.length >= 5) plain,
  ],
};

/// A word list as one pattern. Words written with spaces must stand alone;
/// the others match anywhere.
RegExp _words(Iterable<String> words) {
  final sorted = _withPlain(words).toList()
    ..sort((a, b) => b.length.compareTo(a.length));
  final spaced = sorted.where((word) => !_isUnspaced(word)).map(RegExp.escape);
  final unspaced = sorted.where(_isUnspaced).map(RegExp.escape);
  return RegExp(
    [
      if (spaced.isNotEmpty)
        '(?<![\\p{L}\\d])(?:${spaced.join('|')})(?![\\p{L}])',
      if (unspaced.isNotEmpty) '(?:${unspaced.join('|')})',
    ].join('|'),
    caseSensitive: false,
    unicode: true,
  );
}

final _dayAfter = _words([
  'day after tomorrow', 'ngày kia', 'ngày mốt', 'übermorgen', //
  'pasado mañana', 'après-demain', '明後日', 'あさって', '모레', '后天', '後天',
  'depois de amanhã', 'dopodomani', 'overmorgen', 'послезавтра',
  'i övermorgon',
]);

final _tomorrow = _words([
  'tomorrow', 'tmr', 'tmrw', 'ngày mai', 'sáng mai', 'trưa mai', 'chiều mai', //
  'tối mai', 'đêm mai', 'morgen früh', 'morgen abend', 'morgen', 'mañana',
  'demain', '明日', 'あした', '明朝', '내일', '明天', '明早', '明晚', 'amanhã',
  'domani', 'завтра', 'imorgon', 'i morgon', 'tmw', '2moro', 'mai này',
  'sớm mai', 'rạng sáng mai', '明天早上', '明天晚上', 'demain soir',
  'demain matin', 'domani sera', 'domattina', 'morgenavond', 'morgenochtend',
]);

final _today = _words([
  'today', 'tonight', 'this evening', 'this afternoon', 'this morning', //
  'hôm nay', 'tối nay', 'chiều nay', 'sáng nay', 'trưa nay', 'đêm nay',
  'heute morgen', 'heute früh', 'heute abend', 'heute nacht', 'heute',
  'hoy', 'esta noche', 'esta tarde', "aujourd'hui", 'ce soir', '今日', '今朝',
  '今夜', '今晩', '오늘', '今天', '今晚', '今早', 'hoje', 'oggi', 'stasera',
  'stamattina', 'vandaag', 'vanavond', 'сегодня', 'idag', 'i dag', 'ikväll',
  'i kväll', 'hnay', 'bữa nay', 'lát nữa', 'tonite', 'esta mañana', 'ce matin',
  'cet après-midi', 'esta manhã', 'hoje à noite', 'vanmiddag', 'vanochtend',
  'сегодня вечером', 'сегодня утром', 'i eftermiddag', 'i morse',
]);

/// "de la mañana" and "am Morgen" are a part of the day, though "mañana"
/// and "morgen" alone are tomorrow: these are taken out first.
final _morningPhrase = _words([
  'de la mañana', 'por la mañana', 'am morgen', 'am vormittag', //
]);

final _weekend = _words([
  'this weekend', 'weekend', 'cuối tuần', 'wochenende', 'fin de semana', //
  'week-end', '週末', '주말', '周末', '週末', 'fim de semana', 'fine settimana',
  'выходные', 'выходных', 'helgen',
]);

final _nextMonth = _words([
  'next month', 'tháng sau', 'tháng tới', 'nächsten monat', //
  'el mes que viene', 'el próximo mes', 'le mois prochain', '来月', '다음 달',
  '다음달', '下个月', '下個月', 'mês que vem', 'próximo mês', 'il mese prossimo',
  'il prossimo mese', 'volgende maand', 'в следующем месяце', 'nästa månad',
]);

final _monthEnd = _words([
  'at the end of the month',
  'end of the month',
  'end of month',
  'cuối tháng', //
  'ende des monats', 'monatsende', 'a fin de mes', 'fin de mes',
  'fin du mois', '月末', '월말', '月底', 'no fim do mês', 'fim do mês',
  'a fine mese', 'fine mese', 'eind van de maand', 'einde van de maand',
  'в конце месяца', 'i slutet av månaden', 'slutet av månaden',
]);

final _noonExact = _words([
  'at noon', 'noon', 'midday', 'al mediodía', 'mediodía', 'à midi', '正午', //
  '정오', 'ao meio-dia', 'meio-dia', 'a mezzogiorno', 'mezzogiorno',
  'в полдень', 'полдень',
]);

final _midnight = _words([
  'at midnight', 'midnight', 'nửa đêm', 'mitternacht', 'medianoche', //
  'minuit', '真夜中', '자정', '午夜', 'meia-noite', 'mezzanotte', 'middernacht',
  'полночь', 'midnatt',
]);

final _halfHourAhead = _words([
  'in half an hour', 'nửa tiếng nữa', 'nửa giờ nữa', //
  'in einer halben stunde', 'en media hora', 'dans une demi-heure', '半時間後',
  '半小时后', '半小時後', 'em meia hora', "tra mezz'ora", 'over een half uur',
  'через полчаса', 'om en halvtimme', '30분 후',
]);

/// The names of the months, January first, in every language that writes
/// them as words. English ones may stand before the day ("May 3").
const _monthNames = [
  [
    'january', 'jan', 'januar', 'enero', 'janvier', 'janeiro', 'gennaio', //
    'januari', 'января', 'январь', 'tháng giêng',
  ],
  [
    'february', 'feb', 'februar', 'febrero', 'février', 'fevereiro', //
    'febbraio', 'februari', 'февраля', 'февраль',
  ],
  ['march', 'mar', 'märz', 'marzo', 'mars', 'março', 'maart', 'марта', 'март'],
  ['april', 'apr', 'abril', 'avril', 'aprile', 'апреля', 'апрель'],
  ['may', 'mai', 'mayo', 'maio', 'maggio', 'mei', 'maj', 'мая', 'май'],
  ['june', 'jun', 'juni', 'junio', 'juin', 'junho', 'giugno', 'июня', 'июнь'],
  [
    'july', 'jul', 'juli', 'julio', 'juillet', 'julho', 'luglio', 'июля', //
    'июль',
  ],
  [
    'august', 'aug', 'agosto', 'août', 'augustus', 'augusti', 'августа', //
    'август',
  ],
  [
    'september', 'sept', 'sep', 'septiembre', 'setiembre', 'septembre', //
    'setembro', 'settembre', 'сентября', 'сентябрь',
  ],
  [
    'october', 'oct', 'oktober', 'octubre', 'octobre', 'outubro', 'ottobre', //
    'октября', 'октябрь',
  ],
  [
    'november', 'nov', 'noviembre', 'novembre', 'novembro', 'ноября', //
    'ноябрь',
  ],
  [
    'december', 'dec', 'dezember', 'diciembre', 'décembre', 'dezembro', //
    'dicembre', 'декабря', 'декабрь',
  ],
];

final _monthByName = {
  for (final (index, names) in _monthNames.indexed)
    for (final name in _withPlain(names)) name: index + 1,
};

// "3 May", "3rd of May 2027", "3. Mai", "3 de mayo", "3 мая".
final _dayMonthName = _pattern(
  r'(?<![\d.,/:])(\d{1,2})(?:st|nd|rd|th|\.|º|er|-го)?\s+(?:of\s+|de\s+)?'
  '(${_alternatives(_monthByName.keys)})'
  r"(?![\p{L}])(?:\s+(?:de\s+)?(\d{4}))?",
);

// "May 3", "May 3rd, 2027".
final _monthNameDay = _pattern(
  '(?<![\\p{L}])(${_alternatives([for (final names in _monthNames) ...names.take(names.length > 1 && names[1].length <= 4 ? 2 : 1)])})'
  r'\.?\s+(\d{1,2})(?:st|nd|rd|th)?(?![\d:.]|\s?(?:am|pm|h)(?![\p{L}]))'
  r'(?:,?\s+(\d{4}))?(?![\p{L}])',
);

// "3 tháng 5", "ngày 3 tháng 5 năm 2027".
final _dayMonthVi = _pattern(
  r'(?:(?<![\p{L}])(?:ngày|ngay|mùng|mung|mồng|mong)\s+)?(?<![\d.,/:])(\d{1,2})\s+(?:tháng|thang)\s+(\d{1,2})'
  r'(?:\s+(?:năm|nam)\s+(\d{4}))?(?!\d)',
);

// "2027-01-03".
final _isoDate = _pattern(r'(?<![\d\-])(\d{4})-(\d{1,2})-(\d{1,2})(?![\d\-])');

/// Words that put an hour in the second half of the day.
const _afternoonWords = [
  'på eftermiddagen', 'por la tarde', 'por la noche', 'this evening',
  'this afternoon', 'esta noche', 'esta tarde', 'ce soir', 'heute abend',
  'morgen abend', '今夜', '今晩', '今晚', '明晚', 'stasera', 'vanavond',
  'ikväll', 'i kväll', 'à noite', 'à tarde', 'de noche', 'de tarde',
  'pm', 'p.m.', 'tonight', 'chiều', 'tối', 'đêm', 'chiều mai', 'tối mai', //
  'tối nay', 'chiều nay', 'in the afternoon', 'in the evening', 'at night',
  '午後', '夜', '下午', '晚上', '오후', '저녁', '밤', 'de la tarde',
  'de la noche', "de l'après-midi", 'du soir', 'abends', 'nachmittags',
  'di sera', 'del pomeriggio', 'da tarde', 'da noite', "'s avonds",
  "'s middags", 'вечера', 'вечером', 'дня', 'eftermiddag', 'på kvällen',
  'kväll',
];

const _morningWords = [
  'de manhã', "'s morgens", 'por la mañana', 'am morgen', 'am vormittag',
  'this morning', 'heute morgen', 'heute früh', 'morgen früh', '今朝', '明朝',
  '今早', '明早', 'stamattina',
  'am', 'a.m.', 'sáng', 'in the morning', '午前', '朝', '上午', '早上', '오전', //
  '아침', 'de la mañana', 'du matin', 'morgens', 'vormittags', 'di mattina',
  'da manhã', "'s ochtends", 'утра', 'утром', 'på morgonen',
];

/// Words for the middle of the day: "1h trưa" is one in the afternoon.
const _noonWords = [
  'trưa', 'buổi trưa', 'noon', 'mittags', '中午', '昼', '점심', //
  'mediodía', 'midi',
];

/// "am" and "pm" say the half of the day only right after an hour. On
/// their own they are words: "I am", "am Freitag", "pm me".
const _meridiems = {'am', 'a.m.', 'pm', 'p.m.'};

final _afternoon = _words(
  _afternoonWords.where((word) => !_meridiems.contains(word)),
);
final _morning = _words(
  _morningWords.where((word) => !_meridiems.contains(word)),
);
final _amAfterHour = _pattern(
  r'\d\s?(?:am|a\.m\.|(?:h|gio)\s?\d{0,2}\s?sang)(?![\p{L}])',
);
final _pmAfterHour = _pattern(
  r'\d\s?(?:pm|p\.m\.|(?:h|gio)\s?\d{0,2}\s?(?:chieu|toi(?=\s*$|\s+(?:nay|mai))))(?![\p{L}])',
);
final _noon = _words(_noonWords);

/// A part of the day right after where a time stood ("9h sáng"), or, in
/// the languages that write it first, right before ("午後3時").
final _dayPartAfter = RegExp(
  '^\\s*(?:${_alternatives([..._afternoonWords, ..._morningWords, ..._noonWords].where((word) => !_isUnspaced(word)))}|sang|trua|chieu|toi(?=\\s*\$|\\s+(?:nay|mai)))(?![\\p{L}])',
  caseSensitive: false,
  unicode: true,
);

final _dayPartBefore = RegExp(
  '(?:${_alternatives([..._afternoonWords, ..._morningWords, ..._noonWords].where(_isUnspaced))})\\s*\$',
  unicode: true,
);

String _alternatives(Iterable<String> words) =>
    (words.toList()..sort((a, b) => b.length.compareTo(a.length)))
        .map(RegExp.escape)
        .join('|');

/// "mai" and "mốt" on their own are tomorrow and the day after, but "Mai"
/// is also a name: they count only at either end of the line or next to
/// a time.
RegExp _bare(String word) => RegExp(
  '^\\s*$word(?![\\p{L}\\d])'
  '|(?<!(?:với|cùng|cho|gọi|chị|anh|em|cô|bé|bạn|bà|dì)\\s)(?<![\\p{L}\\d])$word\\s*\$'
  '|(?<![\\p{L}\\d])$word(?=\\s+(?:(?:lúc|luc)\\s+)?\\d)'
  '|(?<=\\d\\s?(?:h|giờ|gio)\\s?\\d{0,2}\\s+(?:(?:sáng|trưa|chiều|tối|sang|trua|chieu)\\s+)?)$word(?![\\p{L}\\d])',
  caseSensitive: false,
  unicode: true,
);

final _bareTomorrow = _bare('mai');
final _bareDayAfter = _bare('mốt');

final _nextWeek = _words([
  'next week',
  'tuần sau',
  'tuần tới',
  'nächste woche',
  'la semana que viene', //
  'la próxima semana', 'la semaine prochaine', '来週の', '来週', '다음 주', '다음주',
  '下周', '下星期', 'semana que vem', 'próxima semana',
  'la prossima settimana', 'settimana prossima', 'volgende week',
  'на следующей неделе', 'nästa vecka',
]);

/// The names of the days of the week, Monday first, in every language.
const _weekdayNames = [
  [
    'monday', 'thứ hai', 'thứ 2', 'montag', 'lunes', 'lundi', '月曜日', '月曜', //
    '월요일', '周一', '星期一', '礼拜一', 'segunda-feira', 'segunda', 'lunedì',
    'maandag', 'понедельник', 'måndag',
  ],
  [
    'tuesday', 'thứ ba', 'thứ 3', 'dienstag', 'martes', 'mardi', '火曜日', //
    '火曜', '화요일', '周二', '星期二', '礼拜二', 'terça-feira', 'terça', 'martedì',
    'dinsdag', 'вторник', 'tisdag',
  ],
  [
    'wednesday', 'thứ tư', 'thứ 4', 'mittwoch', 'miércoles', 'mercredi', //
    '水曜日', '水曜', '수요일', '周三', '星期三', '礼拜三', 'quarta-feira', 'quarta',
    'mercoledì', 'woensdag', 'среду', 'среда', 'onsdag',
  ],
  [
    'thursday', 'thứ năm', 'thứ 5', 'donnerstag', 'jueves', 'jeudi', '木曜日', //
    '木曜', '목요일', '周四', '星期四', '礼拜四', 'quinta-feira', 'quinta', 'giovedì',
    'donderdag', 'четверг', 'torsdag',
  ],
  [
    'friday', 'thứ sáu', 'thứ 6', 'freitag', 'viernes', 'vendredi', '金曜日', //
    '金曜', '금요일', '周五', '星期五', '礼拜五', 'sexta-feira', 'sexta', 'venerdì',
    'vrijdag', 'пятницу', 'пятница', 'fredag',
  ],
  [
    'saturday', 'thứ bảy', 'thứ 7', 'samstag', 'sábado', 'samedi', '土曜日', //
    '土曜', '토요일', '周六', '星期六', '礼拜六', 'sabato', 'zaterdag', 'субботу',
    'суббота', 'lördag',
  ],
  [
    'sunday', 'chủ nhật', 'sonntag', 'domingo', 'dimanche', '日曜日', '日曜', //
    '일요일', '周日', '星期日', '星期天', '礼拜天', 'domenica', 'zondag',
    'воскресенье', 'söndag',
  ],
];

/// The short names that are clear on their own, and the ones that are also
/// words ("mon", "sat") and so need something before them.
const _weekdayShort = [
  ('t2', 'mon'), ('t3|tue|tues', ''), ('t4|wed', ''), ('t5|thurs', 'thu'), //
  ('t6|fri', ''), ('t7', 'sat'), ('cn', 'sun'),
];

final _weekdays = [
  for (final (index, names) in _weekdayNames.indexed)
    _pattern(
      [
        _words(names).pattern,
        '(?<![\\p{L}\\d])(?:${_weekdayShort[index].$1})(?![\\p{L}\\d])',
        if (_weekdayShort[index].$2 case final word when word.isNotEmpty)
          '(?<=(?<![\\p{L}])(?:on|next|this|every)\\s)$word(?![\\p{L}\\d])',
      ].join('|'),
    ),
];

// "下周一", "这周五", "下星期三": the week is said together with the day.
final _weekdayZh = _pattern(r'(下|这|這|本)?(?:周|週|星期|礼拜|禮拜)([一二三四五六日天])');

/// A word that leads into a day and means nothing without it: "on Friday",
/// "am 3. Mai", "в пятницу".
final _leadIn = _pattern(
  r'(?<![\p{L}])(?:on|this coming|this|next|coming|am|el|le|il|op|på|в|во|vào|hôm|na|no|em|'
  r'den|nächsten|kommenden|este|ce|questo|komende|deze)\s*$',
);

/// The same after the day: "thứ 7 này", "vendredi prochain".
final _leadOut = _pattern(
  r'^\s+(?:này|tới|prochain|próximo|que viene|que vem)(?![\p{L}])',
);

final _next = _pattern(r'(?<![\p{L}])next\s*$');

/// The particle that ties a day to the rest: "金曜日に", "明日の", "금요일에".
final _particle = _pattern(r'^ (?:までに|まで|には|に|の|は|에는|에|까지)');

RegExp _pattern(String source) =>
    RegExp(source, caseSensitive: false, unicode: true);

// "5月3日", "5월 3일".
final _monthDayCjk = _pattern(
  r'(?:(\d{4})\s?[年년]\s?)?(\d{1,2})\s?[月월]\s?(\d{1,2})\s?[日号號일]?',
);

// "3/5", "3-5-2027", and the dotted "3.5." or "3.5.2027".
final _dayMonth = _pattern(
  r'(?<![\d.,/\-])(\d{1,2})[/\-](\d{1,2})(?:[/\-](\d{2,4}))?(?![\d/\-])'
  r'|(?<![\d.,])(\d{1,2})\.(\d{1,2})\.(\d{2,4})?(?!\d)',
);

/// The word that may stand before a time: "at 9:30", "lúc 12h", "um 15 Uhr".
const _at =
    r'(?:(?<![\p{L}])(?:at|lúc|luc|um|a las|a la|à|às|alle|om|kl\.?|klockan|в)\s+|(?<!\S)@\s?)?';

// "12:30", "12h30", "7 giờ 30", "12時30分", with "pm" if it follows.
final _clock = _pattern(
  '$_at'
  r'(?<!\d)(\d{1,2})\s?(?::|h|g|giờ|gio|時|时|시|点|點)\s?(\d{2})(?!\d)\s?(?:分|분)?'
  r'(?:\s?(am|pm|a\.m\.|p\.m\.)(?![\p{L}]))?',
);

// "9am", "9 p.m.".
final _hourMeridiem = _pattern(
  '$_at'
  r'(?<![\d.,])(\d{1,2})\s?(am|pm|a\.m\.|p\.m\.)(?![\p{L}])',
);

// "12h", "9 giờ", "15 Uhr", "9時", "9시", "9点".
final _hourUnit = _pattern(
  '$_at'
  r'(?<![\d.,])(\d{1,2})\s?'
  r'(?:(?:h|giờ|gio|uhr|heures?|horas?|uur|часов|часа|час)(?![\p{L}\d])'
  // "3時に会議" runs on without a space; "3時間" is a length of time.
  r'|(?:時|时|시|点|點)(?![間间간\d])(?:钟|鐘)?)',
);

// "7h rưỡi", "7 rưỡi", "half past 7", "7時半", "7点半", "7시 반".
final _hourHalf = _pattern(
  '$_at'
  r'(?:(?<![\d.,])(\d{1,2})\s?(?:h|giờ|gio)?\s?(?:rưỡi|ruoi)(?![\p{L}])'
  r'|half past (\d{1,2})(?!\d)'
  r'|(?<!\d)(\d{1,2})\s?(?:時|时|点|點|시)\s?(?:半|반)'
  // German, Dutch and Swedish count the half towards the next hour.
  r'|(?<![\p{L}])(?:halb|half|halv)\s+(\d{1,2})(?!\d))',
);

/// "in" in every language, then a count: digits, or a word for one.
const _in =
    r'(?<![\p{L}])(?:in|dans|en|em|daqui a|tra|fra|over|через|om)\s+'
    r'(\d{1,3}|an?|one|ein(?:e[mnr]?)?|une?|un[ao]?|uma?|een|ett|en|одну|один)\s+';

/// A count written after the thing counted: "2 ngày nữa", "3日後".
const _count = r'(?<![\d.,])(\d{1,3}|một)\s?';

// "in 2 days", "2 ngày nữa", "3日後".
final _inDays = _pattern(
  '$_in'
  r'(?:days?|tag(?:en?)?|jours?|días?|dias?|giorn[oi]|dag(?:en)?|дн(?:я|ей)|день|dagar)(?![\p{L}])'
  '|$_count'
  r'(?:ngày nữa|ngay nua|hôm nữa|bữa nữa|日後|天后|天後|일 후|일 뒤)',
);

// "in 2 weeks", "2 tuần nữa", "2週間後".
final _inWeeks = _pattern(
  '$_in'
  r'(?:weeks?|wochen?|semaines?|semanas?|settiman[ae]|weken|недел[юиь]|veckor|vecka)(?![\p{L}])'
  '|$_count'
  r'(?:tuần nữa|tuan nua|週間後|周后|週後|星期后|주 후|주 뒤)',
);

// "in 2 months", "2 tháng nữa", "2か月後".
final _inMonths = _pattern(
  '$_in'
  r'(?:months?|monat(?:en?)?|mois|mes(?:es)?|mês|mes[ei]|maand(?:en)?|месяц(?:а|ев)?|månad(?:er)?)(?![\p{L}])'
  '|$_count'
  r'(?:tháng nữa|thang nua|か月後|ヶ月後|个月后|個月後|개월 후|달 뒤)',
);

// "in 2 hours", "2 tiếng nữa", "2時間後".
final _inHours = _pattern(
  // Dutch "om 9 uur" is nine o'clock, not nine hours from now.
  r'(?!om\s+\d{1,3}\s+uur)'
  '$_in'
  r'(?:hours?|hrs?|stunden?|heures?|horas?|or[ae]|uur|час(?:а|ов)?|timmar|timme)(?![\p{L}])'
  '|$_count'
  r'(?:tiếng nữa|tieng nua|giờ nữa|gio nua|tiếng sau|時間後|小时后|小時後|시간 후|시간 뒤)',
);

// "in 30 minutes", "30 phút nữa", "30分後".
final _inMinutes = _pattern(
  '$_in'
  r'(?:minutes?|mins?|minuten?|minutos?|minut[oi]|минут[уы]?|minuter)(?![\p{L}])'
  '|$_count'
  r'(?:phút nữa|phut nua|phút sau|p nữa|分後|分钟后|分鐘後|분 후|분 뒤)',
);

// "8h kém 15": a quarter to eight.
final _hourLess = _pattern(
  '$_at'
  r'(?<![\d.,])(\d{1,2})\s?(?:h|giờ|gio)\s?(?:kém|kem)\s?(\d{1,2})(?!\d)',
);

/// The quarters and halves people say: "quarter past 3", "3h et demie",
/// "las 3 y media".
final _hourPart = _pattern(
  r'(?<![\p{L}])(?:(quarter past|viertel nach|kwart over|kvart över)'
  r'|(quarter to|viertel vor|kwart voor|kvart i))\s+(\d{1,2})(?![\d:.])(?:\s?(?:uhr|uur))?'
  '|$_at'
  r'(?<![\d.,:])(\d{1,2})\s?(?:h|heures?|horas?)?\s'
  r'(?:(et demie|y media|e mezza|e mezzo|e meia)'
  r'|(et quart|y cuarto|e un quarto|e quarto)'
  r'|(moins le quart|moins quart|menos cuarto|meno un quarto))(?![\p{L}])',
);

/// "9h-10h", "9:00 - 10:30", "9-11am": only the beginning is kept.
final _timeRange = _pattern(
  r'(?<![\d.,/\-:])(\d{1,2})((?::|h)\d{2})?\s?(am|pm|h|giờ)?'
  r'\s?(?:-|–|~|〜|đến|tới|den|to|until|till|bis|hasta|à|tot|до|till)\s?'
  r'(\d{1,2})(?:(?::|h)\d{2}(?:\s?(am|pm))?|\s?(am|pm|h|giờ|uhr|uur|時|时|点|點|시)(?![\p{L}]))(?!\d)',
);

// "um 15.30", "alle 15.30", "kl. 15.30", "15.30 Uhr".
final _clockDot = _pattern(
  r'(?<![\p{L}])(?:at|um|alle|om|kl\.?|klockan|às|a las|à|в)\s+(\d{1,2})\.(\d{2})(?![\d.])'
  r'|(?<![\d.,])(\d{1,2})\.(\d{2})\s?(?:uhr|uur)(?![\p{L}])',
);

// "at 9", "lúc 9", "um 9", "a las 9", "à 9", "às 9", "alle 9", "om 9".
final _hourAfterWord = _pattern(
  r'(?<![\p{L}])(?:at|lúc|luc|um|a las|a la|à|às|alle|om|kl\.?|klockan|в)\s+'
  r'(\d{1,2})(?![\d/.\-:])(?![\p{L}])',
);

// "3日", "3号", "3일", but not "3日曜".
final _dayCjk = _pattern(r'(?<!\d)(\d{1,2})\s?[日号號일](?!曜)');

// "ngày 3", "on the 3rd", "am 3.", "el 3", "le 3", "dia 3", "il 3".
final _dayAfterWord = _pattern(
  r'(?<![\p{L}])(?:ngày|mùng|mồng|on the|am|el día|el|le|dia|il|op|den)\s+'
  r'(\d{1,2})(?:st|nd|rd|th|\.|º|er)?(?![\d:])(?![\p{L}])',
);

// "3rd", "21st", "3 числа".
final _dayOrdinal = _pattern(
  r'(?<![\d.,])(\d{1,2})(?:st|nd|rd|th|\s?числа|-го)(?![\p{L}])',
);

/// The day and the time found in a line, and the line without them.
class _When {
  _When(this.rest);

  String rest;
  DateTime? day;
  int? minutes;

  /// The day a date without a year fell on this year, when that is behind
  /// us and nearer than its next time: for spending, the day it was.
  DateTime? passed;

  /// [dayPartIn] is the text to look in for the part of the day, when that
  /// is more than [text].
  static _When read(
    String text,
    DateTime now, {
    bool isMonthFirst = false,
    String? dayPartIn,
  }) {
    final found = _When(text.replaceAllMapped(_timeRange, _startOfRange));
    text = dayPartIn ?? text;
    final today = DateTime(now.year, now.month, now.day);
    final isAfternoon =
        _afternoon.hasMatch(text) || _pmAfterHour.hasMatch(text);
    final isMorning =
        !isAfternoon &&
        (_morning.hasMatch(text) || _amAfterHour.hasMatch(text));
    final isNoon = !isAfternoon && !isMorning && _noon.hasMatch(text);

    DateTime? date(int day, int month, [int? year]) {
      if (month > 12 && day <= 12) (day, month) = (month, day);
      if (month < 1 || month > 12 || day < 1) return null;
      var result = DateTime(year ?? today.year, month, day);
      if (result.month != month) return null;
      // A day already behind us means the next one.
      if (year == null && result.isBefore(today)) {
        final next = DateTime(today.year + 1, month, day);
        if (today.difference(result) < next.difference(today)) {
          found.passed = result;
        }
        result = next;
      }
      return result;
    }

    DateTime? dayOfMonth(int day) {
      if (day < 1 || day > 31) return null;
      for (var ahead = 0; ahead < 3; ahead++) {
        final result = DateTime(today.year, today.month + ahead, day);
        if (result.day == day && !result.isBefore(today)) return result;
      }
      return null;
    }

    var isMarked = false;
    int? time(int hour, int minute, String? meridiem) {
      final mark = meridiem?.replaceAll('.', '');
      if (mark != null) isMarked = true;
      var hours = hour;
      if ((mark == 'pm' || (mark == null && isAfternoon)) && hours < 12) {
        hours += 12;
      }
      if ((mark == 'am' || (mark == null && isMorning)) && hours == 12) {
        hours = 0;
      }
      if (mark == null && isNoon && hours <= 5) hours += 12;
      return hours < 24 && minute < 60 ? hours * 60 + minute : null;
    }

    /// Takes the first match of [pattern] out of the line when [read]
    /// makes something of it.
    var gap = 0;
    bool take(
      RegExp pattern,
      bool Function(RegExpMatch match) read, {
      bool isDay = false,
    }) {
      final match = pattern.firstMatch(found.rest);
      if (match == null || !read(match)) return false;
      var before = found.rest.substring(0, match.start);
      var after = ' ${found.rest.substring(match.end)}';
      if (isDay) {
        before = before.replaceFirst(_leadIn, '');
        after = after.replaceFirst(_leadOut, ' ');
      }
      after = after.replaceFirst(_particle, ' ');
      gap = before.length;
      found.rest = '$before$after';
      return true;
    }

    int number(RegExpMatch match, int group) => int.parse(match.group(group)!);

    int? yearOf(String? text) =>
        text == null ? null : int.parse(text) + (text.length <= 2 ? 2000 : 0);

    take(_morningPhrase, (_) => true);
    take(_isoDate, (match) {
      found.day = date(number(match, 3), number(match, 2), number(match, 1));
      return found.day != null;
    }, isDay: true);
    if (found.day == null) {
      take(_monthDayCjk, (match) {
        found.day = date(
          number(match, 3),
          number(match, 2),
          yearOf(match.group(1)),
        );
        return found.day != null;
      }, isDay: true);
    }
    if (found.day == null) {
      take(_dayMonthVi, (match) {
        found.day = date(
          number(match, 1),
          number(match, 2),
          yearOf(match.group(3)),
        );
        return found.day != null;
      }, isDay: true);
    }
    if (found.day == null) {
      take(_dayMonthName, (match) {
        found.day = date(
          number(match, 1),
          _monthByName[match.group(2)!.toLowerCase()]!,
          yearOf(match.group(3)),
        );
        return found.day != null;
      }, isDay: true);
    }
    if (found.day == null) {
      take(_monthNameDay, (match) {
        found.day = date(
          number(match, 2),
          _monthByName[match.group(1)!.toLowerCase()]!,
          yearOf(match.group(3)),
        );
        return found.day != null;
      }, isDay: true);
    }
    if (found.day == null) {
      take(_dayMonth, (match) {
        final dotted = match.group(1) == null;
        final first = number(match, dotted ? 4 : 1);
        final second = number(match, dotted ? 5 : 2);
        final isSwapped = isMonthFirst && !dotted && first <= 12;
        found.day = date(
          isSwapped ? second : first,
          isSwapped ? first : second,
          yearOf(match.group(dotted ? 6 : 3)),
        );
        return found.day != null;
      }, isDay: true);
    }

    // Words for a day; they are taken out even when a date was written too.
    for (final (pattern, ahead) in [
      (_dayAfter, 2),
      (_today, 0),
      (_tomorrow, 1),
      (_bareDayAfter, 2),
      (_bareTomorrow, 1),
    ]) {
      take(pattern, (_) {
        found.day ??= DateTime(today.year, today.month, today.day + ahead);
        return true;
      }, isDay: true);
    }
    int count(RegExpMatch match) =>
        int.tryParse(match.group(1) ?? match.group(2)!) ?? 1;
    for (final (pattern, days) in [(_inDays, 1), (_inWeeks, 7)]) {
      take(pattern, (match) {
        found.day ??= DateTime(
          today.year,
          today.month,
          today.day + count(match) * days,
        );
        return true;
      });
    }
    take(_inMonths, (match) {
      found.day ??= DateTime(today.year, today.month + count(match), today.day);
      return true;
    });
    take(_weekend, (_) {
      found.day ??= DateTime(
        today.year,
        today.month,
        today.day + (6 - today.weekday) % 7,
      );
      return true;
    });
    take(_monthEnd, (_) {
      found.day ??= DateTime(today.year, today.month + 1, 0);
      return true;
    });
    final isNextMonth = take(_nextMonth, (_) => true);
    take(_weekdayZh, (match) {
      final index = '一二三四五六日天'.indexOf(match.group(2)!).clamp(0, 6);
      final ahead = match.group(1) == '下'
          ? 8 - today.weekday + index
          : (index + 1 - today.weekday + 6) % 7 + 1;
      found.day ??= DateTime(today.year, today.month, today.day + ahead);
      return true;
    }, isDay: true);
    final isNextWeek = take(_nextWeek, (_) => true);
    for (final (index, pattern) in _weekdays.indexed) {
      take(pattern, (match) {
        // "next Friday" said on a Thursday is not tomorrow.
        final isNext = _next.hasMatch(found.rest.substring(0, match.start));
        final ahead = isNextWeek || isNext
            ? 8 - today.weekday + index
            : (index + 1 - today.weekday + 6) % 7 + 1;
        found.day ??= DateTime(today.year, today.month, today.day + ahead);
        return true;
      }, isDay: true);
    }
    if (isNextWeek) {
      found.day ??= DateTime(today.year, today.month, today.day + 7);
    }

    // "in 2 hours": counted from now, and it may land on the next day.
    void ahead(int minutes) {
      final at = now.add(Duration(minutes: minutes));
      found.day ??= DateTime(at.year, at.month, at.day);
      found.minutes = at.hour * 60 + at.minute;
    }

    take(_halfHourAhead, (_) {
      ahead(30);
      return true;
    });
    for (final (pattern, unit) in [(_inHours, 60), (_inMinutes, 1)]) {
      if (found.minutes != null) break;
      take(pattern, (match) {
        ahead(count(match) * unit);
        return true;
      });
    }
    final isCounted = found.minutes != null;

    if (found.minutes == null) {
      take(_hourLess, (match) {
        final less = number(match, 2);
        final whole = time(number(match, 1), 0, null);
        if (whole == null || less >= 60) return false;
        found.minutes = (whole - less) % (24 * 60);
        return true;
      });
    }
    if (found.minutes == null) {
      take(_hourPart, (match) {
        final whole = time(
          int.parse(match.group(3) ?? match.group(4)!),
          0,
          null,
        );
        if (whole == null) return false;
        final offset = match.group(5) != null
            ? 30
            : match.group(1) != null || match.group(6) != null
            ? 15
            : -15;
        found.minutes = (whole + offset) % (24 * 60);
        return true;
      });
    }
    if (found.minutes == null) {
      take(_clockDot, (match) {
        final dotted = match.group(1) == null;
        found.minutes = time(
          number(match, dotted ? 3 : 1),
          number(match, dotted ? 4 : 2),
          null,
        );
        return found.minutes != null;
      });
    }
    if (found.minutes == null) {
      take(_clock, (match) {
        found.minutes = time(
          number(match, 1),
          number(match, 2),
          match.group(3)?.toLowerCase(),
        );
        return found.minutes != null;
      });
    }
    if (found.minutes == null) {
      take(_hourMeridiem, (match) {
        found.minutes = time(
          number(match, 1),
          0,
          match.group(2)!.toLowerCase(),
        );
        return found.minutes != null;
      });
    }
    if (found.minutes == null) {
      take(_hourHalf, (match) {
        final towards = match.group(4);
        final hour = towards != null
            ? int.parse(towards) - 1
            : int.parse(match.group(1) ?? match.group(2) ?? match.group(3)!);
        found.minutes = hour < 0 ? null : time(hour, 30, null);
        return found.minutes != null;
      });
    }
    for (final pattern in [_hourUnit, _hourAfterWord]) {
      if (found.minutes != null) break;
      take(pattern, (match) {
        found.minutes = time(number(match, 1), 0, null);
        return found.minutes != null;
      });
    }
    // "9h sáng": the part of the day goes with the hour. In "ăn tối 7h"
    // it is part of what to do, and stays.
    if (found.minutes != null && !isCounted) {
      final after = _dayPartAfter.firstMatch(found.rest.substring(gap));
      if (after != null) {
        found.rest =
            '${found.rest.substring(0, gap)} '
            '${found.rest.substring(gap + after.end)}';
      } else {
        final before = _dayPartBefore.firstMatch(found.rest.substring(0, gap));
        if (before != null) {
          found.rest =
              '${found.rest.substring(0, before.start)} '
              '${found.rest.substring(gap)}';
        }
      }
    }

    // "noon" and "midnight" are a time when no hour is written.
    for (final (pattern, minutes) in [(_noonExact, 12 * 60), (_midnight, 0)]) {
      if (found.minutes != null) break;
      take(pattern, (_) {
        found.minutes = minutes;
        return true;
      });
    }

    int? dayNumber;
    for (final pattern in [_dayCjk, _dayAfterWord, _dayOrdinal]) {
      if (found.day != null) break;
      take(pattern, (match) {
        found.day = dayOfMonth(number(match, 1));
        if (found.day != null) dayNumber = number(match, 1);
        return found.day != null;
      });
    }
    // "the 3rd next month", or just "next month": a month from today.
    if (isNextMonth && (found.day == null || dayNumber != null)) {
      found.day = DateTime(today.year, today.month + 1, dayNumber ?? today.day);
    }

    // "họp 3h" typed at ten in the morning is three in the afternoon: an
    // early hour that is already behind us today was not meant.
    final minutes = found.minutes;
    final nowMinutes = now.hour * 60 + now.minute;
    if (minutes != null &&
        !isCounted &&
        !isMarked &&
        !isAfternoon &&
        !isMorning &&
        !isNoon &&
        (found.day == null || found.day == today) &&
        minutes >= 60 &&
        minutes < 7 * 60 &&
        minutes < nowMinutes &&
        minutes + 12 * 60 > nowMinutes) {
      found.minutes = minutes + 12 * 60;
    }
    return found;
  }
}

/// The start of a stretch of time, with the half of the day it has to
/// itself or shares with the end: "9-11am" is nine in the morning.
String _startOfRange(Match match) {
  final hour = match.group(1)!;
  final minute = match.group(2) ?? '';
  final own = match.group(3);
  if (own != null) return '$hour$minute$own ';
  final shared = match.group(5) ?? match.group(6);
  if (shared == null) return minute.isEmpty ? '${hour}h ' : '$hour$minute ';
  final half = shared.toLowerCase();
  // "11-1pm" begins before noon.
  final isBefore =
      half == 'pm' &&
      int.parse(hour) != 12 &&
      (int.parse(hour) > int.parse(match.group(4)!) || match.group(4) == '12');
  if (isBefore) return '$hour${minute}am ';
  if (minute.isEmpty || half == 'am' || half == 'pm') {
    return '$hour$minute$shared ';
  }
  return '$hour$minute ';
}

final _everyDay = _words([
  'every day', 'everyday', 'each day', 'daily', 'every morning', //
  'every evening', 'every night', 'every afternoon', 'mỗi ngày', 'hàng ngày',
  'hằng ngày', 'ngày nào cũng', 'mỗi sáng', 'mỗi trưa', 'mỗi chiều', 'mỗi tối',
  'hàng đêm', 'jeden tag', 'täglich', 'jeden morgen', 'jeden abend',
  'cada día', 'todos los días', 'todas las noches', 'todas las mañanas',
  'chaque jour', 'tous les jours', 'chaque matin', 'chaque soir',
  'tous les matins', 'tous les soirs', '毎日', '毎朝', '毎晩', '매일', '매일 아침',
  '매일 저녁', '每天', '每日', '天天', '每天早上', '每天晚上', 'todos os dias',
  'todo dia', 'todo o dia', 'diariamente', 'toda noite', 'toda manhã',
  'ogni giorno', 'tutti i giorni', 'ogni mattina', 'ogni sera', 'elke dag',
  'iedere dag', 'dagelijks', 'elke ochtend', 'elke avond', 'каждый день',
  'ежедневно', 'каждое утро', 'каждый вечер', 'varje dag', 'dagligen',
  'varje morgon', 'varje kväll',
]);

final _everyWorkday = _words([
  'every weekday', 'on weekdays', 'weekdays', 'ngày thường', //
  'các ngày trong tuần', 'werktags', 'unter der woche', 'entre semana',
  'en semaine', '平日', '평일', '工作日', 'dias úteis', 'nei giorni feriali',
  'doordeweeks', 'по будням', 'på vardagar',
]);

/// "weekly", and the words that turn the weekday next to them into every
/// such day.
final _everyWeek = _words([
  'every week', 'each week', 'weekly', 'hàng tuần', 'hằng tuần', 'mỗi tuần', //
  'jede woche', 'wöchentlich', 'cada semana', 'todas las semanas',
  'chaque semaine', 'toutes les semaines', '毎週', '매주', '每周', '每週', '每星期',
  'toda semana', 'todas as semanas', 'ogni settimana', 'elke week',
  'iedere week', 'wekelijks', 'каждую неделю', 'еженедельно', 'varje vecka',
]);

/// "every" before the name of a day.
const _every =
    r'(?<![\p{L}])(?:every|each|mỗi|moi|jeden|cada|todos los|todas las|'
    r'chaque|tous les|ogni|tutti i|todos os|todas as|toda|todo|elke|iedere|'
    r'каждый|каждую|каждое|varje|alla)\s+';

final _everyLead = _pattern(_every);
final _andDay = _pattern(
  r'\s*(?:,|&|\+|、|・|(?<![\p{L}])(?:and|và|va|und|y|et|e|en|и|och|と|和)(?![\p{L}]))\s*',
);

/// "thứ 2, 4, 6" and "thứ 2-6".
final _weekdaysVi = _pattern(
  r'(?<![\p{L}])(?:thứ|thu|t)\s?([2-7](?:\s?(?:,|-|và|va|\s)\s?(?:thứ |thu |t)?[2-7])+)(?![\p{L}\d/:])',
);

/// "on Mondays", "montags".
final _weekdaysPlural = _pattern(
  r'(?<![\p{L}])(?:on\s+)?(?:(mondays|montags)|(tuesdays|dienstags)|'
  r'(wednesdays|mittwochs)|(thursdays|donnerstags)|(fridays|freitags)|'
  r'(saturdays|samstags)|(sundays|sonntags))(?![\p{L}])',
);

/// "毎週月・水・金", "每周一三五", "매주 월수금".
final _weekdaysCjk = _pattern(
  r'(?:毎週|每周|每週|每星期|매주)\s?'
  r'((?:[月火水木金土日](?:曜日?)?[・、と]){1,6}[月火水木金土日](?:曜日?)?'
  r'|[月火水木金土日]曜日?|[一二三四五六日天]{1,7}|[월화수목금토일]{2,7}(?![\p{L}]))の?',
);

/// The days of the week [text] asks to come back on, and the text without
/// those words; null when it is for once.
({int weekdays, String rest})? _repeat(String text, DateTime now) {
  ({int weekdays, String rest}) without(int weekdays, int start, int end) => (
    weekdays: weekdays,
    rest: '${text.substring(0, start)} ${text.substring(end)}',
  );

  for (final (pattern, days) in [(_everyWorkday, 31), (_everyDay, 127)]) {
    if (pattern.firstMatch(text) case final match?) {
      return without(days, match.start, match.end);
    }
  }
  if (_weekdaysCjk.firstMatch(text) case final match?) {
    var days = 0;
    for (final letter in match.group(1)!.replaceAll('曜日', '曜').split('')) {
      for (final names in const ['月火水木金土日', '一二三四五六日', '월화수목금토일']) {
        final index = names.indexOf(letter);
        if (index >= 0) days |= 1 << index;
      }
      if (letter == '天') days |= 64;
    }
    return without(days, match.start, match.end);
  }

  final every = _everyLead.firstMatch(text);
  if (every != null) {
    final weekend = _weekend.matchAsPrefix(text, every.end);
    if (weekend != null) return without(96, every.start, weekend.end);
  }
  final week = _everyWeek.firstMatch(text);

  // "thứ 2, 4, 6" says by itself that it is for every week.
  if (_weekdaysVi.firstMatch(text) case final match?) {
    final listed = [
      for (final digit in RegExp('[2-7]').allMatches(match.group(1)!))
        int.parse(digit.group(0)!) - 2,
    ];
    var days = 0;
    if (match.group(1)!.contains('-') &&
        listed.length == 2 &&
        listed.first < listed.last) {
      for (var day = listed.first; day <= listed.last; day++) {
        days |= 1 << day;
      }
    } else {
      for (final day in listed) {
        days |= 1 << day;
      }
    }
    final start = every?.end == match.start ? every!.start : match.start;
    final found = without(days, start, match.end);
    return (weekdays: days, rest: found.rest.replaceFirst(_everyWeek, ' '));
  }
  if (_weekdaysPlural.firstMatch(text) case final match?) {
    final index = [
      for (var group = 1; group <= 7; group++)
        if (match.group(group) != null) group - 1,
    ].single;
    return without(1 << index, match.start, match.end);
  }

  // "every Monday and Thursday", or "Monday ... every week".
  if (every != null) {
    final (days, end) = _weekdaysAt(text, every.end);
    if (days != 0) return without(days, every.start, end);
  }
  if (week == null) return null;
  final rest = without(0, week.start, week.end).rest;
  for (var start = 0; start < rest.length; start++) {
    final (days, end) = _weekdaysAt(rest, start);
    if (days == 0) continue;
    return (
      weekdays: days,
      rest:
          '${rest.substring(0, start).replaceFirst(_leadIn, '')} '
          '${rest.substring(end)}',
    );
  }
  return (weekdays: 1 << (now.weekday - 1), rest: rest);
}

/// More than one of a day, as it stands after "every" in some languages:
/// "tous les mardis".
final _weekdaysMany = [
  for (final names in _weekdayNames)
    _words([for (final name in names) '${name}s']),
];

/// The days of the week named one after the other from [start] on, and
/// where they end.
(int days, int end) _weekdaysAt(String text, int start) {
  var days = 0;
  var end = start;
  var at = start;
  while (true) {
    RegExpMatch? match;
    for (final (index, pattern) in _weekdays.indexed) {
      match =
          (_weekdaysMany[index].matchAsPrefix(text, at) ??
                  pattern.matchAsPrefix(text, at))
              as RegExpMatch?;
      if (match == null) continue;
      days |= 1 << index;
      break;
    }
    if (match == null) return (days, end);
    end = match.end;
    final and = _andDay.matchAsPrefix(text, end);
    if (and == null) return (days, end);
    at = and.end;
  }
}

final _lunar = _words([
  'âm lịch', 'am lich', 'âl', '(al)', 'lunar calendar', 'lunar', //
  'mondkalender', 'calendario lunar', 'calendrier lunaire', 'lunaire', '旧暦',
  '음력', '农历', '農曆', '阴历', '陰曆', 'calendário lunar', 'calendario lunare',
  'maankalender', 'по лунному календарю', 'månkalendern',
]);

final _everyYear = _words([
  'every year', 'each year', 'yearly', 'annually', 'hàng năm', 'hằng năm', //
  'mỗi năm', 'jedes jahr', 'jährlich', 'cada año', 'todos los años',
  'chaque année', 'tous les ans', '毎年', '매년', '每年', 'todo ano',
  'todos os anos', 'ogni anno', 'tutti gli anni', 'elk jaar', 'ieder jaar',
  'каждый год', 'ежегодно', 'varje år',
]);

/// Days that come back every year without it being said.
final _yearlyDay = _words([
  'birthday', 'anniversary', 'memorial day', 'sinh nhật', 'giỗ', //
  'ngày cưới', 'kỷ niệm', 'geburtstag', 'hochzeitstag', 'jahrestag',
  'cumpleaños', 'aniversario', 'anniversaire', '誕生日', '記念日', '生日', '纪念日',
  '紀念日', '忌日', '생일', '기념일', 'aniversário', 'compleanno', 'anniversario',
  'verjaardag', 'trouwdag', 'день рождения', 'годовщина', 'födelsedag',
  'bröllopsdag', 'årsdag',
]);

/// A day for the calendar out of [text]; null when it names no day.
QuickEvent? parseQuickEvent(
  String text,
  DateTime now, {
  bool isMonthFirst = false,
}) {
  final isLunar = _lunar.hasMatch(text);
  final isYearly = _everyYear.hasMatch(text) || _yearlyDay.hasMatch(text);
  var plain = text.replaceAll(_lunar, ' ').replaceAll(_everyYear, ' ');
  (int, int, int?)? written;
  if (isLunar) {
    // The moon has days the sun does not, such as the 30th of February, so
    // the two numbers are taken as they stand.
    for (final pattern in [_monthDayCjk, _dayMonthVi, _dayMonth]) {
      final match = pattern.firstMatch(plain);
      if (match == null) continue;
      int? number(int group) => int.tryParse(match.group(group) ?? '');
      var (day, month, year) = pattern == _monthDayCjk
          ? (number(3)!, number(2)!, number(1))
          : (number(1) ?? number(4)!, number(2) ?? number(5)!, number(3));
      if (pattern == _dayMonth && (isMonthFirst || month > 12) && day <= 12) {
        (day, month) = (month, day);
      }
      if (day < 1 || day > 30 || month < 1 || month > 12) continue;
      written = (day, month, year);
      plain =
          '${plain.substring(0, match.start)} ${plain.substring(match.end)}';
      break;
    }
    if (written == null) return null;
  }
  final when = _When.read(plain, now, isMonthFirst: isMonthFirst);
  final day = when.day;
  if (written == null) {
    if (day == null) return null;
    written = (day.day, day.month, day.year);
  }
  final title = when.rest
      .replaceAll(RegExp(r'[()]|\s+'), ' ')
      .replaceAll(RegExp(r' {2,}'), ' ')
      .replaceAll(_edges, '')
      .replaceFirst(_dangling, '');
  if (title.isEmpty) return null;
  final (dayOfMonth, month, year) = written;
  // A lunar day is nearly always one that comes every year.
  final repeats = isYearly || (isLunar && year == null);
  return QuickEvent(
    LifeEvent(
      title: title,
      calendar: isLunar ? EventCalendar.lunar : EventCalendar.solar,
      day: dayOfMonth,
      month: month,
      year: repeats ? null : year ?? lunarDate(now).year,
      repeatsYearly: repeats,
      minutes: when.minutes,
    ),
  );
}

/// Where one line lists several things bought: "coffee 45k, petrol 50k".
final _between = RegExp(r'(?<!\d),|,(?!\d)|[;；、，]');

/// Everything [text] says was spent, each amount with its own name; empty
/// when there is no amount in it. A day named with the first is the day of
/// them all.
List<QuickExpense> parseQuickSpending(
  String text,
  DateTime now, {
  bool isMonthFirst = false,
}) {
  final parts = text.split(_between);
  if (parts.length > 1) {
    final each = [
      for (final part in parts)
        RegExp(r'\d').hasMatch(part)
            ? _spending(part.trim(), now, isMonthFirst, isSpent: true)
            : null,
    ];
    if (each.every((spent) => spent != null && spent.draft.note.isNotEmpty)) {
      final day = each.first!.day;
      return [
        for (final spent in each)
          QuickExpense(spent!.draft, day: spent.day ?? day),
      ];
    }
  }
  return [?_spending(text, now, isMonthFirst, isSpent: true)];
}

/// Whether every thing listed in [text] has an amount that is money, so
/// that it is a list of things bought without being told so.
bool isSpendingList(String text) {
  final parts = text.split(_between);
  return parts.length > 1 && parts.every(_hasMoney);
}

/// Whether every thing listed in [text] would be spending on its own where
/// all is noted: "lunch 12, taxi 8" names no money, yet says it twice.
bool isPlainSpendingList(
  String text,
  DateTime now, {
  bool isMonthFirst = false,
}) {
  final parts = text.split(_between);
  return parts.length > 1 &&
      parts.every(
        (part) =>
            parseQuickEntry(
                  part.trim(),
                  now,
                  isCapture: true,
                  isMonthFirst: isMonthFirst,
                )
                is QuickExpense,
      );
}

/// A to-do out of [text], whatever it says; null when nothing is left of
/// it without the day and the time.
QuickTodo? parseQuickTodo(
  String text,
  DateTime now, {
  bool isMonthFirst = false,
}) => _todo(text, now, isMonthFirst);
