import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

const emergencyNumber = '119';

/// Hanya membuka aplikasi telepon; pengguna tetap menekan tombol panggil.
Future<void> openEmergencyDialer(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  var opened = false;
  try {
    opened = await ref.read(openDialerProvider)(emergencyNumber);
  } on PlatformException {
    opened = false;
  }
  if (opened) return;
  messenger.showSnackBar(const SnackBar(
      content: Text('Telepon tidak bisa dibuka dari sini. Tekan '
          '$emergencyNumber langsung di aplikasi telepon.')));
}

class EmergencyCallButton extends ConsumerWidget {
  const EmergencyCallButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => FilledButton.icon(
        style: DekapButtonStyles.destructive(context),
        onPressed: () => openEmergencyDialer(context, ref),
        icon: const Icon(Icons.call_rounded, size: DekapSize.iconSm),
        label: const Text('Telepon $emergencyNumber'),
      );
}

class EmergencyCard extends ConsumerWidget {
  const EmergencyCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.dekapColors;
    return DekapSurfaceCard(
      padding: const EdgeInsets.symmetric(vertical: DekapSpace.s1),
      child: FocusRing(
          radius: DekapComponentSize.cardRadius,
          child: ListTile(
            onTap: () => openEmergencyDialer(context, ref),
            leading: Icon(Icons.call_rounded, color: c.error),
            title: const Text('Keadaan darurat? Telepon $emergencyNumber'),
            subtitle: const Text('Atau langsung ke rumah sakit terdekat'),
            trailing: const Icon(DekapIcons.caretRight),
          )),
    );
  }
}
