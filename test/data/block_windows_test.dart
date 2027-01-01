import 'package:companion/data/repositories/blocker_repository.dart';
import 'package:companion/data/services/database_service.dart';
import 'package:companion/domain/models/block_window.dart';
import 'package:companion/ui/features/blocking/view_models/intercept_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../fakes/fake_services.dart';
import '../fakes/in_memory_task_repository.dart';

void main() {
  late DatabaseService databaseService;
  late FakeBlockerService service;
  late BlockerRepository blocker;
  final night = DateTime(2026, 3, 10, 23);

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    databaseService = DatabaseService(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    service = FakeBlockerService();
    blocker = BlockerRepository(
      blockerService: service,
      databaseService: databaseService,
      preferences: await SharedPreferences.getInstance(),
      clock: () => night,
    );
  });

  tearDown(() => databaseService.close());

  test('saved hours are kept and handed to the platform', () async {
    expect(blocker.windows, hasLength(BlockWindowKind.values.length));
    expect(blocker.activeWindow, isNull);

    await blocker.setWindows([
      for (final window in blocker.windows)
        window.kind == BlockWindowKind.sleep
            ? window.copyWith(isOn: true)
            : window,
    ]);

    expect(blocker.activeWindow!.kind, BlockWindowKind.sleep);
    expect(service.windows.where((window) => window.isOn), hasLength(1));

    await blocker.forgetAll();
    expect(service.windows, isEmpty);
    expect(service.blocked, isEmpty);
  });

  test('in quiet hours waiting does not open the app', () async {
    final viewModel = InterceptViewModel(
      package: 'com.instagram.android',
      blockerRepository: blocker,
      taskRepository: InMemoryTaskRepository(),
      gardenRepository: FakeGardenRepository(),
      clock: () => night,
      emergencyLimit: 1,
      window: BlockSpan(
        kind: BlockWindowKind.sleep,
        start: DateTime(2026, 3, 10, 22, 30),
        end: DateTime(2026, 3, 11, 7),
      ),
    );
    addTearDown(viewModel.dispose);

    expect(viewModel.isShut, isTrue);
    expect(viewModel.canContinue, isFalse);
    expect(viewModel.canUseEmergency, isTrue);
  });
}
