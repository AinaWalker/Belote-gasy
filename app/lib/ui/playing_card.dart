import 'package:flutter/material.dart' hide Card;
import 'package:giretra_engine/giretra_engine.dart';

import '../settings/settings.dart';
import 'cards/card_back_painter.dart';
import 'cards/card_face_painter.dart';

const _suitSymbols = {
  Suit.clubs: '♣',
  Suit.diamonds: '♦',
  Suit.hearts: '♥',
  Suit.spades: '♠',
};

String cardLabel(Card card) =>
    '${rankLabels[card.rank]}${_suitSymbols[card.suit]}';

/// Une carte face visible, dans le style choisi dans les paramètres.
class PlayingCardView extends StatelessWidget {
  const PlayingCardView(this.card,
      {super.key, this.width = 56, this.dimmed = false, this.raised = false});

  final Card card;
  final double width;

  /// Carte non jouable : assombrie.
  final bool dimmed;

  /// Carte jouable : légèrement soulevée.
  final bool raised;

  @override
  Widget build(BuildContext context) {
    final style =
        SettingsScope.maybeOf(context)?.settings.cardStyle ?? CardStyle.classic;
    final height = width * 1.45;
    final radius = BorderRadius.circular(width * 0.1);
    return Semantics(
      label: cardLabel(card),
      excludeSemantics: true,
      child: Container(
        width: width,
        height: height,
        margin: EdgeInsets.only(bottom: raised ? 10 : 0),
        foregroundDecoration: dimmed
            ? BoxDecoration(
                color: Colors.black.withOpacity(0.35), borderRadius: radius)
            : null,
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(raised ? 0.45 : 0.3),
              blurRadius: raised ? 6 : 3,
              offset: Offset(0, raised ? 3 : 1),
            ),
          ],
        ),
        child: style == CardStyle.classic
            ? CustomPaint(painter: CardFacePainter(card))
            : _SimpleFace(card: card, width: width, radius: radius),
      ),
    );
  }
}

/// Style « simple » : grand rang et grande enseigne, très lisible.
class _SimpleFace extends StatelessWidget {
  const _SimpleFace(
      {required this.card, required this.width, required this.radius});

  final Card card;
  final double width;
  final BorderRadius radius;

  @override
  Widget build(BuildContext context) {
    final red = card.suit == Suit.hearts || card.suit == Suit.diamonds;
    final color = red ? const Color(0xFFC62828) : const Color(0xFF212121);
    return Container(
      padding: EdgeInsets.all(width * 0.07),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: radius,
        border: Border.all(color: Colors.black26),
      ),
      child: Stack(
        children: [
          Align(
            alignment: Alignment.topLeft,
            child: Text(
              '${rankLabels[card.rank]}\n${_suitSymbols[card.suit]}',
              style: TextStyle(
                  color: color,
                  fontSize: width * 0.26,
                  height: 1,
                  fontWeight: FontWeight.bold),
            ),
          ),
          Align(
            alignment: const Alignment(0, 0.35),
            child: Text(_suitSymbols[card.suit]!,
                style: TextStyle(color: color, fontSize: width * 0.5)),
          ),
        ],
      ),
    );
  }
}

/// Le dos d'une carte.
class CardBack extends StatelessWidget {
  const CardBack(
      {super.key, this.width = 26, this.color = const Color(0xFF1A237E)});

  final double width;
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: width,
        height: width * 1.45,
        child: CustomPaint(painter: CardBackPainter(color)),
      );
}
