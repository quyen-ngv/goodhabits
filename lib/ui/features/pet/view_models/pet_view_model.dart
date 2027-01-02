import 'package:flutter/foundation.dart';

import '../../../../data/repositories/cutback_repository.dart';
import '../../../../data/repositories/days_off_repository.dart';
import '../../../../data/repositories/garden_repository.dart';
import '../../../../data/repositories/journey_repository.dart';
import '../../../../data/repositories/pet_repository.dart';
import '../../../../domain/models/garden_story.dart';
import '../../../../domain/models/journey.dart';
import '../../../../domain/models/pet.dart';
import '../../../../domain/models/plant.dart';

/// The companion's look, its home, its treats and the one mission a day that
/// earns things for it.
class PetViewModel extends ChangeNotifier {
  PetViewModel({
    required PetRepository petRepository,
    required GardenRepository gardenRepository,
    JourneyRepository? journeyRepository,
    DaysOffRepository? daysOffRepository,
    CutbackRepository? cutbackRepository,
    DateTime Function() clock = DateTime.now,
  }) : _petRepository = petRepository,
       _gardenRepository = gardenRepository,
       _journeyRepository = journeyRepository,
       _daysOffRepository = daysOffRepository,
       _cutbackRepository = cutbackRepository,
       _clock = clock,
       _pet = Pet(look: petRepository.look) {
    _journeyRepository?.addListener(_onJourney);
    _cutbackRepository?.addListener(load);
  }

  final PetRepository _petRepository;
  final GardenRepository _gardenRepository;
  final JourneyRepository? _journeyRepository;
  final DaysOffRepository? _daysOffRepository;

  /// A plan begun or ended changes today's mission.
  final CutbackRepository? _cutbackRepository;
  final DateTime Function() _clock;

  Pet _pet;
  Garden? _garden;
  int _treatsGiven = 0;
  bool _isLoaded = false;

  Pet get pet => _pet;
  PetLook get look => _pet.look;

  /// What the companion's days have grown.
  Garden get garden => _garden ?? Garden(stepsByDay: const {}, today: _clock());

  /// Whether the missions have been counted yet.
  bool get isLoaded => _isLoaded;

  /// Treats given since the screen opened; each one makes the companion hop.
  int get treatsGiven => _treatsGiven;

  /// A trip may have made it grow, which shows on every screen.
  void _onJourney() {
    if (_petRepository.look != _pet.look) load();
  }

  bool _isDisposed = false;

  @override
  void dispose() {
    _isDisposed = true;
    _journeyRepository?.removeListener(_onJourney);
    _cutbackRepository?.removeListener(load);
    super.dispose();
  }

  /// The screen may close while the companion is still loading.
  @override
  void notifyListeners() {
    if (!_isDisposed) super.notifyListeners();
  }

  /// Whether the user wants the scene decorated for the time of year.
  bool get showsSeasons => _petRepository.showsSeasons;

  Future<void> setShowsSeasons(bool value) async {
    await _petRepository.setShowsSeasons(value);
    notifyListeners();
  }

  /// Whether the user is taking a few days off.
  bool get isResting => _daysOffRepository?.isResting ?? false;

  Future<void> setResting(bool value) async {
    await (value ? _daysOffRepository?.start() : _daysOffRepository?.end());
    await load();
  }

  Future<void> load() async {
    try {
      final today = _clock();
      _pet = await _petRepository.load(today);
      _garden = await _gardenRepository.load(today);
      _isLoaded = true;
    } on Exception catch (error, stackTrace) {
      debugPrint('PetViewModel failed: $error\n$stackTrace');
    }
    notifyListeners();
  }

  Future<void> choose(CompanionKind kind) async {
    await _petRepository.setKind(kind);
    await load();
  }

  /// Puts [accessory] on, or takes everything off with null. Nothing
  /// happens for one that is not earned yet.
  Future<void> wear(Accessory? accessory) async {
    if (accessory != null && !_pet.owns(accessory)) return;
    await _petRepository.setAccessory(accessory);
    await load();
  }

  Future<void> moveInto(HomeKind? home) async {
    if (home != null && !_pet.ownsHome(home)) return;
    await _petRepository.setHome(home);
    await load();
  }

  /// Gives one treat, if there is one.
  Future<void> feed() async {
    if (_pet.treats == 0) return;
    await _petRepository.feed();
    // What it eats is what it travels on.
    await _journeyRepository?.feed();
    _treatsGiven++;
    await load();
  }

  /// The stage the companion has grown to since the user last saw it
  /// grow, once; null when it has not grown.
  Future<GrowthStage?> takeNewStage() async {
    final stage = _journeyRepository?.journey.stage;
    if (stage == null) return null;
    final seen = _petRepository.seenStage;
    if (seen == stage) return null;
    await _petRepository.setSeenStage(stage);
    // The first look only notes where it stands.
    return seen != null && stage.index > seen.index ? stage : null;
  }

  /// The chapter the story of the garden has come to since the user last saw
  /// it, once; null when nothing is new.
  Future<GardenChapter?> takeNewChapter() async {
    final chapter = GardenChapter.of(_pet.stats.blooms);
    final seen = _petRepository.seenChapter;
    if (seen == chapter) return null;
    await _petRepository.setSeenChapter(chapter);
    // Who already had a garden is not told about all of it at once.
    return seen != null && chapter.index > seen.index ? chapter : null;
  }

  /// The user has seen what was earned; nothing is new any more.
  Future<void> markSeen() async {
    if (_pet.unseen == 0 && _pet.newMission == null) return;
    await _petRepository.markSeen(_pet.finished);
    await load();
  }
}
