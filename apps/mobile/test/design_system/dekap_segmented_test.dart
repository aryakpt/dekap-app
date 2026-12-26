import 'package:dekap/design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<int?> pump(WidgetTester tester, double scale) async {
    int? picked;
    await tester.pumpWidget(MaterialApp(
      theme: DekapTheme.light,
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: Scaffold(
          body: Center(
            child: SizedBox(
              width: 600,
              child: DekapSegmented<int>(
                options: const {1: 'Tunggal', 2: 'Kembar 2', 3: 'Kembar 3'},
                value: 1,
                onChanged: (v) => picked = v,
              ),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('Kembar 3'));
    return picked;
  }

  testWidgets('pilihan berjajar bila teks muat', (tester) async {
    expect(await pump(tester, 1), 3);
    expect(tester.getCenter(find.text('Tunggal')).dy,
        tester.getCenter(find.text('Kembar 3')).dy);
  });

  testWidgets('pilihan bersusun dan utuh saat huruf besar', (tester) async {
    expect(await pump(tester, 2), 3);
    final first = tester.getRect(find.text('Tunggal'));
    final last = tester.getRect(find.text('Kembar 3'));
    expect(last.top, greaterThan(first.bottom));
    final box = tester.getRect(find.byType(DekapSegmented<int>));
    expect(box.contains(first.topLeft), isTrue);
    expect(box.contains(last.bottomRight), isTrue);
  });
}
