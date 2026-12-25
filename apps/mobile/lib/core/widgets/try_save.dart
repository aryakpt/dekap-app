import 'package:dekap/core/storage/storage_exception.dart';
import 'package:material_ui/material_ui.dart';

Future<bool> trySave(
  BuildContext context,
  Future<void> Function() action, {
  String failureMessage = 'Data belum tersimpan.',
}) async {
  final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
  try {
    await action();
    return true;
  } on StorageException {
    messenger.showSnackBar(SnackBar(
      content: Text(
          '$failureMessage Pastikan memori HP tidak penuh, lalu coba lagi.'),
    ));
    return false;
  }
}
