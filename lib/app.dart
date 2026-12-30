import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'data/repositories/blocker_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'l10n/app_localizations.dart';
import 'routing/router.dart';
import 'routing/routes.dart';
import 'ui/core/theme/app_theme.dart';
import 'ui/features/home/view_models/home_view_model.dart';
import 'ui/features/settings/view_models/settings_view_model.dart';

class CompanionApp extends StatefulWidget {
  const CompanionApp({super.key});

  @override
  State<CompanionApp> createState() => _CompanionAppState();
}

class _CompanionAppState extends State<CompanionApp> {
  late final GoRouter _router;
  late final AppLifecycleListener _lifecycle;
  StreamSubscription<String>? _intercepts;
  int _interceptCount = 0;

  @override
  void initState() {
    super.initState();
    _router = createRouter(context.read<SettingsRepository>());
    final blocker = context.read<BlockerRepository>();
    _intercepts = blocker.intercepts.listen(_showIntercept);
    blocker.consumePendingIntercept().then((package) {
      if (package != null) _showIntercept(package);
    });
    // Coming back to the app may be a new day or follow a choice made on the
    // interception screen, so today's list is refreshed.
    final home = context.read<HomeViewModel>();
    _lifecycle = AppLifecycleListener(onResume: home.load);
  }

  void _showIntercept(String package) {
    if (!mounted) return;
    _router.go(Routes.intercept(package), extra: ++_interceptCount);
  }

  @override
  void dispose() {
    _intercepts?.cancel();
    _lifecycle.dispose();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      locale: context.watch<SettingsViewModel>().locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: _router,
    );
  }
}
