import 'package:dekap/app/app.dart';
import 'package:dekap/app/splash_page.dart';
import 'package:dekap/app/storage_error_page.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/core/storage/local_stores.dart';
import 'package:dekap/core/storage/storage_exception.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class Bootstrap extends StatefulWidget {
  const Bootstrap({super.key, required this.open, required this.erase});

  final Future<LocalStores> Function() open;
  final Future<void> Function() erase;

  @override
  State<Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends State<Bootstrap> {
  LocalStores? _stores;
  StorageFailure? _failure;
  bool _splashDone = false;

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
    });
  }

  Future<LocalStores> _eraseAndOpen() async {
    await widget.erase();
    return widget.open();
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
        key: const ValueKey('app'),
        overrides: [
          documentStoreProvider.overrideWithValue(stores.documents),
          periodStoreProvider.overrideWithValue(stores.periods),
          logStoreProvider.overrideWithValue(stores.logs),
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
      home: failure == null
          ? SplashPage(onDone: () => setState(() => _splashDone = true))
          : StorageErrorPage(
              failure: failure,
              onRetry: () => _run(widget.open),
              onErase: () => _run(_eraseAndOpen),
            ),
    );
  }
}
