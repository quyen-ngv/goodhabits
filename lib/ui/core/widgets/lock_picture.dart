import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../../data/repositories/lock_screen_repository.dart';
import '../../../domain/models/lock_screen.dart';
import '../../../domain/models/pet.dart';
import '../../../domain/models/plant.dart';
import '../../../l10n/app_localizations.dart';
import 'companion_picture.dart';
import 'day_scene.dart';

/// Where the companion stands on the picture, as parts of its width and
/// height. The platform code and the preview put it there as well.
const lockCompanionBox = Rect.fromLTRB(0.2, 0.745, 0.8, 0.925);

/// Draws the layers of the picture for the lock screen. The system's date
/// and clock are above it, its two buttons in the lower corners; nothing of
/// ours is there.
class LockPicturePainter implements LockPainter {
  const LockPicturePainter({required this.l10n});

  final AppLocalizations Function() l10n;

  /// More than this is not seen on a phone, and slow to keep.
  static const _maxWidth = 1440.0;

  @override
  ({int width, int height}) get size {
    final screen = PlatformDispatcher.instance.displays.first.size;
    final width = math.min(screen.width, screen.height);
    final height = math.max(screen.width, screen.height);
    final scale = width > _maxWidth ? _maxWidth / width : 1.0;
    return (width: (width * scale).round(), height: (height * scale).round());
  }

  @override
  Future<Map<String, Uint8List>> backs(SceneKind kind, {String? only}) async {
    final (:width, :height) = size;
    // A soft painting under everything else: two thirds of the pixels are
    // enough.
    final scale = math.min(1.0, 720 / width);
    return {
      for (final phase in DayPhase.values)
        if (only == null || phase.name == only)
          phase.name: await renderLockBack(
            phase,
            kind,
            width: (width * scale).round(),
            height: (height * scale).round(),
          ),
    };
  }

  @override
  Future<Map<String, Uint8List>> companions(
    PetLook look, {
    String? only,
  }) async => {
    for (final phase in DayPhase.values)
      if (only == null || phase.name == only)
        phase.name: await renderCompanionPng(
          look,
          DayPlant(day: DateTime(2000), steps: 0),
          size: 480,
          phase: phase,
        ),
  };

  @override
  Future<Uint8List> words(LockContent content) async {
    final (:width, :height) = size;
    final icons = <ui.Image?>[
      for (final app in content.apps) await _decoded(app.icon),
    ];
    final recorder = ui.PictureRecorder();
    paintLockWords(
      Canvas(recorder),
      Size(width.toDouble(), height.toDouble()),
      content,
      l10n: l10n(),
      icons: icons,
    );
    for (final icon in icons) {
      icon?.dispose();
    }
    return _png(recorder, width, height);
  }

  static Future<ui.Image?> _decoded(Uint8List? bytes) async {
    if (bytes == null || bytes.isEmpty) return null;
    try {
      final codec = await ui.instantiateImageCodec(bytes, targetWidth: 128);
      final image = (await codec.getNextFrame()).image;
      codec.dispose();
      return image;
    } on Exception catch (error) {
      debugPrint('An app icon could not be read: $error');
      return null;
    }
  }
}

Future<Uint8List> _png(ui.PictureRecorder recorder, int width, int height) =>
    pngOf(recorder.endRecording(), width, height);

/// The scenery of [kind] at [phase] for a tall screen: the sky fills it and
/// the land lies at its foot, darkened a little where words go.
Future<Uint8List> renderLockBack(
  DayPhase phase,
  SceneKind kind, {
  required int width,
  required int height,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final all = Offset.zero & Size(width.toDouble(), height.toDouble());
  await paintTallScene(canvas, all.size, phase, kind);
  // A deeper tone of the sky itself; a plain dark one would make it grey.
  final (shade, depth) = switch (phase) {
    DayPhase.morning => (const Color(0xFF2C6BB8), 0.46),
    DayPhase.day => (const Color(0xFF1F64B4), 0.40),
    DayPhase.evening => (const Color(0xFF55307F), 0.30),
    DayPhase.night => (const Color(0xFF14264A), 0.08),
  };
  canvas.drawRect(
    all,
    Paint()
      ..shader = ui.Gradient.linear(
        all.topCenter,
        all.bottomCenter,
        [
          shade.withValues(alpha: depth * 0.3),
          shade.withValues(alpha: depth * 0.3),
          shade.withValues(alpha: depth),
          shade.withValues(alpha: depth),
          shade.withValues(alpha: 0),
        ],
        const [0, 0.22, 0.36, 0.66, 0.84],
      ),
  );
  return _png(recorder, width, height);
}

/// Writes [content] on a clear picture: the to-dos, the week and the apps
/// kept shut. [icons] belong to the apps of [content].
void paintLockWords(
  Canvas canvas,
  Size size,
  LockContent content, {
  required AppLocalizations l10n,
  List<ui.Image?> icons = const [],
}) {
  // On a wide screen the words stay a column in the middle.
  final wide = math.min(size.width, size.height * 0.52);
  final u = wide / 390;
  final left = (size.width - wide) / 2 + 20 * u;
  final right = size.width - left;
  final pen = _Pen(canvas, u);
  var y = size.height * 0.335;

  const rings = [
    Color(0xFF7FE0B0),
    Color(0xFFFFE07A),
    Color(0xFF8FB8FF),
    Color(0xFFFF9FB8),
  ];
  const rowTall = 30.0;
  if (content.todos.isEmpty) {
    pen.write(
      l10n.lockNothing,
      Rect.fromLTRB(left, y, right, y + rowTall * u),
      fontSize: 16,
      weight: FontWeight.w800,
    );
    y += rowTall * u;
  }
  for (final (index, todo) in content.todos.indexed) {
    final middle = y + rowTall * u / 2;
    canvas.drawCircle(
      Offset(left + 6 * u, middle),
      5.5 * u,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8 * u
        ..color = rings[index % rings.length],
    );
    var end = right;
    if (todo.time case final time?) {
      end -=
          pen.write(
            time,
            Rect.fromLTRB(left, y, right, y + rowTall * u),
            fontSize: 14,
            weight: FontWeight.w600,
            align: TextAlign.right,
          ) +
          10 * u;
    }
    pen.write(
      todo.title,
      Rect.fromLTRB(left + 20 * u, y, end, y + rowTall * u),
      fontSize: 16,
      weight: FontWeight.w800,
    );
    y += rowTall * u;
  }
  if (content.more > 0) {
    pen.write(
      '+${content.more}',
      Rect.fromLTRB(left + 20 * u, y - 3 * u, right, y + 15 * u),
      fontSize: 13,
      weight: FontWeight.w700,
    );
    y += 15 * u;
  }

  y = _paintWeek(pen, content, l10n.localeName, left, right, y + 10 * u);
  if (content.apps.isNotEmpty || content.hiddenApps > 0) {
    _paintApps(pen, content, l10n, icons, left, right, y + 10 * u);
  }
}

/// The week as seven columns; today's is lifted out. Returns where it ends.
double _paintWeek(
  _Pen pen,
  LockContent content,
  String language,
  double left,
  double right,
  double top,
) {
  final u = pen.u;
  final gap = 3 * u;
  // A little wider than the list, as its columns are narrow.
  left -= 8 * u;
  right += 8 * u;
  final column = (right - left + gap) / content.week.length;
  final chipTall = 23 * u;
  final headTall = 36 * u;
  final weekday = DateFormat.E(language);
  var bottom = top + headTall;
  for (final (index, day) in content.week.indexed) {
    final x = left + column * index;
    final box = Rect.fromLTWH(x, top, column - gap, headTall);
    if (day.day == content.day) {
      pen.canvas.drawRRect(
        RRect.fromRectAndRadius(box, Radius.circular(9 * u)),
        Paint()..color = const Color(0x66FFFFFF),
      );
    }
    pen
      ..write(
        weekday.format(day.day),
        Rect.fromLTWH(x, top + 3 * u, column - gap, 13 * u),
        fontSize: 11,
        weight: FontWeight.w600,
        align: TextAlign.center,
      )
      ..write(
        '${day.day.day}',
        Rect.fromLTWH(x, top + 16 * u, column - gap, 18 * u),
        fontSize: 15,
        weight: FontWeight.w800,
        align: TextAlign.center,
      );
    for (final (row, chip) in day.chips.indexed) {
      final rect = Rect.fromLTWH(
        x,
        top + headTall + 2 * u + row * (chipTall + 2 * u),
        column - gap,
        chipTall,
      );
      pen.canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(4 * u)),
        Paint()
          ..color = chip.isHabit
              ? const Color(0xF2FFD3DF)
              : const Color(0xF2CFE8FB),
      );
      final inner = Rect.fromLTRB(
        rect.left + 3 * u,
        rect.top + 1.5 * u,
        rect.right - 2 * u,
        rect.bottom - 1.5 * u,
      );
      const ink = Color(0xFF26324A);
      if (chip.time case final time?) {
        pen
          ..write(
            time,
            Rect.fromLTRB(
              inner.left,
              inner.top,
              inner.right,
              inner.top + 9 * u,
            ),
            fontSize: 7,
            weight: FontWeight.w700,
            color: ink,
          )
          ..write(
            chip.title,
            Rect.fromLTRB(
              inner.left,
              inner.top + 8.5 * u,
              inner.right,
              inner.bottom,
            ),
            fontSize: 8.5,
            weight: FontWeight.w800,
            color: ink,
          );
      } else {
        pen.write(
          chip.title,
          inner,
          fontSize: 8.5,
          weight: FontWeight.w800,
          color: ink,
          maxLines: 2,
        );
      }
      bottom = math.max(bottom, rect.bottom);
    }
  }
  return bottom;
}

/// The apps kept shut, each with its icon and name under a small lock.
void _paintApps(
  _Pen pen,
  LockContent content,
  AppLocalizations l10n,
  List<ui.Image?> icons,
  double left,
  double right,
  double top,
) {
  final u = pen.u;
  final canvas = pen.canvas;
  // A busy land is right behind them.
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTRB(
        left - 8 * u,
        top - 5 * u,
        right + 8 * u,
        top + (content.apps.isEmpty ? 19 : 61) * u,
      ),
      Radius.circular(12 * u),
    ),
    Paint()..color = const Color(0x5914264A),
  );
  // Where the system hides which apps they are, there is a number only.
  final head = content.apps.isEmpty
      ? l10n.lockAppsCount(content.hiddenApps)
      : l10n.lockApps;
  final lock = TextPainter(
    text: TextSpan(
      text: String.fromCharCode(LucideIcons.lock.codePoint),
      style: TextStyle(
        fontFamily: LucideIcons.lock.fontFamily,
        package: LucideIcons.lock.fontPackage,
        fontSize: 11 * u,
        color: Colors.white,
        shadows: pen.shadows,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  lock.paint(canvas, Offset(left, top + 1.5 * u));
  lock.dispose();
  pen.write(
    head,
    Rect.fromLTRB(left + 16 * u, top, right, top + 14 * u),
    fontSize: 11.5,
    weight: FontWeight.w700,
  );
  if (content.apps.isEmpty) return;
  final places = content.apps.length + (content.hiddenApps > 0 ? 1 : 0);
  final column = (right - left) / LockContent.maxApps;
  final side = 26 * u;
  for (var place = 0; place < places; place++) {
    final x = left + column * place;
    final box = Rect.fromLTWH(
      x + (column - side) / 2,
      top + 18 * u,
      side,
      side,
    );
    final shape = RRect.fromRectAndRadius(box, Radius.circular(7 * u));
    final isRest = place >= content.apps.length;
    final icon = isRest || place >= icons.length ? null : icons[place];
    if (icon == null) {
      canvas.drawRRect(shape, Paint()..color = const Color(0x59FFFFFF));
      final name = isRest ? '' : content.apps[place].name;
      pen.write(
        isRest
            ? '+${content.hiddenApps}'
            : name.isEmpty
            ? ''
            : name.characters.first.toUpperCase(),
        box,
        fontSize: 12,
        weight: FontWeight.w800,
        align: TextAlign.center,
      );
    } else {
      canvas
        ..save()
        ..clipRRect(shape);
      paintImage(
        canvas: canvas,
        rect: box,
        image: icon,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
      );
      canvas.restore();
    }
    if (!isRest) {
      pen.write(
        content.apps[place].name,
        Rect.fromLTWH(x + 2 * u, box.bottom + 1 * u, column - 4 * u, 12 * u),
        fontSize: 8.5,
        weight: FontWeight.w700,
        align: TextAlign.center,
      );
    }
  }
}

/// Writes short lines at a size that goes with the picture, not with the
/// text size of the phone.
class _Pen {
  _Pen(this.canvas, this.u);

  final Canvas canvas;

  /// One point of a phone 390 points wide, in pixels of the picture.
  final double u;

  /// White words stay readable on a white cloud.
  late final shadows = [
    Shadow(
      color: const Color(0x8014264A),
      blurRadius: 5 * u,
      offset: Offset(0, 1 * u),
    ),
  ];

  /// Writes [text] in the middle of the height of [box] and returns how
  /// wide it is.
  double write(
    String text,
    Rect box, {
    required double fontSize,
    required FontWeight weight,
    Color color = Colors.white,
    TextAlign align = TextAlign.left,
    int maxLines = 1,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'Nunito',
          fontSize: fontSize * u,
          fontWeight: weight,
          height: 1.05,
          color: color,
          shadows: color == Colors.white ? shadows : null,
        ),
      ),
      textAlign: align,
      textDirection: TextDirection.ltr,
      maxLines: maxLines,
      ellipsis: '…',
    )..layout(minWidth: box.width, maxWidth: box.width);
    painter.paint(
      canvas,
      Offset(box.left, box.top + (box.height - painter.height) / 2),
    );
    final line = painter.computeLineMetrics().firstOrNull?.width ?? 0;
    painter.dispose();
    return line;
  }
}
