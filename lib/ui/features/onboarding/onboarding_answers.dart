import '../../../domain/models/pet.dart';

/// What the user may want more time for.
enum OnboardingArea { sleep, move, learn, focus, people, rest }

/// The companion that fits what matters to the user. [areas] is in the order
/// they were picked: the first one that came to mind decides.
CompanionKind suggestCompanion(Iterable<OnboardingArea> areas) =>
    switch (areas.firstOrNull) {
      null => CompanionKind.pebble,
      OnboardingArea.sleep => CompanionKind.bear,
      OnboardingArea.move => CompanionKind.puppy,
      OnboardingArea.learn => CompanionKind.fox,
      OnboardingArea.focus => CompanionKind.cat,
      OnboardingArea.people => CompanionKind.penguin,
      OnboardingArea.rest => CompanionKind.cloud,
    };

/// A name to start from, the same in every language.
String suggestedName(CompanionKind kind) => switch (kind) {
  CompanionKind.pebble => 'Momo',
  CompanionKind.cat => 'Miso',
  CompanionKind.bunny => 'Mochi',
  CompanionKind.bear => 'Bumi',
  CompanionKind.chick => 'Pip',
  CompanionKind.puppy => 'Niko',
  CompanionKind.fox => 'Lumi',
  CompanionKind.penguin => 'Nino',
  CompanionKind.axolotl => 'Yumi',
  CompanionKind.cloud => 'Nori',
  CompanionKind.ghost => 'Boo',
  CompanionKind.drop => 'Mizu',
};

/// How many whole days of 24 hours [hoursADay] adds up to in a year, rounded.
int daysAYear(int hoursADay) => (hoursADay * 365 / 24).round();
