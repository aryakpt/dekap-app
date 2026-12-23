import 'package:flutter/material.dart';

import 'package:dekap/design_system/design_system.dart';

class DesignSystemPreview extends StatefulWidget {
  const DesignSystemPreview({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  State<DesignSystemPreview> createState() => _DesignSystemPreviewState();
}

class _DesignSystemPreviewState extends State<DesignSystemPreview> {
  int _nav = 0;
  bool _check = true;
  bool _switch = true;
  int _radio = 0;
  String _chart = 'Fenton';
  final Set<String> _chips = {'Kiri'};

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Design System Dekap'),
        actions: [
          IconButton(
            tooltip: 'Ganti tema',
            icon: Icon(
                isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
            onPressed: () => widget
                .onThemeModeChanged(isDark ? ThemeMode.light : ThemeMode.dark),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Catat',
        onPressed: () {},
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _nav,
        onDestinationSelected: (i) => setState(() => _nav = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined), label: 'Beranda'),
          NavigationDestination(
              icon: Icon(Icons.edit_note_outlined), label: 'Catat'),
          NavigationDestination(icon: Icon(Icons.show_chart), label: 'Grafik'),
          NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined), label: 'Jadwal'),
          NavigationDestination(
              icon: Icon(Icons.person_outline), label: 'Profil'),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          DekapSpace.screenX,
          DekapSpace.s4,
          DekapSpace.screenX,
          DekapSpace.s20,
        ),
        children: [
          const _Section('Warna semantic'),
          Wrap(
            spacing: DekapSpace.s2,
            runSpacing: DekapSpace.s2,
            children: [
              _Swatch('background', c.background, c.foreground),
              _Swatch('surface', c.surface, c.foreground),
              _Swatch('surface-muted', c.surfaceMuted, c.foreground),
              _Swatch('primary', c.primary, c.onPrimary),
              _Swatch('primary-subtle', c.primarySubtle, c.onPrimarySubtle),
              _Swatch('secondary', c.secondary, c.onSecondary),
              _Swatch('success', c.success, c.onSuccess),
              _Swatch('warning', c.warning, c.onWarning),
              _Swatch('error', c.error, c.onError),
              _Swatch('info', c.info, c.onInfo),
            ],
          ),
          const _Section('Tipografi'),
          ..._typeScale.entries.map(
            (e) => Padding(
              padding: const EdgeInsets.only(bottom: DekapSpace.s2),
              child: Text(e.key, style: e.value.copyWith(color: c.foreground)),
            ),
          ),
          const _Section('Button'),
          Wrap(
            spacing: DekapSpace.s2,
            runSpacing: DekapSpace.s2,
            children: [
              FilledButton(onPressed: () {}, child: const Text('Simpan')),
              OutlinedButton(onPressed: () {}, child: const Text('Batal')),
              TextButton(onPressed: () {}, child: const Text('Lewati')),
              FilledButton(
                style: DekapButtonStyles.destructive(context),
                onPressed: () {},
                child: const Text('Hapus'),
              ),
              const FilledButton(onPressed: null, child: Text('Disabled')),
              FilledButton.icon(
                onPressed: null,
                icon: SizedBox.square(
                  dimension: DekapSize.iconSm,
                  child: CircularProgressIndicator(
                      strokeWidth: DekapBorderWidth.thick, color: c.onDisabled),
                ),
                label: const Text('Menyimpan…'),
              ),
            ],
          ),
          const _Section('TextField'),
          const TextField(
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Berat badan bayi',
              hintText: 'Contoh: 1.350',
              suffixText: 'gram',
              helperText: 'Isi dalam gram, sesuai timbangan terakhir.',
            ),
          ),
          const SizedBox(height: DekapSpace.s4),
          TextField(
            controller: TextEditingController(text: '1.35'),
            decoration: InputDecoration(
              labelText: 'Berat badan bayi',
              suffixText: 'gram',
              suffixIcon: Icon(Icons.error_outline, color: c.error),
              errorText:
                  'Berat tampak tidak biasa. Periksa lagi, atau simpan bila sudah benar.',
            ),
          ),
          const SizedBox(height: DekapSpace.s4),
          const TextField(
            enabled: false,
            decoration: InputDecoration(
                labelText: 'Berat badan bayi',
                hintText: 'Contoh: 1.350',
                suffixText: 'gram'),
          ),
          const _Section('Card'),
          const _KmcCard(),
          const _Section('Badge'),
          Wrap(
            spacing: DekapSpace.s2,
            runSpacing: DekapSpace.s2,
            children: [
              _Badge('Netral', c.badgeNeutralBg, c.badgeNeutralFg),
              _Badge('Prematur', c.primarySubtle, c.onPrimarySubtle),
              _Badge('Fase 4', c.secondarySubtle, c.onSecondarySubtle),
              _Badge('Sesuai kurva', c.successSubtle, c.onSuccessSubtle),
              _Badge('Perlu dicek', c.warningSubtle, c.onWarningSubtle),
              _Badge('Terlewat', c.errorSubtle, c.onErrorSubtle),
              _Badge('Info', c.infoSubtle, c.onInfoSubtle),
            ],
          ),
          const _Section('Chip & SegmentedControl'),
          Wrap(
            spacing: DekapSpace.s2,
            children: ['Kiri', 'Kanan', 'Pumping'].map((s) {
              return FilterChip(
                label: Text(s),
                selected: _chips.contains(s),
                onSelected: (v) =>
                    setState(() => v ? _chips.add(s) : _chips.remove(s)),
              );
            }).toList(),
          ),
          const SizedBox(height: DekapSpace.s3),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'Fenton', label: Text('Fenton')),
              ButtonSegment(value: 'WHO', label: Text('WHO')),
            ],
            selected: {_chart},
            onSelectionChanged: (s) => setState(() => _chart = s.first),
          ),
          const _Section('Checkbox · Radio · Switch'),
          CheckboxListTile(
            value: _check,
            onChanged: (v) => setState(() => _check = v ?? false),
            title: const Text('Asam folat sudah diminum'),
          ),
          RadioListTile<int>(
            value: 0,
            groupValue: _radio,
            onChanged: (v) => setState(() => _radio = v ?? 0),
            title: const Text('ASI langsung'),
          ),
          RadioListTile<int>(
            value: 1,
            groupValue: _radio,
            onChanged: (v) => setState(() => _radio = v ?? 0),
            title: const Text('ASI perah'),
          ),
          SwitchListTile(
            value: _switch,
            onChanged: (v) => setState(() => _switch = v),
            title: const Text('Pengingat menyusui'),
            subtitle: const Text('Setiap 3 jam'),
          ),
          const _Section('Alert'),
          _Alert(
            icon: Icons.info_outline,
            bg: c.infoSubtle,
            fg: c.onInfoSubtle,
            title: 'Perkiraan, bukan diagnosis',
            body:
                'Grafik membantu memantau. Diskusikan hasilnya dengan dokter anak.',
          ),
          const SizedBox(height: DekapSpace.s2),
          _Alert(
            icon: Icons.warning_amber_outlined,
            bg: c.warningSubtle,
            fg: c.onWarningSubtle,
            title: 'Jadwal kontrol besok',
            body: 'Bawa buku KIA dan catatan berat terakhir.',
          ),
          const _Section('Feedback'),
          const LinearProgressIndicator(value: 0.69),
          const SizedBox(height: DekapSpace.s3),
          Wrap(
            spacing: DekapSpace.s2,
            children: [
              OutlinedButton(
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: const Text('Sesi KMC tersimpan'),
                      action:
                          SnackBarAction(label: 'Urungkan', onPressed: () {})),
                ),
                child: const Text('Toast'),
              ),
              OutlinedButton(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Hapus catatan ini?'),
                    content: const Text(
                        'Catatan menyusui 07.10 akan dihapus dari perangkat dan cadangan.'),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Batal')),
                      FilledButton(
                        style: DekapButtonStyles.destructive(context),
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Hapus'),
                      ),
                    ],
                  ),
                ),
                child: const Text('Dialog'),
              ),
              OutlinedButton(
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  builder: (_) => const Padding(
                    padding: EdgeInsets.fromLTRB(DekapSpace.screenX, 0,
                        DekapSpace.screenX, DekapSpace.s8),
                    child: Text('Bottom sheet: pilih jenis catatan.'),
                  ),
                ),
                child: const Text('Bottom sheet'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

const _typeScale = <String, TextStyle>{
  'Display 32': DekapType.display,
  'Heading 1 · 28': DekapType.h1,
  'Heading 2 · 24': DekapType.h2,
  'Heading 3 · 20': DekapType.h3,
  'Title · 18': DekapType.title,
  'Body large · 18': DekapType.bodyLg,
  'Body · 16 untuk teks utama': DekapType.body,
  'Body strong · 16': DekapType.bodyStrong,
  'Body small · 14': DekapType.bodySm,
  'Label · 14': DekapType.label,
  'Caption · 12': DekapType.caption,
  'OVERLINE · 12': DekapType.overline,
  '1.350 g': DekapType.metricXl,
  '32+4 mgg': DekapType.metric,
};

class _Section extends StatelessWidget {
  const _Section(this.title);
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(
            top: DekapSpace.section, bottom: DekapSpace.s3),
        child: Text(title,
            style:
                DekapType.h3.copyWith(color: context.dekapColors.foreground)),
      );
}

class _Swatch extends StatelessWidget {
  const _Swatch(this.name, this.bg, this.fg);
  final String name;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) => Container(
        width: 104,
        height: 64,
        padding: const EdgeInsets.all(DekapSpace.s2),
        alignment: Alignment.bottomLeft,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: const BorderRadius.all(Radius.circular(DekapRadius.md)),
          border: Border.all(color: context.dekapColors.border),
        ),
        child: Text(name, style: DekapType.caption.copyWith(color: fg)),
      );
}

class _Badge extends StatelessWidget {
  const _Badge(this.label, this.bg, this.fg);
  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(
          horizontal: DekapComponentSize.badgePaddingX,
          vertical: DekapSpace.half,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius:
              const BorderRadius.all(Radius.circular(DekapRadius.badge)),
        ),
        child: Text(label, style: DekapType.caption.copyWith(color: fg)),
      );
}

class _KmcCard extends StatelessWidget {
  const _KmcCard();

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    return Card(
      child: InkWell(
        onTap: () {},
        child: Padding(
          padding: const EdgeInsets.all(DekapComponentSize.cardPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('KMC HARI INI',
                        style: DekapType.overline
                            .copyWith(color: c.foregroundSubtle)),
                  ),
                  Icon(Icons.favorite_border,
                      size: DekapSize.iconSm, color: c.primary),
                ],
              ),
              const SizedBox(height: DekapComponentSize.cardGap),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text('5 j 30 m',
                      style: DekapType.metric.copyWith(color: c.foreground)),
                  const SizedBox(width: DekapSpace.s2),
                  Text('dari target 8 j',
                      style:
                          DekapType.bodySm.copyWith(color: c.foregroundMuted)),
                ],
              ),
              const SizedBox(height: DekapComponentSize.cardGap),
              const LinearProgressIndicator(value: 0.69),
              const SizedBox(height: DekapComponentSize.cardGap),
              Text('Sesi terakhir 07.10 · 1 j 15 m',
                  style: DekapType.caption.copyWith(color: c.foregroundMuted)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Alert extends StatelessWidget {
  const _Alert(
      {required this.icon,
      required this.bg,
      required this.fg,
      required this.title,
      required this.body});
  final IconData icon;
  final Color bg;
  final Color fg;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(DekapSpace.insetMd),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: const BorderRadius.all(Radius.circular(DekapRadius.md)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: DekapSize.iconSm, color: fg),
            const SizedBox(width: DekapSpace.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: DekapType.label.copyWith(color: fg)),
                  const SizedBox(height: DekapSpace.s1),
                  Text(body, style: DekapType.bodySm.copyWith(color: fg)),
                ],
              ),
            ),
          ],
        ),
      );
}
