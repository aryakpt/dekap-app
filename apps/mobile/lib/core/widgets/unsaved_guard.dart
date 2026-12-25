import 'package:dekap/core/widgets/confirm_action.dart';
import 'package:material_ui/material_ui.dart';

class UnsavedGuard extends StatelessWidget {
  const UnsavedGuard({super.key, required this.dirty, required this.child});

  final bool dirty;
  final Widget child;

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: !dirty,
        onPopInvokedWithResult: (didPop, _) async {
          if (didPop) return;
          final leave = await confirmAction(context,
              title: 'Keluar tanpa menyimpan?',
              body: 'Isian yang belum disimpan akan hilang.',
              confirm: 'Keluar',
              cancel: 'Lanjut mengisi',
              destructive: true);
          if (leave && context.mounted) Navigator.of(context).pop();
        },
        child: child,
      );
}
