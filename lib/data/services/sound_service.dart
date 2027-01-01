import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// The small sounds of the app. Each is a file in `assets/sounds`.
enum Sfx { tap, toggle, done, success, pop, warn, next, back, crack }

/// Plays the app's small sounds: short, quiet, and never in the way of
/// music or a call that is already playing.
class SoundService {
  /// It asks for no audio focus, so whatever plays goes on. On Android it
  /// follows the media volume: as a system sound it followed the ring
  /// volume, and was silent on every phone set to vibrate. On iOS the
  /// silent switch mutes it.
  static final _context = AudioContext(
    android: const AudioContextAndroid(
      contentType: AndroidContentType.sonification,
      usageType: AndroidUsageType.game,
      audioFocus: AndroidAudioFocus.none,
    ),
    iOS: AudioContextIOS(category: AVAudioSessionCategory.ambient),
  );

  final _players = <Sfx, Future<AudioPlayer>>{};

  Future<AudioPlayer> _player(Sfx sound) async {
    final player = AudioPlayer();
    await player.setPlayerMode(PlayerMode.lowLatency);
    await player.setAudioContext(_context);
    await player.setReleaseMode(ReleaseMode.stop);
    await player.setSource(AssetSource('sounds/${sound.name}.mp3'));
    return player;
  }

  /// Gets every sound ready, so the first one is not late.
  Future<void> warmUp() async {
    for (final sound in Sfx.values) {
      try {
        await (_players[sound] ??= _player(sound));
      } on Object catch (error) {
        debugPrint('Sound ${sound.name} failed to load: $error');
        _players.remove(sound);
      }
    }
  }

  /// [rate] plays it faster and so higher: 2 is an octave up.
  Future<void> play(Sfx sound, {double volume = 0.55, double rate = 1}) async {
    try {
      final player = await (_players[sound] ??= _player(sound));
      await player.stop();
      await player.setVolume(volume);
      try {
        await player.setPlaybackRate(rate);
      } on Object catch (error) {
        // The note stays as recorded; better than no sound.
        debugPrint('Sound ${sound.name} rate failed: $error');
      }
      await player.resume();
    } on Object catch (error) {
      // A sound that fails is not worth a word to the user.
      debugPrint('Sound ${sound.name} failed: $error');
      _players.remove(sound);
    }
  }
}
