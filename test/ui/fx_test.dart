import 'package:companion/data/services/sound_service.dart';
import 'package:companion/ui/core/fx.dart';
import 'package:flutter_test/flutter_test.dart';

class _Sounds implements SoundService {
  final played = <Sfx>[];

  @override
  Future<void> play(Sfx sound, {double rate = 1, double volume = 1}) async =>
      played.add(sound);

  @override
  Future<void> warmUp() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('touches are silent in daily use; big moments and the tour sound', () {
    final sounds = _Sounds();
    Fx.attach(sounds, isOn: () => true);
    addTearDown(() => Fx.isLively = false);

    Fx.tap();
    Fx.toggle();
    Fx.next();
    Fx.back();
    Fx.pop();
    Fx.done();
    Fx.warn();
    expect(sounds.played, isEmpty);

    Fx.success();
    expect(sounds.played, [Sfx.success]);

    Fx.isLively = true;
    Fx.tap();
    expect(sounds.played, [Sfx.success, Sfx.tap]);
  });
}
