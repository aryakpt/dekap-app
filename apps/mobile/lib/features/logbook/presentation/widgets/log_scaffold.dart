import 'package:dekap/core/widgets/emergency_call.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/logbook/presentation/widgets/log_style.dart';
import 'package:material_ui/material_ui.dart';

class LogScaffold extends StatelessWidget {
  const LogScaffold(
      {super.key,
      required this.title,
      required this.children,
      this.kind,
      this.primaryLabel,
      this.onPrimary});

  final String title;
  final List<Widget> children;
  final LogKind? kind;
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
                  color: c.background,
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
      body: SafeArea(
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
              _Header(title: title, kind: kind),
              const SizedBox(height: DekapSpace.s4),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title, required this.kind});

  final String title;
  final LogKind? kind;

  @override
  Widget build(BuildContext context) {
    final text = Semantics(
      header: true,
      child: Text(title,
          style: DekapType.h2.copyWith(color: context.dekapColors.foreground)),
    );
    if (kind == null) return text;
    return DekapBanner(
      tint: logTint(context, kind!),
      child: Row(
        children: [
          Expanded(child: text),
          const SizedBox(width: DekapSpace.s3),
          BannerArt(logArt(kind!), size: DekapSize.controlLg + DekapSpace.s4),
        ],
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
        child: SectionHeader(text),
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
