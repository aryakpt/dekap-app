import 'package:dekap/core/widgets/emergency_call.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

class LogScaffold extends StatelessWidget {
  const LogScaffold(
      {super.key,
      required this.title,
      required this.children,
      this.primaryLabel,
      this.onPrimary});

  final String title;
  final List<Widget> children;
  final String? primaryLabel;
  final VoidCallback? onPrimary;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    final gutter = DekapLayout.gutter(context);
    return Scaffold(
      extendBody: true,
      bottomNavigationBar: primaryLabel == null
          ? null
          : Padding(
              padding: EdgeInsets.only(
                  bottom: MediaQuery.viewInsetsOf(context).bottom),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: context.dekapDecor.gradientBottom,
                  border: Border(top: BorderSide(color: c.border)),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                        gutter, DekapSpace.s3, gutter, DekapSpace.s3),
                    child: FilledButton(
                        onPressed: onPrimary, child: Text(primaryLabel!)),
                  ),
                ),
              ),
            ),
      body: DekapBackdrop(
        intensity: 0.6,
        calm: true,
        child: SafeArea(
          bottom: false,
          child: Builder(
            builder: (context) => ListView(
              padding: EdgeInsets.fromLTRB(gutter, DekapSpace.s2, gutter,
                  DekapSpace.s6 + MediaQuery.paddingOf(context).bottom),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Material(
                    color: c.surface,
                    shape: const CircleBorder(),
                    child: IconButton(
                      tooltip: 'Kembali',
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: Icon(Icons.arrow_back_rounded, color: c.foreground),
                    ),
                  ),
                ),
                const SizedBox(height: DekapSpace.s3),
                Text(title, style: DekapType.h1.copyWith(color: c.foreground)),
                const SizedBox(height: DekapSpace.s4),
                ...children,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class LogSectionTitle extends StatelessWidget {
  const LogSectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding:
            const EdgeInsets.only(top: DekapSpace.s8, bottom: DekapSpace.s3),
        child: Text(text,
            style:
                DekapType.h3.copyWith(color: context.dekapColors.foreground)),
      );
}

class LogSummaryCard extends StatelessWidget {
  const LogSummaryCard(
      {super.key,
      required this.title,
      required this.value,
      this.detail,
      this.progress,
      this.action});

  final String title;
  final String value;
  final String? detail;
  final double? progress;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    return DekapSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title,
              style: DekapType.bodySm.copyWith(color: c.foregroundMuted)),
          Text(value, style: DekapType.h2.copyWith(color: c.foreground)),
          if (progress != null) ...[
            const SizedBox(height: DekapSpace.s3),
            ExcludeSemantics(
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.all(Radius.circular(DekapRadius.pill)),
                child: LinearProgressIndicator(
                    value: progress!.clamp(0, 1).toDouble(),
                    minHeight: DekapSpace.s2),
              ),
            ),
          ],
          if (detail != null) ...[
            const SizedBox(height: DekapSpace.s2),
            Text(detail!,
                style: DekapType.bodySm.copyWith(color: c.foregroundMuted)),
          ],
          if (action != null) ...[
            const SizedBox(height: DekapSpace.s2),
            Align(alignment: Alignment.centerLeft, child: action),
          ],
        ],
      ),
    );
  }
}

class CareAlert extends StatelessWidget {
  const CareAlert(this.text, {super.key, this.emergency = false});

  final String text;
  final bool emergency;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(DekapSpace.insetMd),
        decoration: BoxDecoration(
          color: c.errorSubtle,
          borderRadius: const BorderRadius.all(Radius.circular(DekapRadius.md)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.local_hospital_rounded,
                    size: DekapSize.iconSm, color: c.onErrorSubtle),
                const SizedBox(width: DekapSpace.s3),
                Expanded(
                    child: Text(text,
                        style:
                            DekapType.label.copyWith(color: c.onErrorSubtle))),
              ],
            ),
            if (emergency) ...[
              const SizedBox(height: DekapSpace.s3),
              const EmergencyCallButton(),
            ],
          ],
        ),
      ),
    );
  }
}
