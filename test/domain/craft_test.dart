import 'dart:convert';
import 'dart:math';

import 'package:companion/data/repositories/craft_repository.dart';
import 'package:companion/domain/models/craft.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('CraftShelf', () {
    test('makes every thing once before it makes one again', () {
      final random = Random(4);
      var shelf = const CraftShelf();
      for (var i = 0; i < CraftBook.things; i++) {
        shelf = shelf.started(random).finished();
      }
      expect(shelf.made, hasLength(CraftBook.things));
      expect(shelf.made.values, everyElement(1));

      shelf = shelf.started(random).finished();
      expect(shelf.made, hasLength(CraftBook.things));
      expect(shelf.made.values.where((count) => count == 2), hasLength(1));
    });

    test('a thing put down goes on from where it was', () {
      var shelf = const CraftShelf().started(Random(1));
      final thing = shelf.current;

      shelf = shelf.stopped(0.5);
      expect(shelf.carried, 0.5);
      shelf = shelf.started(Random(2));
      expect(shelf.current, thing);
      expect(shelf.progress(0), 0.5);
      expect(shelf.progress(0.5), 0.75);

      // However often it is put down, it is not finished by that.
      for (var i = 0; i < 20; i++) {
        shelf = shelf.stopped(1);
      }
      expect(shelf.carried, lessThan(1));
      expect(shelf.made, isEmpty);

      shelf = shelf.finished();
      expect(shelf.made, {thing: 1});
      expect(shelf.current, isNull);
      expect(shelf.carried, 0);
    });

    test('nothing in hand, nothing to put down or finish', () {
      const shelf = CraftShelf(made: {3: 2});
      expect(shelf.stopped(0.5).current, isNull);
      expect(shelf.finished().made, {3: 2});
    });

    test('is read back as it was written', () {
      const shelf = CraftShelf(made: {0: 1, 79: 3}, current: 12, carried: 0.4);
      final read = CraftShelf.fromJson(
        jsonDecode(jsonEncode(shelf.toJson())) as Map<String, Object?>,
      );
      expect(read.made, shelf.made);
      expect(read.current, 12);
      expect(read.carried, 0.4);
    });

    test('keeps what can be read and drops the rest', () {
      final read = CraftShelf.fromJson(const {
        'made': {'5': 2, '80': 1, 'x': 1, '6': 'two', '7': 0},
        'current': 400,
        'carried': 0.7,
      });
      expect(read.made, {5: 2});
      expect(read.current, isNull);
      expect(read.carried, 0);
      expect(
        CraftShelf.fromJson(const {'current': 1, 'carried': 9}).carried,
        lessThan(1),
      );
    });
  });

  group('CraftRepository', () {
    Future<SharedPreferences> stored([Map<String, Object> values = const {}]) {
      SharedPreferences.setMockInitialValues(values);
      return SharedPreferences.getInstance();
    }

    test('keeps the half-done thing and the finished ones', () async {
      final preferences = await stored();
      CraftRepository(preferences: preferences, random: Random(1))
        ..start()
        ..stop(0.25);

      final again = CraftRepository(preferences: preferences);
      final thing = again.shelf.current;
      expect(thing, isNotNull);
      expect(again.shelf.carried, 0.25);

      again.start();
      expect(again.finish(), thing);
      expect(again.shelf.made, {thing: 1});
      expect(again.finish(), isNull);
      expect(again.shelf.made, {thing: 1});
    });

    test('unreadable data is an empty shelf', () async {
      for (final text in ['not json', '[]', '{"made": 4, "current": "a"}']) {
        final crafts = CraftRepository(
          preferences: await stored({'craft_shelf': text}),
        );
        expect(crafts.shelf.made, isEmpty, reason: text);
        expect(crafts.shelf.current, isNull, reason: text);
      }
    });
  });
}
