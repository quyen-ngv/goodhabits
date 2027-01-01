import 'package:flutter/material.dart';

import '../../../domain/models/pet.dart';
import 'scene_things.dart';

/// A little home, standing on the bottom of a square of [size].
class HomeSprite extends StatelessWidget {
  const HomeSprite({super.key, required this.kind, this.size = 96});

  final HomeKind kind;
  final double size;

  @override
  Widget build(BuildContext context) => ThingImage(homeThing(kind), size: size);
}
