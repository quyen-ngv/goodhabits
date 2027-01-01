import 'package:flutter/material.dart';

import '../../../domain/models/plant.dart';
import 'scene_things.dart';

/// One day's plant, as shown in the garden. A day with no good choices is
/// bare soil.
class PlantSprite extends StatelessWidget {
  const PlantSprite({super.key, required this.plant, this.size = 40});

  final DayPlant plant;
  final double size;

  @override
  Widget build(BuildContext context) =>
      ThingImage(plantThing(plant.kind, plant.steps), size: size);
}
