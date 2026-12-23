import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:dekap/app/routes.dart';
import 'package:dekap/design_system/design_system.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(DekapSpace.screenX, DekapSpace.s12,
              DekapSpace.screenX, DekapSpace.s4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: DekapSize.controlLg + DekapSpace.s4,
                height: DekapSize.controlLg + DekapSpace.s4,
                decoration: BoxDecoration(
                  color: c.primarySubtle,
                  borderRadius:
                      const BorderRadius.all(Radius.circular(DekapRadius.xl)),
                ),
                child: Icon(Icons.favorite_border,
                    size: DekapSize.iconLg, color: c.primary),
              ),
              const SizedBox(height: DekapSpace.s8),
              Text('Selamat datang di Dekap',
                  style: DekapType.display.copyWith(color: c.foreground)),
              const SizedBox(height: DekapSpace.s3),
              Text(
                'Mendampingi setiap langkah, sesuai waktunya.',
                style: DekapType.bodyLg.copyWith(color: c.foregroundMuted),
              ),
              const SizedBox(height: DekapSpace.s8),
              const _Point(
                  icon: Icons.event_note_outlined,
                  text:
                      'Catat program hamil, kehamilan, menyusui, dan tumbuh kembang di satu tempat.'),
              const _Point(
                  icon: Icons.child_friendly_outlined,
                  text:
                      'Pantau bayi prematur dengan usia koreksi, bukan sekadar usia kalender.'),
              const _Point(
                  icon: Icons.lock_outline,
                  text: 'Data tersimpan di perangkat ini.'),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                    onPressed: () => context.push(Routes.consent),
                    child: const Text('Mulai')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Point extends StatelessWidget {
  const _Point({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: DekapSpace.s4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: DekapSize.iconMd, color: c.secondary),
          const SizedBox(width: DekapSpace.s3),
          Expanded(
              child: Text(text,
                  style: DekapType.body.copyWith(color: c.foreground))),
        ],
      ),
    );
  }
}
