import 'dart:math';
import 'package:flutter/widgets.dart';

/// Decorative effects available for [SeasonalOverlay].
enum SeasonalEffect { snow, confetti, hearts, bats }

/// Paints a looping effect above a bounded child. Honors reduced motion.
class SeasonalOverlay extends StatelessWidget {
  const SeasonalOverlay(
      {super.key,
      required this.child,
      this.effect = SeasonalEffect.snow,
      this.enabled = true});
  final Widget child;
  final SeasonalEffect effect;
  final bool enabled;

  @override
  Widget build(BuildContext context) =>
      Stack(fit: StackFit.passthrough, children: [
        child,
        if (enabled && !MediaQuery.disableAnimationsOf(context))
          Positioned.fill(
              child:
                  IgnorePointer(child: RepaintBoundary(child: _Layer(effect)))),
      ]);
}

class _Layer extends StatefulWidget {
  const _Layer(this.effect);
  final SeasonalEffect effect;
  @override
  State<_Layer> createState() => _LayerState();
}

class _LayerState extends State<_Layer> with SingleTickerProviderStateMixin {
  late final clock =
      AnimationController(vsync: this, duration: const Duration(seconds: 12))
        ..repeat();
  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _Particles(clock, widget.effect));
  @override
  void dispose() {
    clock.dispose();
    super.dispose();
  }
}

class _Particles extends CustomPainter {
  _Particles(this.clock, this.effect) : super(repaint: clock);
  final Animation<double> clock;
  final SeasonalEffect effect;
  static final heart = Path()
    ..moveTo(0, 6)
    ..cubicTo(-14, -3, -4, -10, 0, -5)
    ..cubicTo(4, -10, 14, -3, 0, 6);
  static final bat = Path()
    ..moveTo(-13, -6)
    ..lineTo(-3, -2)
    ..lineTo(-2, -5)
    ..lineTo(0, -3)
    ..lineTo(2, -5)
    ..lineTo(3, -2)
    ..lineTo(13, -6)
    ..quadraticBezierTo(9, -2, 10, 3)
    ..quadraticBezierTo(4, 0, 0, 6)
    ..quadraticBezierTo(-4, 0, -10, 3)
    ..quadraticBezierTo(-9, -2, -13, -6);
  static const colors = [
    Color(0xffffbd42),
    Color(0xfffc5079),
    Color(0xff35dfbd),
    Color(0xff938aff)
  ];
  @override
  void paint(Canvas canvas, Size size) {
    final brush = Paint();
    final t = clock.value;
    canvas.clipRect(Offset.zero & size);
    for (var i = 0; i < 85; i++) {
      final phase = 2 * pi * (t + i * .618);
      final x = (i * .618034 % 1) * size.width + 14 * sin(phase);
      final y = ((i * .371 + t * (1 + i % 3)) % 1) * (size.height + 20) - 10;
      if (effect == SeasonalEffect.hearts || effect == SeasonalEffect.bats) {
        if (i >= 32) break;
        final flying = effect == SeasonalEffect.bats;
        canvas.save();
        canvas.translate(x, size.height - y);
        canvas.rotate(.35 * sin(phase * 2));
        if (flying) canvas.scale(1, .65 + .35 * sin(phase * 16));
        canvas.drawPath(
            flying ? bat : heart,
            brush
              ..color =
                  flying ? const Color(0xffac82fa) : const Color(0xfffa517c));
        canvas.restore();
      } else if (effect == SeasonalEffect.snow) {
        canvas.drawCircle(
            Offset(x, y), 1.2 + i % 3, brush..color = const Color(0xccffffff));
      } else {
        canvas.save();
        canvas.translate(x, y);
        canvas.rotate(phase * 3);
        canvas.drawRect(
            const Rect.fromLTWH(-2, -5, 4, 10), brush..color = colors[i % 4]);
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(_Particles old) =>
      old.effect != effect || old.clock != clock;
}
