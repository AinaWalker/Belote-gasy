import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:belote_engine/belote_engine.dart';

import '../../settings/settings.dart' show CardNotation;
import 'pip_layout.dart';
import 'suit_path.dart';

/// The letter or number in a card's corner, in the chosen notation.
String rankLabel(Rank rank, CardNotation notation) => switch (rank) {
  Rank.ace => 'A',
  Rank.king => notation == CardNotation.english ? 'K' : 'R',
  Rank.queen => notation == CardNotation.english ? 'Q' : 'D',
  Rank.jack => notation == CardNotation.english ? 'J' : 'V',
  Rank.ten => '10',
  Rank.nine => '9',
  Rank.eight => '8',
  Rank.seven => '7',
};

const _gold = Color(0xFFF2B705);
const _goldDark = Color(0xFFB8860B);
const _skin = Color(0xFFF3C99A);

/// Draws the face of a "classic" card: corners, pips or court figure.
class CardFacePainter extends CustomPainter {
  const CardFacePainter(this.card, {this.notation = CardNotation.french});

  final Card card;
  final CardNotation notation;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final radius = Radius.circular(w * 0.1);
    final rect = Offset.zero & size;

    // Slightly pearly background.
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, radius),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFFFF), Color(0xFFF2F0EA)],
        ).createShader(rect),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.deflate(0.5), radius),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = const Color(0x33000000),
    );

    _paintCorner(canvas, size);
    canvas.save();
    canvas.translate(w, h);
    canvas.rotate(math.pi);
    _paintCorner(canvas, size);
    canvas.restore();

    final isFigure =
        card.rank == Rank.jack ||
        card.rank == Rank.queen ||
        card.rank == Rank.king;
    if (isFigure) {
      _paintFigure(
        canvas,
        Rect.fromLTRB(w * 0.25, h * 0.11, w * 0.75, h * 0.89),
      );
    } else if (card.rank == Rank.ace) {
      final s = w * 0.42;
      canvas.drawPath(
        suitPath(
          card.suit,
          Rect.fromCenter(center: rect.center, width: s, height: s),
        ),
        Paint()..color = suitColor(card.suit),
      );
    } else {
      // Pip area, between the two corners.
      _paintPips(
        canvas,
        Rect.fromLTRB(w * 0.3, h * 0.17, w * 0.7, h * 0.83),
        w * 0.15,
      );
    }
  }

  void _paintCorner(Canvas canvas, Size size) {
    final w = size.width;
    final color = suitColor(card.suit);
    final text = TextPainter(
      text: TextSpan(
        text: rankLabel(card.rank, notation),
        style: TextStyle(
          fontFamily: 'Roboto',
          color: color,
          // "10" has two digits: a bit smaller to stay in the corner.
          fontSize: card.rank == Rank.ten ? w * 0.17 : w * 0.21,
          fontWeight: FontWeight.w800,
          height: 1,
          letterSpacing: -1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final x = w * 0.05;
    final y = w * 0.05;
    text.paint(canvas, Offset(x, y));
    final s = w * 0.14;
    canvas.drawPath(
      suitPath(
        card.suit,
        Rect.fromLTWH(x + (text.width - s) / 2, y + text.height + 2, s, s),
      ),
      Paint()..color = color,
    );
  }

  void _paintPips(Canvas canvas, Rect inner, double size) {
    final paint = Paint()..color = suitColor(card.suit);
    for (final pip in pipLayout(card.rank)) {
      final center = Offset(
        inner.left + pip.x * inner.width,
        inner.top + pip.y * inner.height,
      );
      final r = Rect.fromCenter(center: center, width: size, height: size);
      if (pip.flipped) {
        canvas.save();
        canvas.translate(center.dx, center.dy);
        canvas.rotate(math.pi);
        canvas.translate(-center.dx, -center.dy);
        canvas.drawPath(suitPath(card.suit, r), paint);
        canvas.restore();
      } else {
        canvas.drawPath(suitPath(card.suit, r), paint);
      }
    }
  }

  /// Double-headed figure, as on traditional cards.
  void _paintFigure(Canvas canvas, Rect panel) {
    final rrect = RRect.fromRectAndRadius(panel, const Radius.circular(3));
    final tint = isRed(card.suit)
        ? const Color(0xFFFFEBEE)
        : const Color(0xFFE8EAF6);
    canvas.drawRRect(rrect, Paint()..color = tint);

    canvas.save();
    canvas.clipRRect(rrect);
    final top = Rect.fromLTRB(
      panel.left,
      panel.top,
      panel.right,
      panel.center.dy,
    );
    _paintHalfFigure(canvas, top);
    canvas.translate(panel.center.dx, panel.center.dy);
    canvas.rotate(math.pi);
    canvas.translate(-panel.center.dx, -panel.center.dy);
    _paintHalfFigure(canvas, top);
    canvas.restore();

    canvas.drawLine(
      Offset(panel.left, panel.center.dy),
      Offset(panel.right, panel.center.dy),
      Paint()
        ..color = _goldDark
        ..strokeWidth = 0.8,
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = _goldDark,
    );
  }

  void _paintHalfFigure(Canvas canvas, Rect r) {
    final w = r.width, h = r.height;
    Offset p(double fx, double fy) => Offset(r.left + fx * w, r.top + fy * h);
    final robe = isRed(card.suit)
        ? const Color(0xFFC62828)
        : const Color(0xFF1A237E);

    // Robe / tunic.
    final body = Path()
      ..moveTo(p(0.05, 1.02).dx, p(0.05, 1.02).dy)
      ..quadraticBezierTo(
        p(0.1, 0.66).dx,
        p(0.1, 0.66).dy,
        p(0.38, 0.62).dx,
        p(0.38, 0.62).dy,
      )
      ..lineTo(p(0.62, 0.62).dx, p(0.62, 0.62).dy)
      ..quadraticBezierTo(
        p(0.9, 0.66).dx,
        p(0.9, 0.66).dy,
        p(0.95, 1.02).dx,
        p(0.95, 1.02).dy,
      )
      ..close();
    canvas.drawPath(body, Paint()..color = robe);
    // Gold braid and collar.
    canvas.drawLine(
      p(0.5, 0.64),
      p(0.5, 1.02),
      Paint()
        ..color = _gold
        ..strokeWidth = w * 0.07,
    );
    canvas.drawOval(
      Rect.fromCenter(center: p(0.5, 0.64), width: w * 0.42, height: h * 0.1),
      Paint()..color = const Color(0xFFFFFFFF),
    );

    // Head.
    final headR = w * 0.15;
    final head = p(0.5, 0.45);
    if (card.rank == Rank.queen) {
      // Long hair.
      canvas.drawOval(
        Rect.fromCenter(
          center: head.translate(0, headR * 0.5),
          width: headR * 2.6,
          height: headR * 3,
        ),
        Paint()..color = const Color(0xFF5D4037),
      );
    }
    canvas.drawCircle(head, headR, Paint()..color = _skin);
    // Eyes.
    final eye = Paint()..color = const Color(0xFF3E2723);
    canvas.drawCircle(
      head.translate(-headR * 0.38, -headR * 0.1),
      headR * 0.1,
      eye,
    );
    canvas.drawCircle(
      head.translate(headR * 0.38, -headR * 0.1),
      headR * 0.1,
      eye,
    );

    switch (card.rank) {
      case Rank.king:
        // Beard and three-pointed crown.
        canvas.drawArc(
          Rect.fromCircle(
            center: head.translate(0, headR * 0.15),
            radius: headR,
          ),
          0.15,
          math.pi - 0.3,
          false,
          Paint()
            ..color = const Color(0xFF6D4C41)
            ..style = PaintingStyle.stroke
            ..strokeWidth = headR * 0.45,
        );
        final base = head.dy - headR * 0.85;
        final crown = Path()
          ..moveTo(head.dx - headR * 1.1, base)
          ..lineTo(head.dx - headR * 1.2, base - headR * 1.1)
          ..lineTo(head.dx - headR * 0.5, base - headR * 0.55)
          ..lineTo(head.dx, base - headR * 1.3)
          ..lineTo(head.dx + headR * 0.5, base - headR * 0.55)
          ..lineTo(head.dx + headR * 1.2, base - headR * 1.1)
          ..lineTo(head.dx + headR * 1.1, base)
          ..close();
        canvas.drawPath(crown, Paint()..color = _gold);
        canvas.drawCircle(
          Offset(head.dx, base - headR * 0.35),
          headR * 0.16,
          Paint()..color = suitRed,
        );
      case Rank.queen:
        // Tiara.
        final base = head.dy - headR * 0.8;
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(head.dx, base + headR * 0.2),
            width: headR * 2.2,
            height: headR * 1.4,
          ),
          math.pi,
          math.pi,
          false,
          Paint()
            ..color = _gold
            ..style = PaintingStyle.stroke
            ..strokeWidth = headR * 0.3,
        );
        canvas.drawCircle(
          Offset(head.dx, base - headR * 0.5),
          headR * 0.22,
          Paint()..color = const Color(0xFF1565C0),
        );
      case Rank.jack:
        // Feathered beret.
        canvas.drawOval(
          Rect.fromCenter(
            center: head.translate(0, -headR * 0.85),
            width: headR * 2.4,
            height: headR * 0.9,
          ),
          Paint()..color = robe,
        );
        canvas.drawLine(
          head.translate(headR * 0.7, -headR * 1.1),
          head.translate(headR * 1.5, -headR * 2.0),
          Paint()
            ..color = _gold
            ..strokeWidth = headR * 0.25
            ..strokeCap = StrokeCap.round,
        );
      default:
        break;
    }

    // Suit symbol on the shoulder.
    final s = w * 0.2;
    canvas.drawPath(
      suitPath(
        card.suit,
        Rect.fromCenter(center: p(0.16, 0.2), width: s, height: s),
      ),
      Paint()..color = suitColor(card.suit),
    );
  }

  @override
  bool shouldRepaint(CardFacePainter oldDelegate) =>
      oldDelegate.card != card || oldDelegate.notation != notation;
}
