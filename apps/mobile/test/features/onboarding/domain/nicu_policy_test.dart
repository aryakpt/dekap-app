import 'package:dekap/features/onboarding/data/models/onboarding_profile_model.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/domain/usecases/nicu_policy.dart';
import 'package:flutter_test/flutter_test.dart';

final _today = DateTime(2026, 12, 25);

BabyData _data({int? weeks, List<Baby>? babies, DateTime? birth}) =>
    BabyData.of(
        birthDate: birth ?? DateTime(2026, 12, 1),
        gestationalWeeks: weeks,
        babies: babies ?? const [Baby(number: 1, weightGram: 2000)]);

void main() {
  test('PRD 6.2: ditanyakan bila < 32 minggu atau < 1.500 g', () {
    Baby? ask({int? weeks, int gram = 2000}) => babyToAskNicu(
        _data(weeks: weeks, babies: [Baby(number: 1, weightGram: gram)]),
        _today);
    expect(ask(weeks: 31), isNotNull);
    expect(ask(weeks: 32), isNull);
    expect(ask(gram: 1499), isNotNull);
    expect(ask(gram: 1500), isNull);
    expect(ask(weeks: 36, gram: 1400), isNotNull);
  });

  test('tidak ditanyakan lagi setelah dijawab atau setelah 6 bulan', () {
    for (final status in NicuStatus.values) {
      expect(
          babyToAskNicu(
              _data(weeks: 30, babies: [Baby(number: 1, nicu: status)]),
              _today),
          isNull);
    }
    expect(
        babyToAskNicu(_data(weeks: 30, birth: DateTime(2026, 6, 25)), _today),
        isNull);
    expect(
        babyToAskNicu(_data(weeks: 30, birth: DateTime(2026, 6, 26)), _today),
        isNotNull);
  });

  test('kembar ditanyakan satu per satu', () {
    final data = _data(weeks: 30, babies: const [
      Baby(number: 1, nicu: NicuStatus.home),
      Baby(number: 2),
    ]);
    expect(babyToAskNicu(data, _today)!.number, 2);
  });

  test('status tersimpan, profil lama dan nilai asing tetap terbaca', () {
    final profile = OnboardingProfile.withData(
        consent: Consent(acceptedAt: DateTime.utc(2026), analytics: false),
        data: _data(babies: const [
          Baby(number: 1, nicu: NicuStatus.inCare),
          Baby(number: 2),
        ]));
    final json = OnboardingProfileModel.toJson(profile);
    expect(OnboardingProfileModel.fromJson(json).data, profile.data);

    final babies = (json['baby']! as Map)['babies'] as List;
    expect((babies.last as Map).containsKey('nicu'), isFalse);
    (babies.first as Map)['nicu'] = 'lain';
    expect(
        OnboardingProfileModel.fromJson(json).baby!.babies.first.nicu, isNull);
  });
}
