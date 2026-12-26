import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show Color;

import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/core/utils/formatters.dart';
import 'package:dekap/design_system/design_system.dart' show DekapPalette;
import 'package:dekap/features/report/domain/entities/report.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

const _regularFont = 'assets/fonts/roboto/Roboto-Regular.ttf';
const _boldFont = 'assets/fonts/roboto/Roboto-Bold.ttf';
const _bodySize = 9.0;
const _maxPages = 5000;

/// Laporan panjang butuh beberapa detik, jadi dikerjakan di luar layar.
Future<Uint8List> renderReportInBackground(Report report) async {
  final regular = await rootBundle.load(_regularFont);
  final bold = await rootBundle.load(_boldFont);
  return Isolate.run(() => renderReport(report, regular: regular, bold: bold));
}

Future<Uint8List> renderReport(Report report,
    {required ByteData regular, required ByteData bold}) {
  final clean = _TextCleaner(regular);
  final document = pw.Document(
    title: report.title,
    creator: 'Dekap',
    theme: pw.ThemeData.withFont(
      base: pw.Font.ttf(regular),
      bold: pw.Font.ttf(bold),
    ),
  );
  document.addPage(pw.MultiPage(
    maxPages: _maxPages,
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.fromLTRB(40, 36, 40, 32),
    footer: (context) => _footer(context, report.footer),
    build: (context) => [
      pw.Text(report.title, style: _heading(20)),
      pw.SizedBox(height: 4),
      pw.Text('${report.period}. Dibuat ${report.createdOn}.', style: _muted),
      pw.SizedBox(height: 14),
      _facts(
          [for (final (label, value) in report.facts) (label, clean(value))]),
      if (report.note.isNotEmpty) ...[
        ..._title('Catatan pribadi'),
        pw.Text(clean(report.note, keepLines: true),
            style: const pw.TextStyle(fontSize: _bodySize, lineSpacing: 2),
            overflow: pw.TextOverflow.span),
      ],
      for (final section in report.sections) ...[
        ..._title(section.title, keepWith: section.chart == null ? 90 : 280),
        if (section.chart case final chart?) _chart(chart),
        _table(section, clean),
        if (section.hint.isNotEmpty)
          pw.Padding(
              padding: const pw.EdgeInsets.only(top: 4),
              child: pw.Text(section.hint, style: _muted)),
      ],
    ],
  ));
  return document.save();
}

PdfColor _color(Color c) => PdfColor.fromInt(c.toARGB32());

final _ink = _color(DekapPalette.gray900);
final _accent = _color(DekapPalette.coral600);
final _line = _color(DekapPalette.gray200);
final _headerFill = _color(DekapPalette.gray100);
final _muted = pw.TextStyle(fontSize: 8, color: _color(DekapPalette.gray600));

pw.TextStyle _heading(double size) =>
    pw.TextStyle(fontSize: size, fontWeight: pw.FontWeight.bold, color: _ink);

List<pw.Widget> _title(String text, {double keepWith = 90}) => [
      pw.NewPage(freeSpace: keepWith),
      pw.SizedBox(height: 18),
      pw.Text(text, style: _heading(12)),
      pw.SizedBox(height: 6),
    ];

pw.Widget _footer(pw.Context context, String text) => pw.Container(
      margin: const pw.EdgeInsets.only(top: 10),
      padding: const pw.EdgeInsets.only(top: 6),
      decoration:
          pw.BoxDecoration(border: pw.Border(top: pw.BorderSide(color: _line))),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(child: pw.Text(text, style: _muted)),
          pw.SizedBox(width: 12),
          pw.Text('Halaman ${context.pageNumber} dari ${context.pagesCount}',
              style: _muted),
        ],
      ),
    );

pw.Widget _facts(List<(String, String)> facts) => pw.Table(
      columnWidths: const {
        0: pw.FlexColumnWidth(2),
        1: pw.FlexColumnWidth(3),
      },
      children: [
        for (final (label, value) in facts)
          pw.TableRow(children: [
            pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 2),
                child: pw.Text(label, style: _muted.copyWith(fontSize: 9))),
            pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 2),
                child: pw.Text(value, style: _heading(_bodySize))),
          ]),
      ],
    );

pw.Widget _table(ReportSection section, _TextCleaner clean) =>
    pw.TableHelper.fromTextArray(
      headers: section.columns,
      data: [
        for (final row in section.rows) [for (final cell in row) clean(cell)]
      ],
      headerStyle: _heading(_bodySize),
      cellStyle: pw.TextStyle(fontSize: _bodySize, color: _ink),
      headerDecoration: pw.BoxDecoration(color: _headerFill),
      headerAlignment: pw.Alignment.centerLeft,
      cellAlignment: pw.Alignment.topLeft,
      cellPadding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      border: pw.TableBorder(
        bottom: pw.BorderSide(color: _line, width: .5),
        horizontalInside: pw.BorderSide(color: _line, width: .5),
      ),
      columnWidths: {
        for (final (i, name) in section.columns.indexed)
          i: pw.FlexColumnWidth(switch (name) {
            'Jam' => 1,
            'Rincian' => 9,
            'Catatan' || 'Keterangan' => 4,
            _ => 2.4,
          }),
      },
    );

pw.Widget _chart(ReportChart chart) {
  final first = chart.points.first.$1;
  final days = daysBetween(first, chart.points.last.$1);
  final values = [for (final (_, value) in chart.points) value];
  final style = _muted.copyWith(fontSize: 7);
  return pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 10),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(chart.unit, style: _muted),
        pw.SizedBox(height: 4),
        pw.SizedBox(
          height: 150,
          child: pw.Chart(
            grid: pw.CartesianGrid(
              xAxis: pw.FixedAxis<int>(
                {for (var i = 0; i <= 4; i++) days * i ~/ 4}.toList(),
                format: (v) => formatTanggalPendek(addDays(first, v.toInt())),
                textStyle: style,
                color: _line,
                marginStart: 14,
                marginEnd: 14,
              ),
              yAxis: pw.FixedAxis<int>(
                chartTicks(values),
                format: (v) => formatGram(v.toInt()).replaceAll(' g', ''),
                textStyle: style,
                color: _line,
                divisions: true,
                divisionsColor: _line,
              ),
            ),
            datasets: [
              pw.LineDataSet(
                data: [
                  for (final (at, value) in chart.points)
                    pw.PointChartValue(
                        daysBetween(first, at).toDouble(), value),
                ],
                color: _accent,
                lineWidth: 1.2,
                pointSize: 2,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

List<int> chartTicks(List<double> values) {
  final low = values.reduce(math.min);
  final high = values.reduce(math.max);
  final step = [50, 100, 200, 250, 500, 1000, 2000, 5000, 10000]
      .firstWhere((s) => (high - low) / s <= 5, orElse: () => 20000);
  final start = low ~/ step;
  final end = math.max((high / step).ceil(), start + 1);
  return [for (var i = start; i <= end; i++) i * step];
}

/// Karakter tanpa bentuk di font diganti, karena kalau dibiarkan akan hilang
/// tanpa jejak.
class _TextCleaner {
  _TextCleaner(ByteData font)
      : _known = TtfParser(font).charToGlyphIndexMap.keys.toSet();

  static const _mark = '[simbol]';
  static final _spaces = RegExp(r'\s+');
  static final _spacesInLine = RegExp(r'[^\S\n]+');

  final Set<int> _known;

  String call(String text, {bool keepLines = false}) {
    final tidy = keepLines
        ? text.replaceAll('\r', '').replaceAll(_spacesInLine, ' ')
        : text.replaceAll(_spaces, ' ');
    final buffer = StringBuffer();
    var marked = false;
    for (final rune in tidy.runes) {
      final known = rune == 0x0A || _known.contains(rune);
      if (known) {
        buffer.writeCharCode(rune);
      } else if (!marked) {
        buffer.write(_mark);
      }
      marked = !known;
    }
    return buffer.toString().trim();
  }
}
