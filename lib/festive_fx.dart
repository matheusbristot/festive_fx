import 'dart:math';
import 'package:flutter/widgets.dart';
import 'package:flutter/scheduler.dart' show Ticker;

/// Default particle count, descent rate and horizontal drift per campaign.
enum SeasonalType {
  snow(80, .125, 13),
  hearts(23, .095, 18),
  confetti(65, .175, 15),
  bats(16, .12, 35),
  eggs(21, .103, 12),
  discounts(26, .145, 12);

  const SeasonalType(this.count, this.rate, this.drift);
  final int count;
  final double rate, drift;
}

/// Use as a bounded overlay or wrap a child. Fade positions are height fractions.
class SeasonalOverlay extends StatelessWidget {
  const SeasonalOverlay(
      {super.key,
      this.child = const SizedBox.expand(),
      this.type = SeasonalType.snow,
      this.enabled = true,
      this.paused = false,
      this.particleCount,
      this.speed = 1,
      this.scale = 1,
      this.fadeStart = .35,
      this.fadeEnd = .55})
      : assert(particleCount == null || particleCount > 0),
        assert(speed > 0 && speed < double.infinity),
        assert(scale > 0 && scale < double.infinity),
        assert(fadeStart >= 0 && fadeStart < fadeEnd && fadeEnd <= 1);
  final Widget child;
  final SeasonalType type;

  /// Removes the animation layer entirely when false.
  final bool enabled;

  /// Freezes the frame while retaining the current animation time.
  final bool paused;

  /// Defaults to the selected campaign’s particle count.
  final int? particleCount;
  final double speed, scale, fadeStart, fadeEnd;
  @override
  Widget build(BuildContext context) =>
      Stack(fit: StackFit.passthrough, children: [
        child,
        if (enabled && !MediaQuery.disableAnimationsOf(context))
          Positioned.fill(
              child: IgnorePointer(child: RepaintBoundary(child: _Layer(this))))
      ]);
}

class _Layer extends StatefulWidget {
  const _Layer(this.config);
  final SeasonalOverlay config;
  @override
  State<_Layer> createState() => _LayerState();
}

class _LayerState extends State<_Layer> with SingleTickerProviderStateMixin {
  final clock = ValueNotifier<double>(0);
  Duration previous = Duration.zero;
  late final Ticker ticker = createTicker((elapsed) {
    final delta = elapsed - previous;
    previous = elapsed;
    clock.value += delta.inMicroseconds /
        Duration.microsecondsPerSecond *
        widget.config.speed;
  });

  @override
  void initState() {
    super.initState();
    if (!widget.config.paused) ticker.start();
  }

  @override
  void didUpdateWidget(_Layer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.config.type != widget.config.type) clock.value = 0;
    if (widget.config.paused != oldWidget.config.paused) {
      previous = Duration.zero;
      if (widget.config.paused) {
        ticker.stop();
      } else {
        ticker.start();
      }
    }
  }

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _Painter(clock, widget.config));

  @override
  void dispose() {
    ticker.dispose();
    clock.dispose();
    super.dispose();
  }
}

class _Painter extends CustomPainter {
  _Painter(this.clock, this.config) : super(repaint: clock);
  final ValueNotifier<double> clock;
  final SeasonalOverlay config;
  static final egg = Path()
    ..moveTo(0, -11)
    ..cubicTo(-9, -11, -13, 11, 0, 11)
    ..cubicTo(13, 11, 9, -11, 0, -11);
  static final heart = Path()
    ..moveTo(0, 7)
    ..cubicTo(-16, -4, -4, -11, 0, -5)
    ..cubicTo(4, -11, 16, -4, 0, 7);
  static final bat = Path()
    ..moveTo(-16, -7)
    ..quadraticBezierTo(-8, -10, -2, -2)
    ..lineTo(-3, -7)
    ..lineTo(0, -4)
    ..lineTo(3, -7)
    ..lineTo(2, -2)
    ..quadraticBezierTo(8, -10, 16, -7)
    ..lineTo(12, 3)
    ..quadraticBezierTo(7, 0, 0, 7)
    ..quadraticBezierTo(-7, 0, -12, 3)
    ..close();
  static final tag = Path()
    ..moveTo(-12, -8)
    ..lineTo(5, -8)
    ..lineTo(13, 0)
    ..lineTo(5, 8)
    ..lineTo(-12, 8)
    ..close();
  static const colors = [
    0xffffdc80,
    0xffa9dcff,
    0xffff8fa8,
    0xffc6a5ff,
    0xff72eac1
  ];
  final brush = Paint();
  double fade(double y) {
    final f = ((y - config.fadeStart) / (config.fadeEnd - config.fadeStart))
        .clamp(0.0, 1.0);
    return 1 - f * f * (3 - 2 * f);
  }

  @override
  void paint(Canvas c, Size size) {
    if (size.isEmpty) return;
    final type = config.type,
        t = clock.value,
        h = size.height * config.fadeEnd,
        n = config.particleCount ?? type.count;
    c.save();
    c.clipRect(Rect.fromLTWH(0, 0, size.width, h));
    if (type == SeasonalType.confetti) {
      final bursts = min(5, (n / 28).ceil());
      for (int j = 0; j < bursts; j++) {
        final age = t * .44 + j / bursts, u = age % 1, a = age.floor();
        final center = Offset(size.width * (.5 + .34 * sin(a * 3.7 + j * 2.8)),
            h * (.4 + .22 * cos(a * 1.9 + j * 4.5)) + 30 * u * u);
        for (int k = 0; k < 24; k++) {
          final dir = Offset.fromDirection(k * pi / 12);
          final p = center +
              dir *
                  ((1 - pow(1 - u, 3)) *
                      55 *
                      config.scale *
                      (.8 + .2 * sin(j + k * 7)));
          brush.color = Color(colors[(a + j) % 5]).withAlpha(
              (220 * sin(pi * u) * fade(p.dy / size.height)).round());
          c.drawLine(p, p - dir * 5, brush..strokeWidth = 1.4);
        }
      }
    }
    for (int i = 0; i < n; i++) {
      final s = (.55 + i * .732 % .85) * config.scale,
          phase = i * 2.4,
          v = .65 + i * .413 % .75;
      final u = (i * .371 + t * type.rate * v) % 1;
      var y = u * (h + 23 * s) - 23 * s;
      var x = (i * .618034 % 1) * size.width +
          sin(t * (.6 + i * .317 % 1) + phase) * type.drift;
      if (type == SeasonalType.bats) {
        x = (x + t * 22 * v) % (size.width + 60) - 30;
        y += sin(t * 2.1 + phase) * 8 * (1 - u);
      }
      final alpha =
          ((.43 + i * .193 % .5) * 255 * fade(y / size.height)).round();
      if (alpha == 0) continue;
      Paint ink(int rgb) => brush..color = Color(rgb).withAlpha(alpha);
      c.save();
      c.translate(x, y);
      c.scale(s);
      final wave = sin(t * 1.6 + phase);
      switch (type) {
        case SeasonalType.snow:
          c.drawCircle(Offset.zero, 2.6, ink(0xffffffff));
        case SeasonalType.hearts:
          c.rotate(wave * .32);
          c.scale(1 + .09 * sin(t * 3.8 + phase));
          c.drawPath(
              heart, ink(const [0xffffb6c8, 0xffff739c, 0xfffff0f4][i % 3]));
        case SeasonalType.confetti:
          c.rotate(t * 2 + phase);
          c.scale(cos(t * 3 + phase), 1);
          c.drawRect(const Rect.fromLTWH(-2, -5, 4, 10), ink(colors[i % 5]));
        case SeasonalType.bats:
          if (i % 3 == 0) {
            c.drawCircle(Offset.zero, 2 + wave, ink(0xffffc56f));
          } else {
            c.rotate(.22 * wave);
            c.scale(1, .75 + .35 * sin(t * 9 + phase));
            c.drawPath(bat, ink(0xff130e21));
            for (final x in const [-1.4, 1.4]) {
              c.drawCircle(Offset(x, -2), .7, ink(0xffffb35e));
            }
          }
        case SeasonalType.eggs:
          c.rotate(wave * .55);
          c.drawPath(egg, ink(colors[i % 5]));
          c.clipPath(egg);
          for (double z = -6; z <= 6; z += 6) {
            if (i.isEven) {
              c.drawLine(Offset(-9, z), Offset(9, z),
                  ink(0xffffffff)..strokeWidth = 2);
            } else {
              for (double q = -6; q <= 6; q += 6) {
                c.drawCircle(Offset(q, z), 1.4, ink(0xffffffff));
              }
            }
          }
        case SeasonalType.discounts:
          c.rotate(.6 * wave);
          if (i.isEven) {
            c.drawPath(tag, ink(0xffd2ff46));
            c.drawCircle(const Offset(8, 0), 1.5, ink(0xff20252a));
            c.translate(-3, 0);
            c.scale(.75);
          }
          final p = ink(i.isEven ? 0xff20252a : 0xffe2ff8a)..strokeWidth = 2;
          c.drawLine(const Offset(-4, 6), const Offset(4, -6), p);
          for (final d in const [-1.0, 1.0]) {
            c.drawCircle(Offset(4 * d, 3 * d), 2, p);
          }
      }
      c.restore();
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_Painter old) =>
      old.config != config || old.clock != clock;
}
