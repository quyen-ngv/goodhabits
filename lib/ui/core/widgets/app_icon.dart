import 'dart:typed_data';

import 'package:flutter/material.dart';

/// The icon of another app, as the phone itself shows it. Until it has
/// loaded, and where there is none, a tile with the first letter of
/// [label] stands in.
class AppIcon extends StatelessWidget {
  const AppIcon({
    super.key,
    required this.icon,
    required this.label,
    this.size = 40,
  });

  final Future<Uint8List?> icon;
  final String label;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final letter = label.isEmpty ? '?' : label.characters.first.toUpperCase();
    return SizedBox.square(
      dimension: size,
      child: FutureBuilder<Uint8List?>(
        future: icon,
        builder: (context, snapshot) {
          final bytes = snapshot.data;
          if (bytes != null) {
            return Image.memory(
              bytes,
              width: size,
              height: size,
              // Launcher icons are large; decoded at the size shown they
              // cost a fraction of the memory and the time.
              cacheWidth: (size * MediaQuery.devicePixelRatioOf(context))
                  .round(),
              gaplessPlayback: true,
              filterQuality: FilterQuality.medium,
              excludeFromSemantics: true,
            );
          }
          return DecoratedBox(
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(size * 0.28),
            ),
            child: Center(
              child: Text(
                letter,
                style: TextStyle(
                  fontSize: size * 0.45,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
