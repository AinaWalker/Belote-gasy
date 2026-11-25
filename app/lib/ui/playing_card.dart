import 'package:flutter/material.dart' hide Card;
import 'package:giretra_engine/giretra_engine.dart';

const _rankLabels = {
  Rank.ace: 'A',
  Rank.king: 'R',
  Rank.queen: 'D',
  Rank.jack: 'V',
  Rank.ten: '10',
  Rank.nine: '9',
  Rank.eight: '8',
  Rank.seven: '7',
};

const _suitSymbols = {
  Suit.clubs: '♣',
  Suit.diamonds: '♦',
  Suit.hearts: '♥',
  Suit.spades: '♠',
};

String cardLabel(Card card) =>
    '${_rankLabels[card.rank]}${_suitSymbols[card.suit]}';

/// Une carte face visible.
class PlayingCardView extends StatelessWidget {
  const PlayingCardView(this.card,
      {super.key, this.width = 56, this.dimmed = false, this.raised = false});

  final Card card;
  final double width;

  /// Carte non jouable : affichée en grisé.
  final bool dimmed;

  /// Carte jouable : légèrement soulevée.
  final bool raised;

  @override
  Widget build(BuildContext context) {
    final red = card.suit == Suit.hearts || card.suit == Suit.diamonds;
    final color = red ? const Color(0xFFC62828) : const Color(0xFF212121);
    final height = width * 1.45;
    return Semantics(
      label: cardLabel(card),
      child: Container(
        width: width,
        height: height,
        margin: EdgeInsets.only(bottom: raised ? 10 : 0),
        padding: EdgeInsets.all(width * 0.07),
        foregroundDecoration: dimmed
            ? BoxDecoration(
                color: Colors.black.withOpacity(0.35),
                borderRadius: BorderRadius.circular(width * 0.12),
              )
            : null,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(width * 0.12),
          border: Border.all(color: Colors.black26),
          boxShadow: const [
            BoxShadow(
                color: Colors.black38, blurRadius: 3, offset: Offset(0, 1)),
          ],
        ),
        child: Stack(
          children: [
            Align(
              alignment: Alignment.topLeft,
              child: Text(
                '${_rankLabels[card.rank]}\n${_suitSymbols[card.suit]}',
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
  Widget build(BuildContext context) => Container(
        width: width,
        height: width * 1.45,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(width * 0.15),
          border: Border.all(color: Colors.white70, width: 1.5),
        ),
      );
}
