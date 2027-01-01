import 'package:flutter/foundation.dart';

import 'expense.dart';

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
  const QuickTodo({required this.title, this.day, this.minutes});

  final String title;

  /// The day it is for; null for one that is simply open.
  final DateTime? day;

  /// The time to be reminded at, as minutes after midnight.
  final int? minutes;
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
  final hasMoney = _moneyMark.hasMatch(line) && !_distance.hasMatch(line);
  // "coffee 45k 3/1" in March was bought in January, not planned for the
  // January to come.
  final passed = afterSpend != null || hasMoney || isCapture
      ? when.passed
      : null;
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
  // "coffee 45k yesterday" was spent; "pay rent 3tr tomorrow" is to do.
  if (hasMoney && !isLater && when.minutes == null) {
    final spending = _spending(line, now, isMonthFirst);
    if (spending != null && spending.draft.note.isNotEmpty) return spending;
  }
  if (isCapture) {
    if ((when.day == null || passed != null) && when.minutes == null) {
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
  final isQuestion = RegExp('[?？]').hasMatch(line);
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

/// Words left hanging at the end once the day and time are out: "họp vào".
final _dangling = RegExp(
  r'\s+(?:vào|lúc|at|on|um|am|a las|a la|às|à|el|le|il|op|om|в|на|på)$',
  caseSensitive: false,
  unicode: true,
);

QuickTodo? _todo(String text, DateTime now, bool isMonthFirst) {
  final when = _When.read(text, now, isMonthFirst: isMonthFirst);
  final title = when.rest
      .replaceAll(RegExp(r'\s+'), ' ')
      .replaceAll(RegExp(r'^[\s,;:.\-–]+|[\s,;:\-–]+$'), '')
      .replaceFirst(_dangling, '');
  return title.isEmpty
      ? null
      : QuickTodo(title: title, day: when.day, minutes: when.minutes);
}

final _yesterday = _words([
  'yesterday', 'hôm qua', 'gestern', 'ayer', 'hier', '昨日', '어제', '昨天', //
  'ontem', 'ieri', 'gisteren', 'вчера', 'igår', 'i går',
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
  r'\s+(?:[\p{L}]+\s+)?\d+(?:[.,]\d+)?\s?k(?![\p{L}])',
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
QuickExpense? _spending(String text, DateTime now, bool isMonthFirst) {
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
];

/// The ones among [_spendWords] for buying, where a small number may count
/// what was bought: "bought 2 tickets". After "spent" or "paid" a number is
/// always money.
const _buyWords = [
  'bought', 'buy', 'mua', 'gekauft', 'compré', 'acheté', '買った', '买了', '买', //
  'comprei', 'comprato', 'gekocht', 'купил', 'купила', 'köpte',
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
];

/// Whether [word] is written without spaces between words (Chinese,
/// Japanese, Korean), so nothing marks where it ends.
bool _isUnspaced(String word) => word.codeUnitAt(0) >= 0x2E80;

final _letterOrDigit = RegExp(r'^[\p{L}\d]', unicode: true);

/// What follows the first of [words] that [text] starts with, or null when
/// it starts with none of them.
String? _stripLead(String text, List<String> words) {
  final lower = text.toLowerCase();
  String? best;
  for (final word in words) {
    if (!lower.startsWith(word)) continue;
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

/// A number that says it is money: "45k", "1tr2", "$5", "500円", "3万".
const _currencyWords =
    r'円|元|块|塊|원|руб\.?|рубл(?:ей|я|ь)|р\.?|kr|zł|đồng|đ|vnd|usd|eur|gbp|jpy|krw|cny|rmb|'
    r'brl|rub|sek|chf|dollars?|bucks?|euros?|reais|pesos?|pounds?|yen|yuan|won|'
    r'kronor|franken';

/// Currency codes that may stand before the amount: "USD 5", "CHF 12".
const _currencyCodes = r'usd|eur|gbp|chf|sek|brl|rub|cny|jpy|krw|vnd';

final _moneyMark = RegExp(
  r'\d\s?(?:k|tr|triệu|nghìn|ngàn|m|₫|万|萬|만|'
  '$_currencyWords'
  r')(?![\p{L}])'
  r'|[€$£¥₩฿₽]\s?\d|\d\s?[€$£¥₩฿₽]'
  '|(?<![\\p{L}])(?:$_currencyCodes)\\s?\\d',
  caseSensitive: false,
  unicode: true,
);

ExpenseDraft? _expense(String text) {
  var plain = text
      // "3万" and "2.5만" are ten-thousands, "5千" thousands.
      .replaceAllMapped(RegExp(r'(\d+(?:[.,]\d+)?)\s?(万|萬|만|千|천)'), (match) {
        final number = double.parse(match.group(1)!.replaceAll(',', '.'));
        final unit = '万萬만'.contains(match.group(2)!) ? 10000 : 1000;
        return ' ${(number * unit).round()} ';
      })
      // Signs and names of currencies say nothing the amount does not.
      // "R$ 8", "US$5": the letters belong to the sign.
      .replaceAll(RegExp(r'(?<![\p{L}])(?:R|US|A|C|S|HK|NZ)\$'), r' $')
      .replaceAll(
        RegExp(
          '(?<![\\p{L}])(?:$_currencyCodes)\\s?(?=\\d)',
          caseSensitive: false,
          unicode: true,
        ),
        ' ',
      )
      .replaceAll(RegExp(r'[€$£¥₩฿₽₫]'), ' ')
      .replaceAll(
        RegExp(
          '(?<=\\d)\\s?(?:$_currencyWords)(?![\\p{L}])',
          caseSensitive: false,
          unicode: true,
        ),
        ' ',
      )
      // "コーヒー500" has no space for the amount to stand apart.
      .replaceAll(RegExp('(?<=\\d)(?=[$_cjk])|(?<=[$_cjk])(?=\\d)'), ' ');
  plain = plain.replaceAll(RegExp(r'\s+'), ' ').trim();
  return ExpenseDraft.parse(plain);
}

/// A word list as one pattern. Words written with spaces must stand alone;
/// the others match anywhere.
RegExp _words(Iterable<String> words) {
  final sorted = words.toList()..sort((a, b) => b.length.compareTo(a.length));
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
  'domani', 'завтра', 'imorgon', 'i morgon',
]);

final _today = _words([
  'today', 'tonight', 'this evening', 'this afternoon', 'this morning', //
  'hôm nay', 'tối nay', 'chiều nay', 'sáng nay', 'trưa nay', 'đêm nay',
  'heute morgen', 'heute früh', 'heute abend', 'heute nacht', 'heute',
  'hoy', 'esta noche', 'esta tarde', "aujourd'hui", 'ce soir', '今日', '今朝',
  '今夜', '今晩', '오늘', '今天', '今晚', '今早', 'hoje', 'oggi', 'stasera',
  'stamattina', 'vandaag', 'vanavond', 'сегодня', 'idag', 'i dag', 'ikväll',
  'i kväll',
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
    for (final name in names) name: index + 1,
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
  r'(?:(?<![\p{L}])(?:ngày|mùng|mồng)\s+)?(?<![\d.,/:])(\d{1,2})\s+tháng\s+(\d{1,2})'
  r'(?:\s+năm\s+(\d{4}))?(?!\d)',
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
final _amAfterHour = _pattern(r'\d\s?(?:am|a\.m\.)(?![\p{L}])');
final _pmAfterHour = _pattern(r'\d\s?(?:pm|p\.m\.)(?![\p{L}])');
final _noon = _words(_noonWords);

/// A part of the day right after where a time stood ("9h sáng"), or, in
/// the languages that write it first, right before ("午後3時").
final _dayPartAfter = RegExp(
  '^\\s*(?:${_alternatives([..._afternoonWords, ..._morningWords, ..._noonWords].where((word) => !_isUnspaced(word)))})(?![\\p{L}])',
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
  '|(?<![\\p{L}\\d])$word(?=\\s+(?:lúc\\s+)?\\d)'
  '|(?<=\\d\\s?(?:h|giờ)\\s?\\d{0,2}\\s+)$word(?![\\p{L}\\d])',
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

final _weekdays = [for (final names in _weekdayNames) _words(names)];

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
    r'(?:(?<![\p{L}])(?:at|lúc|um|a las|a la|à|às|alle|om|kl\.?|klockan|в)\s+)?';

// "12:30", "12h30", "7 giờ 30", "12時30分", with "pm" if it follows.
final _clock = _pattern(
  '$_at'
  r'(?<!\d)(\d{1,2})\s?(?::|h|g|giờ|時|时|시|点|點)\s?(\d{2})(?!\d)\s?(?:分|분)?'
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
  r'(?:(?:h|giờ|uhr|heures?|horas?|uur|часов|часа|час)(?![\p{L}\d])'
  // "3時に会議" runs on without a space; "3時間" is a length of time.
  r'|(?:時|时|시|点|點)(?![間间간\d])(?:钟|鐘)?)',
);

// "7h rưỡi", "7 rưỡi", "half past 7", "7時半", "7点半", "7시 반".
final _hourHalf = _pattern(
  '$_at'
  r'(?:(?<![\d.,])(\d{1,2})\s?(?:h|giờ)?\s?rưỡi(?![\p{L}])'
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
  r'(?:ngày nữa|hôm nữa|日後|天后|天後|일 후|일 뒤)',
);

// "in 2 weeks", "2 tuần nữa", "2週間後".
final _inWeeks = _pattern(
  '$_in'
  r'(?:weeks?|wochen?|semaines?|semanas?|settiman[ae]|weken|недел[юиь]|veckor|vecka)(?![\p{L}])'
  '|$_count'
  r'(?:tuần nữa|週間後|周后|週後|星期后|주 후|주 뒤)',
);

// "in 2 months", "2 tháng nữa", "2か月後".
final _inMonths = _pattern(
  '$_in'
  r'(?:months?|monat(?:en?)?|mois|mes(?:es)?|mês|mes[ei]|maand(?:en)?|месяц(?:а|ев)?|månad(?:er)?)(?![\p{L}])'
  '|$_count'
  r'(?:tháng nữa|か月後|ヶ月後|个月后|個月後|개월 후|달 뒤)',
);

// "in 2 hours", "2 tiếng nữa", "2時間後".
final _inHours = _pattern(
  // Dutch "om 9 uur" is nine o'clock, not nine hours from now.
  r'(?!om\s+\d{1,3}\s+uur)'
  '$_in'
  r'(?:hours?|hrs?|stunden?|heures?|horas?|or[ae]|uur|час(?:а|ов)?|timmar|timme)(?![\p{L}])'
  '|$_count'
  r'(?:tiếng nữa|giờ nữa|時間後|小时后|小時後|시간 후|시간 뒤)',
);

// "in 30 minutes", "30 phút nữa", "30分後".
final _inMinutes = _pattern(
  '$_in'
  r'(?:minutes?|mins?|minuten?|minutos?|minut[oi]|минут[уы]?|minuter)(?![\p{L}])'
  '|$_count'
  r'(?:phút nữa|分後|分钟后|分鐘後|분 후|분 뒤)',
);

// "8h kém 15": a quarter to eight.
final _hourLess = _pattern(
  '$_at'
  r'(?<![\d.,])(\d{1,2})\s?(?:h|giờ)\s?kém\s?(\d{1,2})(?!\d)',
);

// "um 15.30", "alle 15.30", "kl. 15.30", "15.30 Uhr".
final _clockDot = _pattern(
  r'(?<![\p{L}])(?:at|um|alle|om|kl\.?|klockan|às|a las|à|в)\s+(\d{1,2})\.(\d{2})(?![\d.])'
  r'|(?<![\d.,])(\d{1,2})\.(\d{2})\s?(?:uhr|uur)(?![\p{L}])',
);

// "at 9", "lúc 9", "um 9", "a las 9", "à 9", "às 9", "alle 9", "om 9".
final _hourAfterWord = _pattern(
  r'(?<![\p{L}])(?:at|lúc|um|a las|a la|à|às|alle|om|kl\.?|klockan|в)\s+'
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

  static _When read(String text, DateTime now, {bool isMonthFirst = false}) {
    final found = _When(text);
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
