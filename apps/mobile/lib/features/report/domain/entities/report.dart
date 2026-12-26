class Report {
  const Report(
      {required this.title,
      required this.period,
      required this.createdOn,
      required this.footer,
      required this.facts,
      required this.sections,
      this.note = ''});

  final String title;
  final String period;
  final String createdOn;
  final String footer;
  final List<(String, String)> facts;
  final List<ReportSection> sections;
  final String note;
}

class ReportSection {
  const ReportSection(
      {required this.title,
      required this.columns,
      required this.rows,
      this.hint = '',
      this.chart});

  final String title;
  final List<String> columns;
  final List<List<String>> rows;
  final String hint;
  final ReportChart? chart;
}

class ReportChart {
  const ReportChart({required this.unit, required this.points});

  final String unit;
  final List<(DateTime, double)> points;
}
