/// The story of the garden around the companion's home. It is told by the
/// flowers alone: each chapter begins once that many have bloomed, and brings
/// one thing into the scene that stays.
enum GardenChapter {
  bareLand(0),
  firstFlower(1),
  butterflies(3),
  fence(7),
  lantern(14),
  blossomTree(30);

  const GardenChapter(this.blooms);

  /// Flowers it takes to get here.
  final int blooms;

  static GardenChapter of(int blooms) =>
      values.lastWhere((chapter) => blooms >= chapter.blooms);

  /// What comes after it; null at the end of the story.
  GardenChapter? get next =>
      index + 1 < values.length ? values[index + 1] : null;
}
