import 'dart:math';

import 'package:flutter/foundation.dart';

/// A small question with one right answer among [options]. It is made of
/// numbers only, so it reads the same in every language.
@immutable
class Puzzle {
  const Puzzle({
    required this.question,
    required this.options,
    required this.answer,
  });

  /// What is asked, such as `3, 6, 12, 24, ?` or `7 × 6 − 5 = ?`.
  final String question;
  final List<int> options;
  final int answer;
}

/// How hard a sum is.
enum PuzzleLevel {
  /// One-digit numbers added or taken away: 7 + 5.
  easy,

  /// Two-digit numbers added or taken away, and the times table: 34 + 28.
  medium,

  /// Rows of numbers to continue and products with a remainder.
  hard;

  /// One step down, or itself at the bottom.
  PuzzleLevel get easier => this == easy ? easy : values[index - 1];
}

/// A new puzzle of [level]. The hard ones need a waking mind; the easy
/// ones only need the eyes open.
Puzzle nextPuzzle(Random random, {PuzzleLevel level = PuzzleLevel.hard}) {
  final (question, answer, step) = switch (level) {
    PuzzleLevel.easy => _small(random),
    PuzzleLevel.medium =>
      random.nextBool() ? _twoDigit(random) : _times(random),
    PuzzleLevel.hard => switch (random.nextInt(5)) {
      0 => _steady(random),
      1 => _growing(random),
      2 => _doubling(random),
      3 => _adding(random),
      _ => _sum(random),
    },
  };
  // Wrong answers sit close to the right one, so guessing does not help.
  final options = <int>{answer};
  final nudges = [step, -step, 1, -1, 2, -2, 10, -10, step * 2, 3]
    ..shuffle(random);
  for (final nudge in nudges) {
    if (options.length == 4) break;
    final wrong = answer + nudge;
    if (nudge != 0 && wrong >= 0) options.add(wrong);
  }
  for (var extra = 4; options.length < 4; extra++) {
    options.add(answer + extra);
  }
  return Puzzle(
    question: question,
    options: options.toList()..shuffle(random),
    answer: answer,
  );
}

String _row(List<int> terms) => '${terms.join(', ')}, ?';

/// One-digit numbers: 7 + 5, 9 − 4. Never below nothing.
(String, int, int) _small(Random random) {
  final a = 1 + random.nextInt(9);
  final b = 1 + random.nextInt(9);
  if (random.nextBool()) return ('$a + $b = ?', a + b, 1);
  final (more, less) = a >= b ? (a, b) : (b, a);
  return ('$more − $less = ?', more - less, 1);
}

/// Two-digit numbers: 34 + 28, 71 − 26.
(String, int, int) _twoDigit(Random random) {
  final a = 11 + random.nextInt(79);
  final b = 11 + random.nextInt(49);
  if (random.nextBool()) return ('$a + $b = ?', a + b, 10);
  final (more, less) = a >= b ? (a, b) : (b, a);
  return ('$more − $less = ?', more - less, 10);
}

/// The times table: 7 × 6.
(String, int, int) _times(Random random) {
  final a = 2 + random.nextInt(8);
  final b = 2 + random.nextInt(8);
  return ('$a × $b = ?', a * b, a);
}

/// One round of matching pictures: which of [options] is [target]. The
/// numbers stand for pictures the screen draws, so nothing has to be read.
@immutable
class MatchRound {
  const MatchRound({required this.target, required this.options});

  /// How many different pictures there are to draw.
  static const pictures = 12;

  final int target;
  final List<int> options;
}

/// A new round with [count] pictures to choose from. Fewer is easier.
MatchRound nextMatch(Random random, {int count = 6}) {
  final all = [for (var i = 0; i < MatchRound.pictures; i++) i]
    ..shuffle(random);
  final options = all.take(count.clamp(2, MatchRound.pictures)).toList();
  return MatchRound(
    target: options[random.nextInt(options.length)],
    options: options,
  );
}

/// The same step every time: 4, 11, 18, 25.
(String, int, int) _steady(Random random) {
  final start = 2 + random.nextInt(12);
  final step = 3 + random.nextInt(7);
  final terms = [for (var i = 0; i < 4; i++) start + step * i];
  return (_row(terms), start + step * 4, step);
}

/// A step that grows by one: 3, 5, 8, 12, 17.
(String, int, int) _growing(Random random) {
  var value = 1 + random.nextInt(9);
  var step = 2 + random.nextInt(4);
  final terms = <int>[];
  for (var i = 0; i < 5; i++) {
    terms.add(value);
    value += step;
    step++;
  }
  return (_row(terms), value, step);
}

/// Times two or three: 3, 6, 12, 24.
(String, int, int) _doubling(Random random) {
  final factor = 2 + random.nextInt(2);
  var value = 1 + random.nextInt(4);
  final terms = <int>[];
  for (var i = 0; i < 4; i++) {
    terms.add(value);
    value *= factor;
  }
  return (_row(terms), value, terms.last);
}

/// Each number is the two before it added up: 2, 5, 7, 12, 19.
(String, int, int) _adding(Random random) {
  var a = 1 + random.nextInt(4);
  var b = a + 1 + random.nextInt(4);
  final terms = [a, b];
  for (var i = 0; i < 3; i++) {
    final next = a + b;
    terms.add(next);
    a = b;
    b = next;
  }
  return (_row(terms), a + b, a);
}

/// A product with something taken away or added: 7 × 6 − 5.
(String, int, int) _sum(Random random) {
  final a = 3 + random.nextInt(7);
  final b = 3 + random.nextInt(7);
  final c = 2 + random.nextInt(8);
  final adds = random.nextBool();
  return (
    '$a × $b ${adds ? '+' : '−'} $c = ?',
    adds ? a * b + c : a * b - c,
    a,
  );
}
