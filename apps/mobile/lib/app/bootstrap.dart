import 'package:dekap/app/app.dart';
import 'package:dekap/app/erasing_page.dart';
import 'package:dekap/app/splash_page.dart';
import 'package:dekap/app/storage_error_page.dart';
import 'package:dekap/core/notifications/notification_gateway.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/core/share/pdf_sharer.dart';
import 'package:dekap/core/storage/local_stores.dart';
import 'package:dekap/core/storage/storage_exception.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class Bootstrap extends StatefulWidget {
  const Bootstrap(
      {super.key,
      required this.open,
      required this.erase,
      this.notifications = const NoNotifications(),
      this.pdfSharer = const NoPdfSharer()});

  final Future<LocalStores> Function() open;
  final Future<void> Function() erase;
  final NotificationGateway notifications;
  final PdfSharer pdfSharer;

  @override
  State<Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends State<Bootstrap> {
  LocalStores? _stores;
  StorageFailure? _failure;
  bool _splashDone = false;
  bool _erasing = false;

  @override
  void initState() {
    super.initState();
    _run(widget.open);
  }

  Future<void> _run(Future<LocalStores> Function() action) async {
    LocalStores? stores;
    StorageFailure? failure;
    try {
      stores = await action();
    } on StorageException catch (e) {
      failure = e.failure;
    } catch (_) {
      failure = StorageFailure.databaseUnreadable;
    }
    if (!mounted) return;
    setState(() {
      _stores = stores;
      _failure = failure;
      _erasing = false;
    });
  }

  Future<void> _erase() async {
    if (_erasing) return;
    setState(() {
      _erasing = true;
      _stores = null;
      _failure = null;
    });
    await _run(() async {
      await widget.erase();
      return widget.open();
    });
  }

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
        duration: DekapMotion.duration(context, DekapDuration.slow),
        switchInCurve: DekapEasing.standard,
        switchOutCurve: const Threshold(0),
        child: _content(),
      );

  Widget _content() {
    final stores = _stores;
    if (_splashDone && stores != null) {
      return ProviderScope(
        key: ObjectKey(stores),
        overrides: [
          documentStoreProvider.overrideWithValue(stores.documents),
          periodStoreProvider.overrideWithValue(stores.periods),
          logStoreProvider.overrideWithValue(stores.logs),
          notificationGatewayProvider.overrideWithValue(widget.notifications),
          pdfSharerProvider.overrideWithValue(widget.pdfSharer),
          eraseAllDataProvider.overrideWithValue(_erase),
        ],
        child: const DekapApp(),
      );
    }
    final failure = _splashDone ? _failure : null;
    return MaterialApp(
      key: const ValueKey('boot'),
      debugShowCheckedModeBanner: false,
      theme: DekapTheme.light,
      darkTheme: DekapTheme.dark,
      builder: DekapStatusBar.builder,
      home: _erasing
          ? const ErasingPage()
          : failure == null
              ? SplashPage(onDone: () => setState(() => _splashDone = true))
              : StorageErrorPage(
                  failure: failure,
                  onRetry: () => _run(widget.open),
                  onErase: _erase,
                ),
    );
  }
}
