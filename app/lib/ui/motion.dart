import 'dart:math' as math;

import 'package:flutter/material.dart' hide Card;
import 'package:giretra_engine/giretra_engine.dart';

/// Durée d'animation, ou zéro si le téléphone demande de réduire les
/// animations (réglage d'accessibilité).
Duration motion(BuildContext context, Duration duration) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false
        ? Duration.zero
        : duration;

/// D'où arrive la carte d'un joueur vers le centre de la table.
Offset seatOrigin(Seat seat) => switch (seat) {
      Seat.south => const Offset(0, 180),
      Seat.north => const Offset(0, -180),
      Seat.west => const Offset(-180, 0),
      Seat.east => const Offset(180, 0),
    };

/// Temps de vol d'une carte jouée jusqu'au pli.
const cardFlyDuration = Duration(milliseconds: 320);

/// Une carte qui glisse depuis la place de son joueur jusqu'au pli.
class CardFlyIn extends StatelessWidget {
  const CardFlyIn({super.key, required this.from, required this.child});

  final Offset from;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: motion(context, cardFlyDuration),
        curve: Curves.easeOutCubic,
        builder: (context, t, child) => Transform.translate(
          offset: from * (1 - t),
          child: Transform.rotate(
            angle: (1 - t) * (from.dx >= 0 ? 0.25 : -0.25),
            child: child,
          ),
        ),
        child: child,
      );
}

/// Apparition échelonnée des cartes de la main en début de donne.
class DealIn extends StatefulWidget {
  const DealIn({super.key, required this.index, required this.child});

  /// Rang de la carte dans la main : plus il est grand, plus elle arrive tard.
  final int index;
  final Widget child;

  @override
  State<DealIn> createState() => _DealInState();
}

class _DealInState extends State<DealIn> with SingleTickerProviderStateMixin {
  static const _step = Duration(milliseconds: 70);
  static const _each = Duration(milliseconds: 260);

  late final AnimationController _controller;
  late final Animation<double> _t;

  @override
  void initState() {
    super.initState();
    final total = _each + _step * widget.index;
    _controller = AnimationController(vsync: this, duration: total);
    final start = (_step * widget.index).inMicroseconds / total.inMicroseconds;
    _t = CurvedAnimation(
      parent: _controller,
      curve: Interval(start, 1, curve: Curves.easeOutBack),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller.status == AnimationStatus.dismissed) {
      if (motion(context, _each) == Duration.zero) {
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
        animation: _t,
        builder: (context, child) {
          final t = _t.value;
          return Opacity(
            opacity: t.clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(0, 60 * (1 - t)),
              child: child,
            ),
          );
        },
        child: widget.child,
      );
}

/// Halo doré autour de la carte qui remporte le pli.
class WinnerGlow extends StatelessWidget {
  const WinnerGlow({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: motion(context, const Duration(milliseconds: 400)),
        builder: (context, t, child) => DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFFD54F).withOpacity(0.9 * t),
                blurRadius: 14 * t,
                spreadRadius: 2 * t,
              ),
            ],
          ),
          child: Transform.scale(
              scale: 1 + 0.06 * math.sin(t * math.pi), child: child),
        ),
        child: child,
      );
}

/// Apparition en douceur d'un panneau (décompte, fin de partie).
class PopIn extends StatelessWidget {
  const PopIn({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: motion(context, const Duration(milliseconds: 280)),
        curve: Curves.easeOutBack,
        builder: (context, t, child) => Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.scale(scale: 0.85 + 0.15 * t, child: child),
        ),
        child: child,
      );
}
