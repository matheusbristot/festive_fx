import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:festive_fx/festive_fx.dart';

void main() {
  testWidgets('renders each campaign and stops when disabled', (tester) async {
    for (final type in SeasonalType.values) {
      await tester.pumpWidget(Directionality(
          textDirection: TextDirection.ltr,
          child: SeasonalOverlay(type: type, scale: 1.25, speed: 1.55)));
      await tester.pump(const Duration(milliseconds: 750));
      expect(tester.takeException(), isNull);
      expect(find.byType(CustomPaint), findsOneWidget);
    }
    await tester.pumpWidget(const Directionality(
        textDirection: TextDirection.ltr,
        child: SeasonalOverlay(enabled: false)));
    expect(find.byType(CustomPaint), findsNothing);
    await tester.pumpAndSettle();
  });

  testWidgets('passes taps through and stops for reduced motion',
      (tester) async {
    var taps = 0;
    Widget scene(bool reduced) => Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
            data: MediaQueryData(disableAnimations: reduced),
            child: SeasonalOverlay(
                child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => taps++,
                    child: const SizedBox.expand()))));
    await tester.pumpWidget(scene(false));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(CustomPaint), findsOneWidget);
    await tester.tapAt(const Offset(50, 50));
    expect(taps, 1);
    await tester.pumpWidget(scene(true));
    expect(find.byType(CustomPaint), findsNothing);
    await tester.pumpAndSettle();
  });
}
