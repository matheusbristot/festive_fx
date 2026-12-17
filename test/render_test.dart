import 'dart:typed_data';
import 'package:festive_fx/festive_fx.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final type in SeasonalType.values) {
    testWidgets('${type.name} animates, clips and freezes', (tester) async {
      const key = ValueKey('frame');
      Widget view(bool paused) => Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
              child: SizedBox.square(
                  dimension: 200,
                  child: RepaintBoundary(
                      key: key,
                      child: SeasonalOverlay(
                          type: type, paused: paused, fadeEnd: .5)))));
      Future<Uint8List> pixels() async {
        final layer =
            tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
        return (await tester.runAsync(() async {
          final image = await layer.toImage();
          try {
            return (await image.toByteData())!.buffer.asUint8List();
          } finally {
            image.dispose();
          }
        }))!;
      }

      await tester.pumpWidget(view(false));
      final first = await pixels();
      expect(first.take(200 * 100 * 4).any((b) => b != 0), isTrue);
      expect(first.skip(200 * 100 * 4).every((b) => b == 0), isTrue);
      await tester.pump(const Duration(milliseconds: 500));
      final moved = await pixels();
      expect(moved, isNot(orderedEquals(first)));
      await tester.pumpWidget(view(true));
      await tester.pump(const Duration(seconds: 2));
      expect(await pixels(), orderedEquals(moved));
      await tester.pumpWidget(view(false));
      await tester.pump(const Duration(milliseconds: 500));
      expect(await pixels(), isNot(orderedEquals(moved)));
    });
  }
}
