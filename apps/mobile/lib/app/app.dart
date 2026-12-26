import 'dart:async';

import 'package:dekap/app/routes.dart';
import 'package:dekap/features/schedule/presentation/providers/schedule_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:dekap/core/notifications/notification_gateway.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/app/router.dart';

class DekapApp extends ConsumerStatefulWidget {
  const DekapApp({super.key});

  @override
  ConsumerState<DekapApp> createState() => _DekapAppState();
}

class _DekapAppState extends ConsumerState<DekapApp> {
  late final _lifecycle = AppLifecycleListener(onResume: _onResume);
  late final StreamSubscription<void> _taps;

  @override
  void initState() {
    super.initState();
    _lifecycle;
    ref.listenManual(reminderSyncProvider, (_, __) {});
    final gateway = ref.read(notificationGatewayProvider);
    _taps = gateway.taps.listen((_) => _openSchedule());
    _openFromLaunch(gateway);
  }

  Future<void> _openFromLaunch(NotificationGateway gateway) async {
    try {
      if (await gateway.openedFromNotification() && mounted) _openSchedule();
    } catch (_) {
      // Tanpa info peluncuran, aplikasi tetap terbuka di Beranda.
    }
  }

  void _onResume() {
    ref
      ..invalidate(todayProvider)
      ..invalidate(notificationsAllowedProvider);
    ref.read(reminderSyncProvider.notifier).refresh();
  }

  /// Halaman yang sedang terbuka bisa berisi isian yang belum disimpan.
  void _openSchedule() {
    final router = ref.read(routerProvider);
    if (!router.canPop()) router.go(Routes.schedule);
  }

  @override
  void dispose() {
    _taps.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Dekap',
      debugShowCheckedModeBanner: false,
      theme: DekapTheme.light,
      darkTheme: DekapTheme.dark,
      builder: DekapStatusBar.builder,
      themeMode: ref.watch(themeModeProvider),
      routerConfig: ref.watch(routerProvider),
      locale: const Locale('id'),
      supportedLocales: const [Locale('id')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
  }
}
