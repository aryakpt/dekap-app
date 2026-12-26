import 'package:dekap/design_system/design_system.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('label panjang mengecil, tidak terpotong', (tester) async {
    const label = 'Hari pertama haid terakhir (HPHT)';
    await tester.pumpWidget(MaterialApp(
      theme: DekapTheme.light,
      home: const MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(2)),
        child: Scaffold(
          body: SizedBox(
            width: 240,
            child: TextField(
                decoration: InputDecoration(label: FieldLabel(label))),
          ),
        ),
      ),
    ));
    final text = tester.renderObject<RenderParagraph>(find.text(label));
    expect(text.didExceedMaxLines, isFalse);
    expect(tester.getRect(find.text(label)).right, lessThanOrEqualTo(240));
  });
}
