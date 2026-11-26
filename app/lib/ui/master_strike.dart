import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'motion.dart';

const _gold = Color(0xFFFFD54F);
const _flameCore = Color(0xFFFFF8E1);
const _flameOuter = Color(0xFFFF9800);

/// La carte touche la table à la fin de son vol : l'impact a lieu à ce
/// moment-là.
const masterImpactDelay = cardFlyDuration;

/// Durée de l'effet « carte maîtresse », à partir de l'impact.
const masterStrikeDuration = Duration(milliseconds: 2000);

final _total = masterImpactDelay + masterStrikeDuration;

/// Part de l'animation passée en vol, avant l'impact.
final double _impactAt =
    masterImpactDelay.inMicroseconds / _total.inMicroseconds;

/// Avancement de l'effet après l'impact (0 avant l'impact, 1 à la fin).
double _afterImpact(double v) =>
    v <= _impactAt ? 0 : ((v - _impactAt) / (1 - _impactAt)).clamp(0.0, 1.0);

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
      AnimationController(vsync: this, duration: _total);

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
  Widget build(BuildContext context) => RepaintBoundary(
          child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final v = _controller.value;
          var scale = 1.0;
          var t = 0.0;
          if (v < _impactAt) {
            // En vol : la carte tombe de haut et grossit vers le spectateur,
            // puis s'écrase sur la table.
            scale = 1.7 - 0.7 * Curves.easeIn.transform(v / _impactAt);
          } else if (v < 1) {
            t = _afterImpact(v);
            // Rebond à l'impact, puis la carte redescend doucement.
            scale = t < 0.15
                ? 1 + 0.45 * Curves.easeOutBack.transform(t / 0.15)
                : 1.08 +
                    0.37 * (1 - Curves.easeOut.transform((t - 0.15) / 0.85));
          }
          // Toujours la même structure : la carte n'est jamais reconstruite.
          return CustomPaint(
            painter: _AuraPainter(t),
            foregroundPainter: _EdgeGlow(t, v < _impactAt ? 1 : scale),
            child: Transform.scale(scale: scale, child: child),
          );
        },
        child: widget.child,
      ));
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
      // Toutes les flammes d'une couche dans un seul tracé : un seul flou
      // par couche au lieu d'un par flamme.
      final layer = Path();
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
        layer
          ..moveTo(base.dx - side.dx, base.dy - side.dy)
          ..quadraticBezierTo(base.dx + outward.dx * length * 0.3 - side.dx,
              base.dy - length * 0.3, tip.dx, tip.dy)
          ..quadraticBezierTo(base.dx + outward.dx * length * 0.3 + side.dx,
              base.dy - length * 0.3, base.dx + side.dx, base.dy + side.dy)
          ..close();
      }
      canvas.drawPath(
          layer,
          Paint()
            ..color = color.withOpacity(opacity * e)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5));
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

/// La table qui se fend sous l'impact de la carte maîtresse : rien pendant le
/// vol, puis au contact un éclat doré, une onde de choc, des fissures en toile
/// d'araignée chauffées à blanc qui refroidissent, des éclats de tapis qui
/// volent, et tout s'efface.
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
      AnimationController(vsync: this, duration: _total)..addListener(_onTick);
  late final _Fracture _fracture;
  bool _hit = false;

  @override
  void initState() {
    super.initState();
    // La cassure est calculée pendant le vol, pas à l'image de l'impact.
    _fracture = _Fracture(math.Random(widget.seed));
  }

  void _onTick() {
    if (!_hit && _controller.value >= _impactAt && _controller.value < 1) {
      _hit = true;
      HapticFeedback.heavyImpact();
    }
  }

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
  Widget build(BuildContext context) => IgnorePointer(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final v = _controller.value;
            if (v < _impactAt) return const SizedBox.shrink();
            return RepaintBoundary(
              child: CustomPaint(
                key: const Key('crack-paint'),
                size: Size.infinite,
                painter: _CrackPainter(
                    t: _afterImpact(v),
                    origin: widget.origin,
                    fracture: _fracture),
              ),
            );
          },
        ),
      );
}

/// Une fissure : une ligne brisée, de plus en plus fine vers son bout.
class _Crack {
  _Crack(this.points, this.width);

  final List<Offset> points;
  final double width;
}

/// Un éclat de tapis projeté par l'impact.
class _Shard {
  _Shard(this.direction, this.speed, this.size, this.spin, this.golden);

  final Offset direction;
  final double speed;
  final double size;
  final double spin;
  final bool golden;
}

/// La géométrie de la cassure, tirée une seule fois.
class _Fracture {
  _Fracture(math.Random random) {
    // Fissures principales, en étoile autour du point d'impact.
    const count = 11;
    final spokes = <List<Offset>>[];
    for (var i = 0; i < count; i++) {
      final angle = 2 * math.pi * (i + random.nextDouble() * 0.6) / count;
      final length = 120 + random.nextDouble() * 150;
      final points = <Offset>[Offset.zero];
      var p = Offset.zero, a = angle, walked = 0.0;
      while (walked < length) {
        final step = 9 + random.nextDouble() * 14;
        a += (random.nextDouble() - 0.5) * 0.55;
        // Reste à peu près dans sa direction : une étoile nette.
        a = angle + (a - angle).clamp(-0.35, 0.35);
        p += Offset(math.cos(a), math.sin(a)) * step;
        points.add(p);
        walked += step;
        // Petites ramifications.
        if (walked > 40 && random.nextDouble() < 0.12) {
          final b = a + (random.nextBool() ? 0.8 : -0.8);
          final branch = <Offset>[p];
          var q = p;
          for (var k = 0; k < 3 + random.nextInt(3); k++) {
            q += Offset(math.cos(b + (random.nextDouble() - 0.5) * 0.6),
                    math.sin(b + (random.nextDouble() - 0.5) * 0.6)) *
                (8 + random.nextDouble() * 8);
            branch.add(q);
          }
          cracks.add(_Crack(branch, 1.6));
        }
      }
      spokes.add(points);
      cracks.add(_Crack(points, 4.2));
    }
    // Anneaux de la toile : relient les fissures voisines à 3 distances.
    for (final radius in [34.0, 72.0, 118.0]) {
      for (var i = 0; i < count; i++) {
        if (random.nextDouble() < 0.25) continue;
        final a = _near(spokes[i], radius);
        final b = _near(spokes[(i + 1) % count], radius);
        if (a == null || b == null) continue;
        final mid =
            Offset.lerp(a, b, 0.5)! * (0.94 + random.nextDouble() * 0.1);
        cracks.add(_Crack([a, mid, b], radius < 50 ? 2.4 : 1.5));
      }
    }
    for (var i = 0; i < 26; i++) {
      final a = random.nextDouble() * 2 * math.pi;
      shards.add(_Shard(
        Offset(math.cos(a), math.sin(a)),
        140 + random.nextDouble() * 260,
        2 + random.nextDouble() * 4,
        (random.nextDouble() - 0.5) * 20,
        random.nextDouble() < 0.35,
      ));
    }
  }

  final cracks = <_Crack>[];
  final shards = <_Shard>[];

  /// Épaisseurs des tracés, de la plus grosse à la plus fine.
  static const widths = [4.0, 2.6, 1.6, 0.9];

  /// Toutes les fissures fusionnées en un tracé par épaisseur, pour peu de
  /// dessins par image. Les segments s'affinent vers le bout des fissures.
  late final List<Path> paths = () {
    final result = [for (final _ in widths) Path()];
    for (final crack in cracks) {
      final pts = crack.points;
      for (var i = 1; i < pts.length; i++) {
        final taper = 1 - (i - 1) / pts.length;
        final w = crack.width * taper + 0.5;
        var tier = 0;
        for (var k = 1; k < widths.length; k++) {
          if ((w - widths[k]).abs() < (w - widths[tier]).abs()) tier = k;
        }
        result[tier]
          ..moveTo(pts[i - 1].dx, pts[i - 1].dy)
          ..lineTo(pts[i].dx, pts[i].dy);
      }
    }
    return result;
  }();

  /// Distance du bout de fissure le plus éloigné.
  late final double reach = cracks
      .expand((c) => c.points)
      .fold(0.0, (m, p) => math.max(m, p.distance));

  static Offset? _near(List<Offset> points, double radius) {
    for (final p in points) {
      if (p.distance >= radius) return p;
    }
    return null;
  }
}

class _CrackPainter extends CustomPainter {
  _CrackPainter(
      {required this.t, required this.origin, required this.fracture});

  final double t;
  final Offset origin;
  final _Fracture fracture;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final center = size.center(Offset.zero) + origin;
    final fade = t < 0.65 ? 1.0 : 1 - (t - 0.65) / 0.35;
    // Les fissures courent très vite depuis l'impact.
    final grow = Curves.easeOutExpo.transform((t / 0.14).clamp(0.0, 1.0));
    // Chauffées à blanc au début, elles refroidissent en quelques dixièmes.
    final heat = (1 - t / 0.45).clamp(0.0, 1.0);

    // Éclat doré au point de contact (pas de voile sur toute la table).
    if (t < 0.16) {
      final k = t / 0.16;
      final r = 40 + 80 * Curves.easeOut.transform(k);
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..shader = RadialGradient(colors: [
            const Color(0xFFFFFFFF).withOpacity(0.85 * (1 - k)),
            _gold.withOpacity(0.55 * (1 - k)),
            _gold.withOpacity(0),
          ], stops: const [
            0,
            0.4,
            1
          ]).createShader(Rect.fromCircle(center: center, radius: r)),
      );
    }

    // Cratère : un creux sombre bordé de lumière.
    final crater = Rect.fromCircle(center: center, radius: 44);
    canvas.drawCircle(
      center,
      44,
      Paint()
        ..shader = RadialGradient(colors: [
          const Color(0xFF000000).withOpacity(0.6 * fade),
          const Color(0xFF000000).withOpacity(0.25 * fade),
          const Color(0xFF000000).withOpacity(0),
        ], stops: const [
          0,
          0.6,
          1
        ]).createShader(crater),
    );
    canvas.drawCircle(
      center,
      30,
      Paint()
        ..color = _gold.withOpacity(0.35 * fade * (0.3 + heat))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
    );

    // Les fissures, en trois passes : lueur, creux, arête éclairée.
    // Elles se propagent depuis l'impact : on dévoile un disque qui grandit.
    canvas.save();
    canvas.translate(center.dx, center.dy);
    if (grow < 1) {
      canvas.clipPath(Path()
        ..addOval(Rect.fromCircle(
            center: Offset.zero, radius: fracture.reach * grow)));
    }
    final hot =
        Color.lerp(const Color(0xFF5D2E00), const Color(0xFFFFE082), heat)!;
    final coreColor = Color.lerp(const Color(0xFF0B0B0B), hot, heat * 0.85)!
        .withOpacity(0.9 * fade);
    final edgeColor = const Color(0xFFFFFFFF).withOpacity(0.28 * fade);
    for (var k = 0; k < _Fracture.widths.length; k++) {
      final path = fracture.paths[k];
      final w = _Fracture.widths[k];
      if (heat > 0) {
        canvas.drawPath(
            path,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeCap = StrokeCap.round
              ..strokeWidth = w + 5
              ..color = _flameOuter.withOpacity(0.7 * heat * fade)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
      }
      canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = w
            ..color = coreColor);
      canvas.save();
      canvas.translate(-0.9, -0.9);
      canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = math.max(0.6, w * 0.25)
            ..color = edgeColor);
      canvas.restore();
    }
    canvas.restore();

    // Éclats de tapis et étincelles d'or projetés, retombant avec la gravité.
    if (t < 0.6) {
      final k = t / 0.6;
      final shard = Paint();
      for (final s in fracture.shards) {
        final d = s.speed * Curves.easeOutCubic.transform(k);
        final p = center + s.direction * d + Offset(0, 220 * k * k);
        shard.color =
            (s.golden ? _gold : const Color(0xFF0E3B16)).withOpacity(1 - k);
        canvas.save();
        canvas.translate(p.dx, p.dy);
        canvas.rotate(s.spin * k);
        canvas.drawPath(
            Path()
              ..moveTo(-s.size, -s.size * 0.6)
              ..lineTo(s.size, -s.size * 0.3)
              ..lineTo(s.size * 0.2, s.size)
              ..close(),
            shard);
        canvas.restore();
      }
    }

    // Double onde de choc : dorée, puis blanche.
    for (final (delay, color, width) in [
      (0.0, _gold, 7.0),
      (0.08, const Color(0xFFFFFFFF), 3.0),
    ]) {
      final k = (t - delay) / 0.42;
      if (k <= 0 || k >= 1) continue;
      canvas.drawCircle(
        center,
        24 + 290 * Curves.easeOutCubic.transform(k),
        Paint()
          ..color = color.withOpacity(0.85 * (1 - k))
          ..style = PaintingStyle.stroke
          ..strokeWidth = width * (1 - k) + 0.8,
      );
    }
  }

  @override
  bool shouldRepaint(_CrackPainter old) => old.t != t;
}

/// Secoue son contenu quand [trigger] prend une nouvelle valeur non nulle,
/// au moment où la carte touche la table.
class ImpactShake extends StatefulWidget {
  const ImpactShake({super.key, required this.trigger, required this.child});

  final Object? trigger;
  final Widget child;

  @override
  State<ImpactShake> createState() => _ImpactShakeState();
}

class _ImpactShakeState extends State<ImpactShake>
    with SingleTickerProviderStateMixin {
  static const _shake = Duration(milliseconds: 450);
  static final _duration = masterImpactDelay + _shake;
  static final double _start =
      masterImpactDelay.inMicroseconds / _duration.inMicroseconds;

  late final AnimationController _controller =
      AnimationController(vsync: this, duration: _duration, value: 1);

  @override
  void didUpdateWidget(ImpactShake old) {
    super.didUpdateWidget(old);
    if (widget.trigger != null &&
        widget.trigger != old.trigger &&
        motion(context, _shake) != Duration.zero) {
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
          // Toujours la même structure, pour ne pas reconstruire la table.
          final v = _controller.value;
          var offset = Offset.zero;
          if (v > _start && v < 1) {
            final t = (v - _start) / (1 - _start);
            final k = math.pow(1 - t, 2).toDouble();
            offset = Offset(math.sin(t * math.pi * 14) * 11 * k,
                math.cos(t * math.pi * 11) * 8 * k);
          }
          return Transform.translate(offset: offset, child: child);
        },
        child: widget.child,
      );
}
