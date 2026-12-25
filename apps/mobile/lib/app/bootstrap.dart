import 'package:dekap/app/app.dart';
import 'package:dekap/app/storage_error_page.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/core/storage/document_store.dart';
import 'package:dekap/core/storage/storage_exception.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class Bootstrap extends StatefulWidget {
  const Bootstrap({super.key, required this.open, required this.erase});

  final Future<DocumentStore> Function() open;
  final Future<void> Function() erase;

  @override
  State<Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends State<Bootstrap> {
  DocumentStore? _store;
  StorageFailure? _failure;

  @override
  void initState() {
    super.initState();
    _run(widget.open);
  }

  Future<void> _run(Future<DocumentStore> Function() action) async {
    DocumentStore? store;
    StorageFailure? failure;
    try {
      store = await action();
    } on StorageException catch (e) {
      failure = e.failure;
    } catch (_) {
      failure = StorageFailure.databaseUnreadable;
    }
    if (!mounted) return;
    setState(() {
      _store = store;
      _failure = failure;
    });
  }

  Future<DocumentStore> _eraseAndOpen() async {
    await widget.erase();
    return widget.open();
  }

  @override
  Widget build(BuildContext context) {
    final store = _store;
    if (store != null) {
      return ProviderScope(
        overrides: [documentStoreProvider.overrideWithValue(store)],
        child: const DekapApp(),
      );
    }
    final failure = _failure;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: DekapTheme.light,
      darkTheme: DekapTheme.dark,
      home: failure == null
          ? const Scaffold(body: DekapBackdrop(child: SizedBox.expand()))
          : StorageErrorPage(
              failure: failure,
              onRetry: () => _run(widget.open),
              onErase: () => _run(_eraseAndOpen),
            ),
    );
  }
}
