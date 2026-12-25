class CareTargets {
  const CareTargets({this.kmc, this.milkMlPerDay, this.milkMlPerKg});

  final Duration? kmc;
  final int? milkMlPerDay;
  final int? milkMlPerKg;

  int? dailyMilk({int? weightGram}) {
    if (milkMlPerDay != null) return milkMlPerDay;
    if (milkMlPerKg == null || weightGram == null) return null;
    return (milkMlPerKg! * weightGram / 1000).round();
  }
}
