import '../../../../domain/models/pet.dart';
import '../../../../l10n/app_localizations.dart';

String kindName(AppLocalizations l10n, CompanionKind kind) => switch (kind) {
  CompanionKind.pebble => l10n.petKindPebble,
  CompanionKind.cat => l10n.petKindCat,
  CompanionKind.bunny => l10n.petKindBunny,
  CompanionKind.bear => l10n.petKindBear,
  CompanionKind.chick => l10n.petKindChick,
  CompanionKind.puppy => l10n.petKindPuppy,
  CompanionKind.fox => l10n.petKindFox,
  CompanionKind.penguin => l10n.petKindPenguin,
  CompanionKind.axolotl => l10n.petKindAxolotl,
  CompanionKind.cloud => l10n.petKindCloud,
  CompanionKind.ghost => l10n.petKindGhost,
  CompanionKind.drop => l10n.petKindDrop,
};

String accessoryName(AppLocalizations l10n, Accessory accessory) =>
    switch (accessory) {
      Accessory.scarf => l10n.accScarf,
      Accessory.bowTie => l10n.accBowTie,
      Accessory.glasses => l10n.accGlasses,
      Accessory.ribbon => l10n.accRibbon,
      Accessory.crown => l10n.accCrown,
      Accessory.partyHat => l10n.accPartyHat,
      Accessory.beanie => l10n.accBeanie,
      Accessory.flowerCrown => l10n.accFlowerCrown,
      Accessory.headphones => l10n.accHeadphones,
      Accessory.bandana => l10n.accBandana,
    };

String homeName(AppLocalizations l10n, HomeKind home) => switch (home) {
  HomeKind.tent => l10n.homeTent,
  HomeKind.mushroom => l10n.homeMushroom,
  HomeKind.cabin => l10n.homeCabin,
  HomeKind.treehouse => l10n.homeTreehouse,
  HomeKind.igloo => l10n.homeIgloo,
};

String rewardName(AppLocalizations l10n, Reward reward) => switch (reward) {
  AccessoryReward() => accessoryName(l10n, reward.accessory),
  HomeReward() => homeName(l10n, reward.home),
  TreatReward() => l10n.rewardTreats(reward.count),
};

String stageName(AppLocalizations l10n, GrowthStage stage) => switch (stage) {
  GrowthStage.baby => l10n.stageBaby,
  GrowthStage.small => l10n.stageSmall,
  GrowthStage.big => l10n.stageBig,
  GrowthStage.grown => l10n.stageGrown,
};
