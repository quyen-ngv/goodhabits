import 'dart:io';

import 'package:companion/data/repositories/wallet_repository.dart';
import 'package:companion/data/services/database_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late DatabaseService databaseService;
  late Directory folder;
  late SqliteWalletRepository wallet;
  late File photo;

  setUpAll(sqfliteFfiInit);

  setUp(() {
    databaseService = DatabaseService(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    folder = Directory.systemTemp.createTempSync('wallet_test');
    photo = File('${folder.path}/taken.jpg')..writeAsBytesSync([1, 2, 3]);
    wallet = SqliteWalletRepository(
      databaseService: databaseService,
      directory: () async => '${folder.path}/wallet',
    );
  });

  tearDown(() async {
    await databaseService.close();
    folder.deleteSync(recursive: true);
  });

  test('keeps its own copy of the photo, newest first', () async {
    await wallet.add(sourcePath: photo.path, title: 'ID front');
    final back = await wallet.add(sourcePath: photo.path, title: 'ID back');
    photo.deleteSync();

    final items = await wallet.all();

    expect([for (final item in items) item.title], ['ID back', 'ID front']);
    expect(items.first.path, back.path);
    expect(File(items.first.path).readAsBytesSync(), [1, 2, 3]);
    expect(items.first.path, isNot(items.last.path));
  });

  test('renames a photo', () async {
    final item = await wallet.add(sourcePath: photo.path, title: 'card');

    await wallet.rename(item.id, 'Driving licence');

    expect((await wallet.all()).single.title, 'Driving licence');
  });

  test('deleting removes the row and the file', () async {
    final item = await wallet.add(sourcePath: photo.path, title: 'card');

    await wallet.delete(item.id);

    expect(await wallet.all(), isEmpty);
    expect(File(item.path).existsSync(), isFalse);
  });
}
