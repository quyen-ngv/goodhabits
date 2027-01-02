import 'quick_entry.dart';

/// What a sign at the start of a line asks for: "@spend 45k coffee". Such a
/// line is always read on the phone and never sent anywhere.
enum QuickCommand { spend, todo, habit, event, note, help }

/// Why something typed could not be written down.
enum QuickGap {
  /// Spending without an amount.
  amount,

  /// An event without a day.
  day,

  /// An event on a day that is over.
  past,

  /// A sign with nothing behind it.
  words,

  /// A line that says none of these things.
  unread,
}

typedef QuickProblem = ({QuickCommand? command, QuickGap gap, String text});

/// What [readQuickText] makes of a whole message.
class QuickRead {
  const QuickRead({
    this.entries = const [],
    this.problems = const [],
    this.hasCommand = false,
    this.asksHelp = false,
  });

  final List<QuickEntry> entries;
  final List<QuickProblem> problems;

  /// Whether a sign was used anywhere in it.
  final bool hasCommand;

  /// Whether it asks what can be typed: "@", "@help", or a sign with a word
  /// nobody knows.
  final bool asksHelp;

  /// Whether every line of it was understood.
  bool get isWhole => entries.isNotEmpty && problems.isEmpty;
}

/// The words behind the sign for each command, in every language the app
/// speaks. English ones work everywhere.
const _names = {
  'en': {
    QuickCommand.spend: ['spend', 'spent', 'expense', 'money', 'pay', 'buy'],
    QuickCommand.todo: ['todo', 'to-do', 'task', 'remind', 'reminder'],
    QuickCommand.habit: ['habit', 'daily'],
    QuickCommand.event: ['event', 'calendar', 'date', 'birthday'],
    QuickCommand.note: ['note', 'notes', 'memo'],
    QuickCommand.help: ['help'],
  },
  'vi': {
    QuickCommand.spend: ['chi', 'chi tiêu', 'tiêu', 'tiền', 'mua'],
    QuickCommand.todo: ['việc', 'việc cần làm', 'nhắc', 'làm'],
    QuickCommand.habit: ['thói quen'],
    QuickCommand.event: ['lịch', 'sự kiện', 'hẹn', 'ngày'],
    QuickCommand.note: ['ghi', 'ghi chú'],
    QuickCommand.help: ['trợ giúp', 'hướng dẫn', 'giúp'],
  },
  'de': {
    QuickCommand.spend: ['ausgabe', 'ausgaben', 'geld', 'kosten'],
    QuickCommand.todo: ['aufgabe', 'erinnerung'],
    QuickCommand.habit: ['gewohnheit'],
    QuickCommand.event: ['termin', 'kalender', 'ereignis'],
    QuickCommand.note: ['notiz'],
    QuickCommand.help: ['hilfe'],
  },
  'es': {
    QuickCommand.spend: ['gasto', 'gastos', 'dinero'],
    QuickCommand.todo: ['tarea', 'recordatorio'],
    QuickCommand.habit: ['hábito'],
    QuickCommand.event: ['evento', 'cita', 'calendario'],
    QuickCommand.note: ['nota'],
    QuickCommand.help: ['ayuda'],
  },
  'fr': {
    QuickCommand.spend: ['dépense', 'dépenses', 'argent'],
    QuickCommand.todo: ['tâche', 'rappel'],
    QuickCommand.habit: ['habitude'],
    QuickCommand.event: ['événement', 'évènement', 'rdv', 'agenda'],
    QuickCommand.note: ['note'],
    QuickCommand.help: ['aide'],
  },
  'it': {
    QuickCommand.spend: ['spesa', 'spese', 'soldi'],
    QuickCommand.todo: ['attività', 'promemoria'],
    QuickCommand.habit: ['abitudine'],
    QuickCommand.event: ['evento', 'appuntamento', 'calendario'],
    QuickCommand.note: ['nota', 'appunto'],
    QuickCommand.help: ['aiuto'],
  },
  'ja': {
    QuickCommand.spend: ['支出', '出費', 'お金'],
    QuickCommand.todo: ['やること', 'タスク', 'リマインド'],
    QuickCommand.habit: ['習慣'],
    QuickCommand.event: ['予定', 'イベント', 'カレンダー'],
    QuickCommand.note: ['メモ', 'ノート'],
    QuickCommand.help: ['ヘルプ'],
  },
  'ko': {
    QuickCommand.spend: ['지출', '돈'],
    QuickCommand.todo: ['할일', '할 일', '알림'],
    QuickCommand.habit: ['습관'],
    QuickCommand.event: ['일정', '이벤트', '캘린더'],
    QuickCommand.note: ['메모', '노트'],
    QuickCommand.help: ['도움말'],
  },
  'nl': {
    QuickCommand.spend: ['uitgave', 'uitgaven', 'geld'],
    QuickCommand.todo: ['taak', 'herinnering'],
    QuickCommand.habit: ['gewoonte'],
    QuickCommand.event: ['afspraak', 'agenda', 'evenement'],
    QuickCommand.note: ['notitie'],
    QuickCommand.help: ['hulp'],
  },
  'pt': {
    QuickCommand.spend: ['gasto', 'despesa', 'dinheiro'],
    QuickCommand.todo: ['tarefa', 'lembrete'],
    QuickCommand.habit: ['hábito'],
    QuickCommand.event: ['evento', 'compromisso', 'agenda'],
    QuickCommand.note: ['nota'],
    QuickCommand.help: ['ajuda'],
  },
  'ru': {
    QuickCommand.spend: ['расход', 'расходы', 'траты', 'деньги'],
    QuickCommand.todo: ['задача', 'дело', 'напоминание'],
    QuickCommand.habit: ['привычка'],
    QuickCommand.event: ['событие', 'встреча', 'календарь'],
    QuickCommand.note: ['заметка'],
    QuickCommand.help: ['помощь'],
  },
  'sv': {
    QuickCommand.spend: ['utgift', 'utgifter', 'pengar'],
    QuickCommand.todo: ['uppgift', 'påminnelse'],
    QuickCommand.habit: ['vana'],
    QuickCommand.event: ['händelse', 'möte', 'kalender'],
    QuickCommand.note: ['anteckning'],
    QuickCommand.help: ['hjälp'],
  },
  'zh': {
    QuickCommand.spend: ['支出', '花费', '花費', '记账', '記帳'],
    QuickCommand.todo: ['待办', '待辦', '任务', '任務', '提醒'],
    QuickCommand.habit: ['习惯', '習慣'],
    QuickCommand.event: ['日程', '日历', '日曆', '活动', '活動'],
    QuickCommand.note: ['笔记', '筆記', '备忘', '備忘'],
    QuickCommand.help: ['帮助', '幫助'],
  },
};

/// The commands that write something down, in the order they are offered.
const quickCommands = [
  QuickCommand.spend,
  QuickCommand.todo,
  QuickCommand.habit,
  QuickCommand.event,
  QuickCommand.note,
];

/// How [command] is written everywhere: "@spend".
String quickSign(QuickCommand command) => '@${command.name}';

/// How the commands are called in [language], or nothing for English, where
/// that is what they are called anyway.
List<String> quickSignsIn(String language) {
  final names = _names[language.split(RegExp('[_-]')).first];
  if (names == null || language.startsWith('en')) return const [];
  return [for (final command in quickCommands) '@${names[command]!.first}'];
}

/// The commands that [typed], a sign and the start of a word, may become.
List<QuickCommand> quickCommandsFor(String typed) {
  final start = typed.substring(1).toLowerCase();
  return [
    for (final command in quickCommands)
      if (_names.values.any(
        (names) => names[command]!.any(
          (name) => name.startsWith(start) || foldAccents(name) == start,
        ),
      ))
        command,
  ];
}

const _signs = '@＠#＃';
final _sign = RegExp('(?:^|(?<=\\s))[$_signs]');
final _letter = RegExp(r'^[\p{L}\p{M}\-]', unicode: true);

/// The command right behind a sign at [start], and where its word ends.
(QuickCommand, int)? _commandAt(String line, int start) {
  final text = line.substring(start).toLowerCase();
  (QuickCommand, int)? best;
  for (final names in _names.values) {
    for (final MapEntry(key: command, value: words) in names.entries) {
      for (final word in words) {
        // "@chị Lan" is somebody, not "@chi": only a word typed without
        // accents is taken for one that has them.
        if (!text.startsWith(word) && !text.startsWith(foldAccents(word))) {
          continue;
        }
        final isSpaced = word.codeUnitAt(0) < 0x2E80;
        if (isSpaced && _letter.hasMatch(text.substring(word.length))) continue;
        if (best == null || word.length > best.$2) {
          best = (command, word.length);
        }
      }
    }
  }
  return best == null ? null : (best.$1, start + best.$2);
}

final _leadMarks = RegExp(r'^[\s:：,\-–]+');

/// The marks people put before the lines of a list.
final _bullet = RegExp(r'^(?:[-*•–·]|\[[ xX]?\]|\d{1,2}[.)])\s+');

/// Reads a whole message: lines that begin with a sign as what the sign
/// says, the lines under them the same way, and everything else the way
/// [parseQuickEntry] does.
QuickRead readQuickText(
  String text,
  DateTime now, {
  bool isCapture = false,
  bool isMonthFirst = false,
}) {
  final lines = [
    for (final line in text.split('\n'))
      if (line.trim().isNotEmpty) line.trim(),
  ];
  final entries = <QuickEntry>[];
  final problems = <QuickProblem>[];
  var hasCommand = false;
  var asksHelp = false;

  // The command the lines below it belong to, and whether it has had any
  // words yet.
  QuickCommand? open;
  var isWaiting = false;
  final note = <String>[];

  void close() {
    if (isWaiting) {
      problems.add((command: open, gap: QuickGap.words, text: ''));
    }
    if (note.isNotEmpty) entries.add(QuickNote(note.join('\n')));
    note.clear();
    isWaiting = false;
  }

  void take(QuickCommand command, String body) {
    isWaiting = false;
    void missing(QuickGap gap) =>
        problems.add((command: command, gap: gap, text: body));
    switch (command) {
      case QuickCommand.spend:
        final spent = parseQuickSpending(body, now, isMonthFirst: isMonthFirst);
        spent.isEmpty ? missing(QuickGap.amount) : entries.addAll(spent);
      case QuickCommand.todo || QuickCommand.habit:
        final todo = parseQuickTodo(body, now, isMonthFirst: isMonthFirst);
        if (todo == null) {
          missing(QuickGap.words);
        } else if (command == QuickCommand.habit && todo.weekdays == null) {
          entries.add(
            QuickTodo(title: todo.title, minutes: todo.minutes, weekdays: 127),
          );
        } else {
          entries.add(todo);
        }
      case QuickCommand.event:
        final event = parseQuickEvent(body, now, isMonthFirst: isMonthFirst);
        if (event == null) {
          missing(QuickGap.day);
        } else if (event.event.nextOn(now) == null) {
          missing(QuickGap.past);
        } else {
          entries.add(event);
        }
      case QuickCommand.note:
        note.add(body);
      case QuickCommand.help:
        asksHelp = true;
    }
  }

  for (final signed in lines) {
    final found = <(QuickCommand, int, int)>[
      for (final sign in _sign.allMatches(signed))
        if (_commandAt(signed, sign.end) case (final command, final end))
          (command, sign.start, end),
    ];
    if (found.isEmpty) {
      // Where everything is an entry, "@coffee 45k" is one that began with
      // a sign too many.
      final line = isCapture
          ? signed.replaceFirst(RegExp(r'^[@＠]\s*'), '')
          : signed;
      final isUnknown =
          line.isEmpty ||
          RegExp(r'^[@＠](?:\p{L}|\s*$)', unicode: true).hasMatch(line);
      if (isUnknown && open == null) {
        asksHelp = hasCommand = true;
      } else if (open == QuickCommand.note) {
        isWaiting = false;
        note.add(line);
      } else if (open case final command?) {
        take(command, line.replaceFirst(_bullet, ''));
      } else {
        final plain = lines.length > 1
            ? line.replaceFirst(RegExp(r'^(?:[-*•–·]|\[[ xX]?\])\s+'), '')
            : line;
        if (isSpendingList(plain) ||
            (isCapture &&
                isPlainSpendingList(plain, now, isMonthFirst: isMonthFirst))) {
          final spent = parseQuickSpending(
            plain,
            now,
            isMonthFirst: isMonthFirst,
          );
          if (spent.length > 1) {
            entries.addAll(spent);
            continue;
          }
        }
        final entry = parseQuickEntry(
          plain,
          now,
          isCapture: isCapture,
          isMonthFirst: isMonthFirst,
        );
        entry == null
            ? problems.add((command: null, gap: QuickGap.unread, text: line))
            : entries.add(entry);
      }
      continue;
    }
    hasCommand = true;
    // "coffee @spend 45k": what stands before the sign belongs to it.
    var before = signed.substring(0, found.first.$2).trim();
    for (final (index, (command, _, end)) in found.indexed) {
      close();
      open = command;
      final until = index + 1 < found.length
          ? found[index + 1].$2
          : signed.length;
      final after = signed
          .substring(end, until)
          .replaceFirst(_leadMarks, '')
          .trim();
      final body = [before, after].where((part) => part.isNotEmpty).join(' ');
      before = '';
      if (body.isNotEmpty || command == QuickCommand.help) {
        take(command, body);
      } else {
        isWaiting = true;
      }
    }
  }
  close();
  return QuickRead(
    entries: entries,
    problems: problems,
    hasCommand: hasCommand,
    asksHelp: asksHelp,
  );
}

/// Words that open a request about something already written down:
/// "change the coffee to 40k", "xoá cà phê 45k".
final _request = RegExp(
  r'^(?:please\s+)?(?:change|edit|update|delete|remove|undo|move|cancel|'
  r'sửa|đổi|xoá|xóa|huỷ|hủy|dời|bỏ|ändere|lösche|entferne|verschiebe|'
  r'cambia|edita|borra|elimina|mueve|change|modifie|supprime|déplace|annule|'
  r'modifica|cancella|sposta|wijzig|verwijder|verplaats|altera|apaga|remove|'
  r'измени|удали|перенеси|отмени|ändra|ta bort|flytta|変更|削除|消して|'
  r'바꿔|삭제|수정|改成|修改|删除|刪除|取消)(?![\p{L}])',
  caseSensitive: false,
  unicode: true,
);

/// Longer than any line that only writes something down.
const _talkLength = 120;

/// Whether [text] wants an answer more than it wants to be written down. A
/// companion that can answer gets such a message, unless a sign was used.
bool wantsAnswer(String text) =>
    text.length > _talkLength ||
    RegExp('[?？]').hasMatch(text) ||
    _request.hasMatch(text.trim());
