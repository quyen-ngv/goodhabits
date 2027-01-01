import 'dart:convert';
import 'dart:io';

import 'package:companion/config/app_info.dart';
import 'package:companion/data/repositories/note_repository.dart';
import 'package:companion/data/repositories/user_data_repository.dart';
import 'package:companion/data/services/database_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  late DatabaseService databaseService;
  late SqliteNoteRepository notes;
  late UserDataRepository userData;
  late Directory folder;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'companion_name': 'Momo'});
    databaseService = DatabaseService(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    notes = SqliteNoteRepository(databaseService: databaseService);
    folder = await Directory.systemTemp.createTemp('socius-data');
    userData = UserDataRepository(
      databaseService: databaseService,
      preferences: await SharedPreferences.getInstance(),
      directory: (name) async => p.join(folder.path, name),
      clock: () => DateTime(2027, 1, 15, 10),
    );
  });

  tearDown(() async {
    await databaseService.close();
    if (folder.existsSync()) await folder.delete(recursive: true);
  });

  test('the export holds every table with its rows', () async {
    await notes.add('Buy milk');

    final data = await userData.export();

    final tables = data['tables']! as Map<String, Object?>;
    expect(tables.keys, containsAll(['notes', 'tasks', 'expenses']));
    final rows = tables['notes']! as List<Object?>;
    expect((rows.single! as Map<String, Object?>)['body'], 'Buy milk');
    expect(data['exportedAt'], '2027-01-15T10:00:00.000');
  });

  test('the file is JSON that reads back', () async {
    await notes.add('Buy milk');

    final path = await userData.exportFile();

    final read =
        jsonDecode(await File(path).readAsString()) as Map<String, Object?>;
    expect(read['app'], 'Socius');
    expect(p.basename(path), 'socius-data.json');
  });

  test('deleting removes the rows, the files and the settings', () async {
    await notes.add('Buy milk');
    final photos = Directory(p.join(folder.path, 'wallet'));
    await photos.create();
    await File(p.join(photos.path, 'bill.jpg')).writeAsString('x');

    await userData.deleteAll();

    expect(await notes.all(), isEmpty);
    expect(photos.existsSync(), isFalse);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getKeys(), isEmpty);
    // The tables are still there for the next start.
    await notes.add('Fresh');
    expect(await notes.all(), hasLength(1));
  });

  test('the version shown is the one in pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final version = RegExp(
      r'^version:\s*([0-9.]+)',
      multiLine: true,
    ).firstMatch(pubspec)!.group(1);
    expect(appVersion, version);
  });
}
