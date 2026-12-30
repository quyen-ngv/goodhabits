// Renders whole screens with the real fonts, to judge layout without a
// phone:
//   PREVIEW_OUT=<dir> flutter test tool/preview/render_screens.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:companion/data/repositories/settings_repository.dart';
import 'package:companion/domain/models/task.dart';
import 'package:companion/l10n/app_localizations.dart';
import 'package:companion/ui/core/theme/app_theme.dart';
import 'package:companion/ui/features/home/view_models/home_view_model.dart';
import 'package:companion/ui/features/home/views/home_screen.dart';
import 'package:companion/ui/features/settings/view_models/settings_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/fakes/fake_services.dart';
import '../../test/fakes/in_memory_task_repository.dart';

void main() {
  final out = Directory(Platform.environment['PREVIEW_OUT'] ?? 'build/preview')
    ..createSync(recursive: true);
  final fonts =
      '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';

  setUpAll(() async {
    Future<ByteData> read(String name) async =>
        ByteData.sublistView(await File('$fonts/$name').readAsBytes());
    final roboto = FontLoader('Roboto')
      ..addFont(read('roboto-regular.ttf'))
      ..addFont(read('roboto-medium.ttf'))
      ..addFont(read('roboto-bold.ttf'));
    final icons = FontLoader('MaterialIcons')
      ..addFont(read('materialicons-regular.otf'));
    await roboto.load();
    await icons.load();
  });

  Future<void> shoot(
    WidgetTester tester,
    String name, {
    required ThemeData theme,
    required int hour,
    bool withSheet = false,
  }) async {
    // This file runs under `flutter test`, though it lives outside test/.
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    final tasks = InMemoryTaskRepository();
    final garden = FakeGardenRepository(tasks: tasks)
      ..resisted = 1
      ..earlier = {'2026-03-09': 4, '2026-03-08': 2, '2026-03-06': 4};
    final viewModel = HomeViewModel(
      taskRepository: tasks,
      gardenRepository: garden,
      clock: () => DateTime(2026, 3, 10, hour),
    );
    await viewModel.add('Uống nước', TaskKind.habit, icon: 'water');
    await viewModel.add(
      'Đọc 10 phút',
      TaskKind.habit,
      icon: 'book',
      reminderMinutes: 21 * 60,
    );
    await viewModel.add('Đi bộ', TaskKind.habit, icon: 'walk');
    await viewModel.add('Gọi cho mẹ', TaskKind.todo, icon: 'call');
    await viewModel.add('Nộp báo cáo', TaskKind.todo);
    await viewModel.toggle(viewModel.items.first);

    final key = GlobalKey();
    await tester.binding.setSurfaceSize(const Size(412, 915));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: theme,
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: HomeScreen(
            viewModel: viewModel,
            settings: SettingsViewModel(
              settingsRepository: SettingsRepository(
                await SharedPreferences.getInstance(),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    if (withSheet) {
      await tester.tap(find.byIcon(Icons.arrow_upward_rounded));
      await tester.pumpAndSettle();
    }
    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File(
        '${out.path}/$name.png',
      ).writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }

  testWidgets('home light morning', (tester) async {
    await shoot(tester, 'home_light', theme: AppTheme.light, hour: 9);
  });
  testWidgets('home dark night', (tester) async {
    await shoot(tester, 'home_dark', theme: AppTheme.dark, hour: 22);
  });
  testWidgets('add sheet', (tester) async {
    await shoot(
      tester,
      'sheet_light',
      theme: AppTheme.light,
      hour: 14,
      withSheet: true,
    );
  });
}
