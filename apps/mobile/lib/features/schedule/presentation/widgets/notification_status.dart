import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/schedule/presentation/providers/schedule_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Hanya tampil bila ada pengingat yang tidak akan sampai.
class NotificationStatus extends ConsumerWidget {
  const NotificationStatus({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(notificationPlanProvider).isEmpty) {
      return const SizedBox.shrink();
    }
    final blocked =
        ref.watch(notificationsAllowedProvider).valueOrNull == false;
    final failed = ref.watch(reminderSyncProvider);
    if (!blocked && !failed) return const SizedBox.shrink();
    final c = context.dekapColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: DekapSpace.s4),
      child: DekapSurfaceCard(
        elevated: false,
        color: context.dekapDecor.butter.background,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
                blocked
                    ? 'Notifikasi Dekap belum diizinkan, jadi pengingat tidak '
                        'akan muncul.'
                    : 'Pengingat belum terpasang di HP ini.',
                style: DekapType.label.copyWith(color: c.foreground)),
            const SizedBox(height: DekapSpace.s3),
            OutlinedButton(
              onPressed: blocked
                  ? ref.read(notificationGatewayProvider).openSettings
                  : ref.read(reminderSyncProvider.notifier).refresh,
              child: Text(blocked ? 'Buka pengaturan' : 'Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }
}
