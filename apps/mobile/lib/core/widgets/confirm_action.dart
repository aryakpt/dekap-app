import 'package:dekap/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

Future<bool> confirmAction(BuildContext context,
    {required String title,
    required String body,
    required String confirm,
    String cancel = 'Batal',
    bool destructive = false}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      scrollable: true,
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(cancel)),
        FilledButton(
            style: destructive ? DekapButtonStyles.destructive(context) : null,
            onPressed: () => Navigator.pop(context, true),
            child: Text(confirm)),
      ],
    ),
  );
  return ok ?? false;
}
