import 'pet.dart';

/// The land the companion's little world shows.
enum SceneKind {
  hills,
  rice,
  beach,
  mountains,
  city,
  lavender,
  canal,
  lighthouse,
  canyon,
  autumn,
  fuji,
  torii,
  hanok,
  jeju,

  // Where each companion is at home; named like its [CompanionKind].
  pebble,
  cat,
  bunny,
  bear,
  chick,
  puppy,
  fox,
  penguin,
  axolotl,
  cloud,
  ghost,
  drop;

  /// The lands one can choose, whoever the companion is.
  static const places = [
    hills,
    lavender,
    canal,
    lighthouse,
    canyon,
    autumn,
    fuji,
    torii,
    hanok,
    jeju,
    mountains,
    beach,
    city,
    rice,
  ];

  /// Where [companion] is at home.
  static SceneKind homeOf(CompanionKind companion) => switch (companion) {
    CompanionKind.pebble => pebble,
    CompanionKind.cat => cat,
    CompanionKind.bunny => bunny,
    CompanionKind.bear => bear,
    CompanionKind.chick => chick,
    CompanionKind.puppy => puppy,
    CompanionKind.fox => fox,
    CompanionKind.penguin => penguin,
    CompanionKind.axolotl => axolotl,
    CompanionKind.cloud => cloud,
    CompanionKind.ghost => ghost,
    CompanionKind.drop => drop,
  };

  /// Whether tufts of grass belong on its near land.
  bool get hasGrass => switch (this) {
    beach || canyon || penguin || cloud || axolotl => false,
    _ => true,
  };

  /// The land saved as [name], or null when there is no such one.
  static SceneKind? byName(String? name) => values.asNameMap()[name];
}
