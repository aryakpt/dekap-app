import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';

class Appointment {
  const Appointment(
      {required this.id,
      required this.createdAt,
      required this.phase,
      required this.at,
      required this.title,
      this.place = '',
      this.baby,
      this.remind = true});

  static const maxTitleLength = 60;
  static const maxPlaceLength = 80;

  final String id;
  final DateTime createdAt;
  final Phase phase;

  /// Jam setempat, jadi tetap sama saat zona waktu HP berubah.
  final DateTime at;
  final String title;
  final String place;

  /// Null untuk jadwal ibu.
  final int? baby;
  final bool remind;
}
