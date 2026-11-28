import 'dart:math' as math;

import 'package:flutter/material.dart' hide Card;
import 'package:belote_engine/belote_engine.dart';

/// Animation duration, or zero if the phone asks to reduce animations
/// (accessibility setting).
Duration motion(BuildContext context, Duration duration) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false
        ? Duration.zero
        : duration;

/// Where a player's card comes from on its way to the middle of the table.
Offset seatOrigin(Seat seat) => switch (seat) {
      Seat.south => const Offset(0, 180),
      Seat.north => const Offset(0, -180),
      Seat.west => const Offset(-180, 0),
      Seat.east => const Offset(180, 0),
    };

/// Flight time of a played card to the trick.
const cardFlyDuration = Duration(milliseconds: 320);

/// A card sliding from its player's seat to the trick.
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

/// Staggered appearance of the hand's cards at the start of a deal.
class DealIn extends StatefulWidget {
  const DealIn({super.key, required this.index, required this.child});

  /// Position of the card in the hand: the higher it is, the later it arrives.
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

/// Golden halo around the card that wins the trick.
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

/// Gentle appearance of a panel (score summary, end of match).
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
