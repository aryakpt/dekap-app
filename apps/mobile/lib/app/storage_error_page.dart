import 'package:dekap/core/storage/storage_exception.dart';
import 'package:dekap/core/widgets/confirm_action.dart';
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
    final ok = await confirmAction(
      context,
      title: 'Hapus semua data?',
      body: 'Semua data Dekap di HP ini akan dihapus dan tidak bisa '
          'dikembalikan.',
      confirm: 'Hapus & mulai ulang',
      destructive: true,
    );
    if (ok) await _run(widget.onErase);
  }

  @override
  Widget build(BuildContext context) {
    final eraseFailed = widget.failure == StorageFailure.eraseFailed;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: EmptyState(
              icon: DekapIcons.shieldCheckFill,
              tint: context.dekapDecor.coral,
              title: eraseFailed
                  ? 'Data belum terhapus semua'
                  : 'Data belum bisa dibuka',
              message: eraseFailed
                  ? 'Sebagian datamu mungkin masih ada di HP ini. Coba hapus '
                      'lagi. Kalau tetap gagal, tutup Dekap, buka lagi, lalu '
                      'ulangi.\n\n'
                      'Kode: ${widget.failure.name}'
                  : 'Datamu tersimpan terenkripsi, tetapi Dekap belum bisa membukanya. '
                      'Coba lagi dulu. Kalau tetap gagal, kamu bisa mulai dari awal.\n\n'
                      'Kode: ${widget.failure.name}',
              action: eraseFailed
                  ? FilledButton(
                      style: DekapButtonStyles.destructive(context),
                      onPressed: _busy ? null : () => _run(widget.onErase),
                      child: const Text('Coba hapus lagi'))
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FilledButton(
                            onPressed:
                                _busy ? null : () => _run(widget.onRetry),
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
    );
  }
}
