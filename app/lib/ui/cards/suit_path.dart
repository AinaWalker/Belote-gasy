import 'dart:ui';

import 'package:belote_engine/belote_engine.dart';

const suitRed = Color(0xFFC62828);
const suitBlack = Color(0xFF1C1C1C);

bool isRed(Suit suit) => suit == Suit.hearts || suit == Suit.diamonds;

Color suitColor(Suit suit) => isRed(suit) ? suitRed : suitBlack;

/// The vector drawing of a suit, fitted in [r].
Path suitPath(Suit suit, Rect r) {
  final w = r.width, h = r.height, x = r.left, y = r.top;
  Offset p(double fx, double fy) => Offset(x + fx * w, y + fy * h);
  final path = Path();
  switch (suit) {
    case Suit.diamonds:
      path
        ..moveTo(p(0.5, 0).dx, p(0.5, 0).dy)
        ..lineTo(p(0.92, 0.5).dx, p(0.92, 0.5).dy)
        ..lineTo(p(0.5, 1).dx, p(0.5, 1).dy)
        ..lineTo(p(0.08, 0.5).dx, p(0.08, 0.5).dy)
        ..close();
    case Suit.hearts:
      path
        ..moveTo(p(0.5, 1).dx, p(0.5, 1).dy)
        ..cubicTo(
          p(0.1, 0.7).dx,
          p(0.1, 0.7).dy,
          p(-0.05, 0.35).dx,
          p(-0.05, 0.35).dy,
          p(0.2, 0.12).dx,
          p(0.2, 0.12).dy,
        )
        ..cubicTo(
          p(0.35, 0).dx,
          p(0.35, 0).dy,
          p(0.48, 0.08).dx,
          p(0.48, 0.08).dy,
          p(0.5, 0.25).dx,
          p(0.5, 0.25).dy,
        )
        ..cubicTo(
          p(0.52, 0.08).dx,
          p(0.52, 0.08).dy,
          p(0.65, 0).dx,
          p(0.65, 0).dy,
          p(0.8, 0.12).dx,
          p(0.8, 0.12).dy,
        )
        ..cubicTo(
          p(1.05, 0.35).dx,
          p(1.05, 0.35).dy,
          p(0.9, 0.7).dx,
          p(0.9, 0.7).dy,
          p(0.5, 1).dx,
          p(0.5, 1).dy,
        )
        ..close();
    case Suit.spades:
      path
        ..moveTo(p(0.5, 0).dx, p(0.5, 0).dy)
        ..cubicTo(
          p(0.1, 0.32).dx,
          p(0.1, 0.32).dy,
          p(-0.05, 0.55).dx,
          p(-0.05, 0.55).dy,
          p(0.15, 0.72).dx,
          p(0.15, 0.72).dy,
        )
        ..cubicTo(
          p(0.3, 0.84).dx,
          p(0.3, 0.84).dy,
          p(0.45, 0.75).dx,
          p(0.45, 0.75).dy,
          p(0.47, 0.68).dx,
          p(0.47, 0.68).dy,
        )
        ..lineTo(p(0.38, 1).dx, p(0.38, 1).dy)
        ..lineTo(p(0.62, 1).dx, p(0.62, 1).dy)
        ..lineTo(p(0.53, 0.68).dx, p(0.53, 0.68).dy)
        ..cubicTo(
          p(0.55, 0.75).dx,
          p(0.55, 0.75).dy,
          p(0.7, 0.84).dx,
          p(0.7, 0.84).dy,
          p(0.85, 0.72).dx,
          p(0.85, 0.72).dy,
        )
        ..cubicTo(
          p(1.05, 0.55).dx,
          p(1.05, 0.55).dy,
          p(0.9, 0.32).dx,
          p(0.9, 0.32).dy,
          p(0.5, 0).dx,
          p(0.5, 0).dy,
        )
        ..close();
    case Suit.clubs:
      final rad = w * 0.21;
      path
        ..addOval(Rect.fromCircle(center: p(0.5, 0.25), radius: rad))
        ..addOval(Rect.fromCircle(center: p(0.25, 0.55), radius: rad))
        ..addOval(Rect.fromCircle(center: p(0.75, 0.55), radius: rad))
        ..addRect(
          Rect.fromLTRB(
            p(0.4, 0.3).dx,
            p(0.4, 0.3).dy,
            p(0.6, 0.6).dx,
            p(0.6, 0.6).dy,
          ),
        )
        ..moveTo(p(0.47, 0.55).dx, p(0.47, 0.55).dy)
        ..lineTo(p(0.36, 1).dx, p(0.36, 1).dy)
        ..lineTo(p(0.64, 1).dx, p(0.64, 1).dy)
        ..lineTo(p(0.53, 0.55).dx, p(0.53, 0.55).dy)
        ..close();
  }
  return path;
}
