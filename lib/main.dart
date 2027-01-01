import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'config/dependencies.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  runApp(
    MultiProvider(
      providers: appProviders(preferences),
      child: const CompanionApp(),
    ),
  );
}

/// Started by the phone, with no screen, when a line was typed into the
/// pinned notification while the app was not running (see
/// `QuickEntrySaver` in Surfaces.kt).
@pragma('vm:entry-point')
Future<void> quickEntryMain() async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  await saveTypedInBackground(await SharedPreferences.getInstance());
}
