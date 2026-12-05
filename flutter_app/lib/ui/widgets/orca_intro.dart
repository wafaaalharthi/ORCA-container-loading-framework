import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Animated ORCA whale for the welcome screen.
/// The whale body is shown first with glowing outlines where the boxes go.
/// The boxes drop in with a small bounce, two of them land in the wrong
/// place and swap (like a plan being adjusted), then all boxes keep moving
/// up and down slowly at random.
class OrcaIntro extends StatefulWidget {
  const OrcaIntro({super.key});

  @override
  State<OrcaIntro> createState() => _OrcaIntroState();
}

class _Box {
  final String image;
  final String slot;
  final Rect rect; // final place, in base units (whale is 535 x 349)
  final double start; // seconds
  final double land; // seconds when the outline turns off
  final Offset wrong; // offset of the wrong place (swapped boxes only)
  final double wrongScale;
  final double amp; // bob height
  const _Box(this.image, this.slot, this.rect, this.start, this.land,
      {this.wrong = Offset.zero, this.wrongScale = 1, required this.amp});
  bool get swapped => wrong != Offset.zero;
}

class _OrcaIntroState extends State<OrcaIntro> with SingleTickerProviderStateMixin {
  static const double baseW = 535, baseH = 349;
  static const double introSeconds = 4.6;
  static const double swapStart = 3.2, swapLength = 1.1;
  static const double slotPad = 4;

  late final AnimationController _c;
  late final List<_Box> _boxes;
  final _rand = math.Random();
  final List<double> _bob = [0, 0, 0, 0];
  final List<int> _bobMs = [1200, 1200, 1200, 1200];
  final List<Timer> _timers = [];
  bool _intro = true;

  @override
  void initState() {
    super.initState();
    const small = Rect.fromLTWH(175.5, 163, 109.5, 91);
    const big = Rect.fromLTWH(290, 62, 154.5, 145);
    const k = 0.42;
    Rect mini(double cx, double cy) =>
        Rect.fromCenter(center: Offset(cx, cy), width: small.width * k, height: small.height * k);
    final miniA = mini(184, 152), miniB = mini(140, 217);
    _boxes = [
      _Box('assets/orca_cube_small.png', 'assets/orca_slot_small.png', miniB, 1.0, 1.5, amp: 10),
      _Box('assets/orca_cube_big.png', 'assets/orca_slot_big.png', big, 1.25, 1.75, amp: 14),
      _Box('assets/orca_cube_small.png', 'assets/orca_slot_small.png', small, 1.5, 4.3,
          wrong: miniA.center - small.center, wrongScale: k, amp: 9),
      _Box('assets/orca_cube_small.png', 'assets/orca_slot_small.png', miniA, 1.75, 4.3,
          wrong: small.center - miniA.center, wrongScale: 1 / k, amp: 12),
    ];
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 4600))
      ..addListener(() => setState(() {}))
      ..addStatusListener((s) {
        if (s == AnimationStatus.completed) _startBob();
      })
      ..forward();
  }

  void _startBob() {
    setState(() => _intro = false);
    for (var i = 0; i < _boxes.length; i++) {
      _timers.add(Timer(Duration(milliseconds: _rand.nextInt(600)), () => _step(i)));
    }
  }

  void _step(int i) {
    if (!mounted) return;
    final ms = 1100 + _rand.nextInt(1300);
    setState(() {
      _bobMs[i] = ms;
      _bob[i] = -_rand.nextDouble() * _boxes[i].amp;
    });
    _timers.add(Timer(Duration(milliseconds: ms), () => _step(i)));
  }

  @override
  void dispose() {
    for (final t in _timers) {
      t.cancel();
    }
    _c.dispose();
    super.dispose();
  }

  double get _t => _c.value * introSeconds;

  static double _lerp(double a, double b, double t) => a + (b - a) * t;

  /// Vertical offset of a dropping box, p = 0..1 over 0.8 s.
  static double _dropY(double p) {
    if (p < 0.55) return -160 * (1 - math.pow(p / 0.55, 2).toDouble());
    if (p < 0.72) return -12 * Curves.easeOut.transform((p - 0.55) / 0.17);
    if (p < 0.86) return _lerp(-12, 0, (p - 0.72) / 0.14);
    if (p < 0.94) return _lerp(0, -3, (p - 0.86) / 0.08);
    return _lerp(-3, 0, ((p - 0.94) / 0.06).clamp(0, 1));
  }

  /// Offset and scale of a box at time t (seconds).
  (Offset, double, double) _boxState(_Box b, double t) {
    final p = ((t - b.start) / 0.8).clamp(0.0, 1.0);
    final opacity = t < b.start ? 0.0 : (p / 0.12).clamp(0.0, 1.0);
    if (!b.swapped) return (Offset(0, _dropY(p)), 1, opacity);
    if (t < swapStart) return (b.wrong + Offset(0, _dropY(p).clamp(-160.0, 0.0)), b.wrongScale, opacity);
    final q = ((t - swapStart) / swapLength).clamp(0.0, 1.0);
    if (q < 0.22) return (b.wrong + Offset(0, -40 * q / 0.22), b.wrongScale, 1);
    if (q < 0.7) {
      final e = Curves.easeInOut.transform((q - 0.22) / 0.48);
      return (Offset(b.wrong.dx * (1 - e), _lerp(b.wrong.dy - 40, -40, e)), _lerp(b.wrongScale, 1, e), 1);
    }
    if (q < 0.84) return (Offset(0, _lerp(-40, 5, (q - 0.7) / 0.14)), 1, 1);
    if (q < 0.93) return (Offset(0, _lerp(5, -4, (q - 0.84) / 0.09)), 1, 1);
    return (Offset(0, _lerp(-4, 0, (q - 0.93) / 0.07)), 1, 1);
  }

  double _slotOpacity(_Box b, double t) {
    if (!_intro || t >= b.land + 0.3) return 0;
    final show = ((t - 0.2) / 0.4).clamp(0.0, 1.0);
    final pulse = 0.72 + 0.28 * math.sin(t * math.pi * 2 / 1.6);
    final off = t < b.land ? 1.0 : 1 - (t - b.land) / 0.3;
    return (show * pulse * off).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final t = _t;
    return AspectRatio(
      aspectRatio: baseW / baseH,
      child: LayoutBuilder(builder: (context, box) {
        final s = box.maxWidth / baseW;
        Rect sc(Rect r) => Rect.fromLTWH(r.left * s, r.top * s, r.width * s, r.height * s);
        final children = <Widget>[
          Positioned.fill(
            child: Opacity(
              opacity: (t / 0.5).clamp(0.0, 1.0),
              child: Image.asset('assets/orca_body.png', fit: BoxFit.fill),
            ),
          ),
        ];
        for (final b in _boxes) {
          final o = _slotOpacity(b, t);
          if (o > 0) {
            children.add(Positioned.fromRect(
              rect: sc(b.rect.inflate(slotPad * b.rect.width / (b.rect.width >= 150 ? 154.5 : 109.5))),
              child: Opacity(opacity: o, child: Image.asset(b.slot, fit: BoxFit.fill)),
            ));
          }
        }
        for (var i = 0; i < _boxes.length; i++) {
          final b = _boxes[i];
          final r = sc(b.rect);
          Widget img = Image.asset(b.image, fit: BoxFit.fill);
          if (_intro) {
            final (off, scale, opacity) = _boxState(b, t);
            img = Opacity(
              opacity: opacity,
              child: Transform.translate(
                offset: off * s,
                child: Transform.scale(scale: scale, child: img),
              ),
            );
          } else {
            img = TweenAnimationBuilder<double>(
              tween: Tween(end: _bob[i]),
              duration: Duration(milliseconds: _bobMs[i]),
              curve: Curves.easeInOut,
              builder: (context, y, child) => Transform.translate(offset: Offset(0, y * s), child: child),
              child: img,
            );
          }
          children.add(Positioned.fromRect(rect: r, child: img));
        }
        return Stack(clipBehavior: Clip.none, children: children);
      }),
    );
  }
}
