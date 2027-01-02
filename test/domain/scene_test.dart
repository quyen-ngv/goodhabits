import 'package:companion/domain/models/pet.dart';
import 'package:companion/domain/models/scene.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every companion has a home of its own', () {
    final homes = {
      for (final kind in CompanionKind.values) SceneKind.homeOf(kind),
    };
    expect(homes, hasLength(CompanionKind.values.length));
    expect(homes.intersection(SceneKind.places.toSet()), isEmpty);
    // Together they are all there is.
    expect({...homes, ...SceneKind.places}, SceneKind.values.toSet());
  });

  test('a scenery saved by name is found again, an unknown one is not', () {
    expect(SceneKind.byName('hanok'), SceneKind.hanok);
    expect(SceneKind.byName('nowhere'), isNull);
    expect(SceneKind.byName(null), isNull);
  });
}
