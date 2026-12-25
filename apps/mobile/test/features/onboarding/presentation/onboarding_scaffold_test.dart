import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/onboarding/presentation/widgets/onboarding_scaffold.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('tombol utama selebar layar dan naik di atas keyboard',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: DekapTheme.light,
      home: OnboardingScaffold(
        title: 'Judul',
        primaryLabel: 'Simpan',
        onPrimary: () {},
        children: [for (var i = 0; i < 40; i++) Text('Baris $i')],
      ),
    ));
    final button = find.byType(FilledButton);
    expect(tester.getSize(button).width, 360 - DekapSpace.s5 * 2);
    expect(tester.getBottomLeft(button).dy, 800 - DekapSpace.s4);
    expect(tester.getBottomLeft(find.byType(ListView)).dy,
        lessThanOrEqualTo(tester.getTopLeft(button).dy));

    tester.view.viewInsets = const FakeViewPadding(bottom: 900);
    await tester.pumpAndSettle();
    expect(tester.getBottomLeft(button).dy, 500 - DekapSpace.s4);
    expect(tester.getBottomLeft(find.byType(ListView)).dy,
        lessThanOrEqualTo(tester.getTopLeft(button).dy));
    expect(tester.takeException(), isNull);
  });
}
