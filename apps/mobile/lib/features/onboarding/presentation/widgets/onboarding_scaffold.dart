import 'package:flutter/material.dart';

import 'package:dekap/design_system/design_system.dart';

class OnboardingScaffold extends StatelessWidget {
  const OnboardingScaffold({
    super.key,
    required this.progress,
    required this.title,
    this.description,
    required this.children,
    required this.primaryLabel,
    required this.onPrimary,
  });

  final double progress;
  final String title;
  final String? description;
  final List<Widget> children;
  final String primaryLabel;
  final VoidCallback? onPrimary;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(DekapSpace.s1),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: DekapSpace.screenX),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: DekapSpace.s1,
              semanticsLabel: 'Kemajuan pengisian',
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(DekapSpace.screenX,
                    DekapSpace.s6, DekapSpace.screenX, DekapSpace.s6),
                children: [
                  Text(title,
                      style: DekapType.h2.copyWith(color: c.foreground)),
                  if (description != null) ...[
                    const SizedBox(height: DekapSpace.s2),
                    Text(description!,
                        style:
                            DekapType.body.copyWith(color: c.foregroundMuted)),
                  ],
                  const SizedBox(height: DekapSpace.s6),
                  ...children,
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(DekapSpace.screenX,
                  DekapSpace.s2, DekapSpace.screenX, DekapSpace.s4),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                    onPressed: onPrimary, child: Text(primaryLabel)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
