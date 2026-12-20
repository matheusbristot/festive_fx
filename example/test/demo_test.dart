// Keep the example SDK-only and compatible with Flutter 3.22.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:festive_fx_example/main.dart' as app;
import 'package:festive_fx/festive_fx.dart';

void main() {
  testWidgets('cycles campaigns on a narrow phone and pauses', (tester) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    app.main();
    await tester.pump();
    for (final type in SeasonalType.values) {
      final menu = tester.widget<DropdownButton<SeasonalType>>(
          find.byType(DropdownButton<SeasonalType>));
      menu.onChanged!(type);
      await tester.pump();
      expect(tester.widget<SeasonalOverlay>(find.byType(SeasonalOverlay)).type,
          type);
      expect(tester.takeException(), isNull);
    }
    await tester.tap(find.text('Pausar'));
    await tester.pumpAndSettle();
    expect(find.text('Continuar'), findsOneWidget);
    await tester.tap(find.text('Continuar'));
    await tester.pump();
    expect(find.text('Pausar'), findsOneWidget);
  });
}
