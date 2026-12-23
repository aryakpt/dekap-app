import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/app/router.dart';

class DekapApp extends ConsumerWidget {
  const DekapApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Dekap',
      debugShowCheckedModeBanner: false,
      theme: DekapTheme.light,
      darkTheme: DekapTheme.dark,
      themeMode: ref.watch(themeModeProvider),
      routerConfig: ref.watch(routerProvider),
      locale: const Locale('id'),
      supportedLocales: const [Locale('id')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
  }
}
