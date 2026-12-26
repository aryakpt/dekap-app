import 'package:dekap/features/logbook/domain/entities/log_entry.dart';

class ReminderSettings {
  const ReminderSettings(
      {this.supplements = const {},
      this.immunization = false,
      this.milkExpiry = false,
      this.milkTarget,
      this.showDetails = false});

  /// Semua jam disimpan sebagai menit sejak tengah malam.
  static const defaultSupplementTime = 8 * 60;
  static const defaultMilkTargetTime = 21 * 60;

  final Map<SupplementType, int> supplements;
  final bool immunization;
  final bool milkExpiry;
  final int? milkTarget;

  /// Bawaannya mati: isi notifikasi terbaca di layar kunci, dan sistem
  /// menyimpannya di luar database terenkripsi.
  final bool showDetails;

  ReminderSettings withSupplement(SupplementType type, int? time) =>
      _copy(supplements: {
        for (final MapEntry(:key, :value) in supplements.entries)
          if (key != type) key: value,
        if (time != null) type: time,
      });

  ReminderSettings withImmunization(bool on) => _copy(immunization: on);
  ReminderSettings withMilkExpiry(bool on) => _copy(milkExpiry: on);
  ReminderSettings withShowDetails(bool on) => _copy(showDetails: on);
  ReminderSettings withMilkTarget(int? time) => ReminderSettings(
      supplements: supplements,
      immunization: immunization,
      milkExpiry: milkExpiry,
      milkTarget: time,
      showDetails: showDetails);

  ReminderSettings _copy(
          {Map<SupplementType, int>? supplements,
          bool? immunization,
          bool? milkExpiry,
          bool? showDetails}) =>
      ReminderSettings(
          supplements: supplements ?? this.supplements,
          immunization: immunization ?? this.immunization,
          milkExpiry: milkExpiry ?? this.milkExpiry,
          milkTarget: milkTarget,
          showDetails: showDetails ?? this.showDetails);
}
