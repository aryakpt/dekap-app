import 'package:dekap/core/storage/storage_exception.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

class StorageErrorPage extends StatefulWidget {
  const StorageErrorPage(
      {super.key,
      required this.failure,
      required this.onRetry,
      required this.onErase});

  final StorageFailure failure;
  final Future<void> Function() onRetry;
  final Future<void> Function() onErase;

  @override
  State<StorageErrorPage> createState() => _StorageErrorPageState();
}

class _StorageErrorPageState extends State<StorageErrorPage> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    await action();
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _confirmErase() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus semua data?'),
        content: const Text(
            'Semua data Dekap di HP ini akan dihapus dan tidak bisa dikembalikan.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          FilledButton(
              style: DekapButtonStyles.destructive(context),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Hapus & mulai ulang')),
        ],
      ),
    );
    if (ok == true) await _run(widget.onErase);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DekapBackdrop(
        calm: true,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              child: EmptyState(
                icon: DekapIcons.shieldCheckFill,
                tint: context.dekapDecor.clay,
                title: 'Data belum bisa dibuka',
                message:
                    'Datamu tersimpan terenkripsi, tetapi Dekap belum bisa membukanya. '
                    'Coba lagi dulu. Kalau tetap gagal, kamu bisa mulai dari awal.\n\n'
                    'Kode: ${widget.failure.name}',
                action: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FilledButton(
                        onPressed: _busy ? null : () => _run(widget.onRetry),
                        child: const Text('Coba lagi')),
                    const SizedBox(height: DekapSpace.stackSm),
                    TextButton(
                        onPressed: _busy ? null : _confirmErase,
                        child: const Text('Hapus data dan mulai ulang')),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
