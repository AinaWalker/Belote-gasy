import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'motion.dart';

const _gold = Color(0xFFFFD54F);
const _flameCore = Color(0xFFFFF8E1);
const _flameOuter = Color(0xFFFF9800);

/// Temps de vol de la carte jusqu'à la table (à venir).
const masterImpactDelay = Duration(milliseconds: 320);

/// Durée totale de l'effet « carte maîtresse ».
const masterStrikeDuration = Duration(milliseconds: 2000);

/// Une carte maîtresse en pleine puissance : elle grossit d'un coup, s'entoure
/// d'une aura de flammes dorées, d'éclairs et d'étincelles, puis se calme.
class MasterStrike extends StatefulWidget {
  const MasterStrike({super.key, required this.child, this.cardSize});

  final Widget child;

  /// Taille de la carte, pour placer l'aura autour d'elle.
  final Size? cardSize;

  @override
  State<MasterStrike> createState() => _MasterStrikeState();
}

class _MasterStrikeState extends State<MasterStrike>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: masterStrikeDuration);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller.status == AnimationStatus.dismissed) {
      if (motion(context, masterStrikeDuration) == Duration.zero) {
        _controller.value = 1;
      } else {
        _controller.forward();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = _controller.value;
          // Gonfle d'un coup (0 → 15 %), puis redescend doucement.
          final scale = t < 0.15
              ? 1 + 0.45 * Curves.easeOutBack.transform(t / 0.15)
              : 1.08 + 0.37 * (1 - Curves.easeOut.transform((t - 0.15) / 0.85));
          return CustomPaint(
            painter: _AuraPainter(t),
            foregroundPainter: _EdgeGlow(t, t >= 1 ? 1 : scale),
            child: Transform.scale(scale: t >= 1 ? 1 : scale, child: child),
          );
        },
        child: widget.child,
      );
}

/// Liseré doré et lumineux sur le bord de la carte.
class _EdgeGlow extends CustomPainter {
  _EdgeGlow(this.t, this.scale);

  final double t;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    final e = _envelope(t);
    if (e <= 0) return;
    final rect = Rect.fromCenter(
        center: size.center(Offset.zero),
        width: size.width * scale,
        height: size.height * scale);
    final shape =
        RRect.fromRectAndRadius(rect, Radius.circular(size.width * 0.1));
    canvas.drawRRect(
        shape,
        Paint()
          ..color = _gold.withOpacity(e)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
    canvas.drawRRect(
        shape,
        Paint()
          ..color = _flameCore.withOpacity(e)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5);
  }

  @override
  bool shouldRepaint(_EdgeGlow old) => old.t != t || old.scale != scale;
}

/// Intensité de l'effet dans le temps : montée brutale, puis extinction.
double _envelope(double t) {
  if (t <= 0 || t >= 1) return 0;
  if (t < 0.08) return t / 0.08;
  return math.pow(1 - (t - 0.08) / 0.92, 0.8).toDouble();
}

class _AuraPainter extends CustomPainter {
  _AuraPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final e = _envelope(t);
    if (e <= 0) return;
    final center = size.center(Offset.zero);
    final rx = size.width * 0.72, ry = size.height * 0.66;
    final time = t * masterStrikeDuration.inMilliseconds / 1000;

    // Halo de fond.
    canvas.drawOval(
      Rect.fromCenter(center: center, width: rx * 3.2, height: ry * 2.8),
      Paint()
        ..shader = RadialGradient(colors: [
          _gold.withOpacity(0.75 * e),
          _flameOuter.withOpacity(0.35 * e),
          _flameOuter.withOpacity(0),
        ]).createShader(
            Rect.fromCenter(center: center, width: rx * 3.2, height: ry * 2.8)),
    );

    // Flammes : des langues de feu tout autour, tirées vers le haut.
    void flames(double reach, Color color, double opacity, int count) {
      final paint = Paint()
        ..color = color.withOpacity(opacity * e)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5);
      for (var i = 0; i < count; i++) {
        final a = 2 * math.pi * i / count;
        final flicker = 0.55 +
            0.45 * math.sin(time * 18 + i * 2.3) * math.cos(time * 11 + i);
        final base =
            Offset(center.dx + rx * math.cos(a), center.dy + ry * math.sin(a));
        final outward = Offset(math.cos(a), math.sin(a));
        // Les flammes montent : celles du haut sont plus longues.
        final up = 0.6 + 0.6 * (1 - math.sin(a)) / 2;
        final length = reach * flicker.abs() * up * (0.6 + 0.4 * e);
        final tip = base +
            outward * length * 0.6 +
            Offset(math.sin(time * 9 + i) * 4, -length * 0.9);
        final side = Offset(-outward.dy, outward.dx) * 7;
        final path = Path()
          ..moveTo(base.dx - side.dx, base.dy - side.dy)
          ..quadraticBezierTo(base.dx + outward.dx * length * 0.3 - side.dx,
              base.dy - length * 0.3, tip.dx, tip.dy)
          ..quadraticBezierTo(base.dx + outward.dx * length * 0.3 + side.dx,
              base.dy - length * 0.3, base.dx + side.dx, base.dy + side.dy)
          ..close();
        canvas.drawPath(path, paint);
      }
    }

    flames(size.height * 1.25, _flameOuter, 0.9, 26);
    flames(size.height * 0.85, _gold, 0.95, 22);
    flames(size.height * 0.45, _flameCore, 1, 16);

    // Éclairs qui crépitent autour de la carte.
    final bolt = Paint()
      ..color = const Color(0xFFE1F5FE).withOpacity(0.9 * e)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    final frame = (time * 14).floor();
    final random = math.Random(frame);
    for (var b = 0; b < 3; b++) {
      if (random.nextDouble() > 0.7) continue;
      final a = random.nextDouble() * 2 * math.pi;
      var p = Offset(center.dx + rx * 1.1 * math.cos(a),
          center.dy + ry * 1.1 * math.sin(a));
      final path = Path()..moveTo(p.dx, p.dy);
      for (var s = 0; s < 5; s++) {
        p += Offset(math.cos(a) * 7 + (random.nextDouble() - 0.5) * 12,
            math.sin(a) * 7 + (random.nextDouble() - 0.5) * 12);
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path, bolt);
    }

    // Étincelles qui s'envolent.
    final spark = Paint()..color = _flameCore.withOpacity(e);
    for (var i = 0; i < 16; i++) {
      final speed = 60 + (i * 37 % 50);
      final phase = (time * speed / 90 + i * 0.13) % 1;
      final x = center.dx + (((i * 53) % 100) / 100 - 0.5) * size.width * 1.6;
      final y = center.dy + size.height * 0.4 - phase * size.height * 1.6;
      canvas.drawCircle(Offset(x, y), 1.8 * (1 - phase), spark);
    }
  }

  @override
  bool shouldRepaint(_AuraPainter old) => old.t != t;
}

/// La table qui se fend sous l'impact : flash, onde de choc et fissures qui
/// partent de [origin], puis tout s'efface.
class TableCrack extends StatefulWidget {
  const TableCrack({super.key, required this.origin, this.seed = 0});

  /// Point d'impact, relatif au centre de la zone.
  final Offset origin;
  final int seed;

  @override
  State<TableCrack> createState() => _TableCrackState();
}

class _TableCrackState extends State<TableCrack>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: masterStrikeDuration);
  late final List<List<Offset>> _cracks = _buildCracks(widget.seed);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller.status == AnimationStatus.dismissed) {
      if (motion(context, masterStrikeDuration) == Duration.zero) {
        _controller.value = 1;
      } else {
        HapticFeedback.heavyImpact();
        _controller.forward();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => CustomPaint(
            size: Size.infinite,
            painter: _CrackPainter(
                t: _controller.value, origin: widget.origin, cracks: _cracks),
          ),
        ),
      );
}

/// Fissures en ligne brisée, avec quelques ramifications.
List<List<Offset>> _buildCracks(int seed) {
  final random = math.Random(seed);
  final cracks = <List<Offset>>[];
  void grow(Offset start, double angle, double length, int depth) {
    final points = [start];
    var p = start, a = angle, walked = 0.0;
    while (walked < length) {
      final step = 10 + random.nextDouble() * 16;
      a += (random.nextDouble() - 0.5) * 0.9;
      p += Offset(math.cos(a), math.sin(a)) * step;
      points.add(p);
      walked += step;
      if (depth < 2 && random.nextDouble() < 0.18) {
        grow(p, a + (random.nextBool() ? 0.7 : -0.7), length * 0.4, depth + 1);
      }
    }
    cracks.add(points);
  }

  const count = 9;
  for (var i = 0; i < count; i++) {
    final angle = 2 * math.pi * i / count + random.nextDouble() * 0.5;
    grow(Offset.zero, angle, 110 + random.nextDouble() * 160, 0);
  }
  return cracks;
}

class _CrackPainter extends CustomPainter {
  _CrackPainter({required this.t, required this.origin, required this.cracks});

  final double t;
  final Offset origin;
  final List<List<Offset>> cracks;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final center = size.center(Offset.zero) + origin;

    // Flash blanc de l'impact.
    if (t < 0.12) {
      canvas.drawRect(
          Offset.zero & size,
          Paint()
            ..color =
                const Color(0xFFFFFFFF).withOpacity(0.45 * (1 - t / 0.12)));
    }

    final fade = t < 0.6 ? 1.0 : 1 - (t - 0.6) / 0.4;

    // Cratère sombre sous la carte.
    canvas.drawCircle(
      center,
      46,
      Paint()
        ..shader = RadialGradient(colors: [
          const Color(0xFF000000).withOpacity(0.55 * fade),
          const Color(0xFF000000).withOpacity(0),
        ]).createShader(Rect.fromCircle(center: center, radius: 46)),
    );

    // Les fissures avancent très vite, puis restent avant de s'effacer.
    final grow = Curves.easeOutExpo.transform((t / 0.2).clamp(0.0, 1.0));
    final dark = Paint()
      ..color = const Color(0xFF000000).withOpacity(0.75 * fade)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final light = Paint()
      ..color = const Color(0xFFFFFFFF).withOpacity(0.3 * fade)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    for (final crack in cracks) {
      final visible = (crack.length * grow).ceil().clamp(1, crack.length);
      for (var i = 1; i < visible; i++) {
        final a = center + crack[i - 1];
        final b = center + crack[i];
        dark.strokeWidth = 3.2 * (1 - i / (crack.length + 1)) + 0.6;
        canvas.drawLine(a, b, dark);
        canvas.drawLine(a + const Offset(1, 1), b + const Offset(1, 1), light);
      }
    }

    // Onde de choc dorée.
    if (t < 0.45) {
      final k = t / 0.45;
      canvas.drawCircle(
        center,
        20 + 280 * Curves.easeOut.transform(k),
        Paint()
          ..color = _gold.withOpacity(0.8 * (1 - k))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6 * (1 - k) + 1,
      );
    }
  }

  @override
  bool shouldRepaint(_CrackPainter old) => old.t != t;
}

/// Secoue son contenu quand [trigger] prend une nouvelle valeur non nulle.
class ImpactShake extends StatefulWidget {
  const ImpactShake({super.key, required this.trigger, required this.child});

  final Object? trigger;
  final Widget child;

  @override
  State<ImpactShake> createState() => _ImpactShakeState();
}

class _ImpactShakeState extends State<ImpactShake>
    with SingleTickerProviderStateMixin {
  static const _duration = Duration(milliseconds: 450);
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: _duration, value: 1);

  @override
  void didUpdateWidget(ImpactShake old) {
    super.didUpdateWidget(old);
    if (widget.trigger != null &&
        widget.trigger != old.trigger &&
        motion(context, _duration) != Duration.zero) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = _controller.value;
          final k = 1 - t;
          return Transform.translate(
            offset: Offset(math.sin(t * math.pi * 12) * 9 * k,
                math.cos(t * math.pi * 9) * 6 * k),
            child: child,
          );
        },
        child: widget.child,
      );
}
