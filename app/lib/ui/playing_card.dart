import 'package:material_ui/material_ui.dart' hide Card;
import 'package:belote_engine/belote_engine.dart';

import '../settings/settings.dart';
import 'cards/card_back_painter.dart';
import 'cards/card_face_painter.dart';

const _suitSymbols = {
  Suit.clubs: '♣',
  Suit.diamonds: '♦',
  Suit.hearts: '♥',
  Suit.spades: '♠',
};

String cardLabel(Card card, [CardNotation notation = CardNotation.french]) =>
    '${rankLabel(card.rank, notation)}${_suitSymbols[card.suit]}';

/// A face-up card, in the style chosen in the settings.
class PlayingCardView extends StatelessWidget {
  const PlayingCardView(
    this.card, {
    super.key,
    this.width = 56,
    this.dimmed = false,
    this.raised = false,
    this.style,
  });

  final Card card;

  /// Draws in this style instead of the one in the settings.
  final CardStyle? style;
  final double width;

  /// Unplayable card: darkened.
  final bool dimmed;

  /// Playable card: slightly raised.
  final bool raised;

  @override
  Widget build(BuildContext context) {
    final settings = SettingsScope.maybeOf(context)?.settings;
    final style = this.style ?? settings?.cardStyle ?? CardStyle.classic;
    final notation = settings?.cardNotation ?? CardNotation.french;
    final height = width * 1.45;
    final radius = BorderRadius.circular(width * 0.1);
    return Semantics(
      label: cardLabel(card, notation),
      excludeSemantics: true,
      child: Container(
        width: width,
        height: height,
        margin: EdgeInsets.only(bottom: raised ? 10 : 0),
        foregroundDecoration: dimmed
            ? BoxDecoration(
                color: Colors.black.withValues(alpha: 0.35),
                borderRadius: radius,
              )
            : null,
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: raised ? 0.45 : 0.3),
              blurRadius: raised ? 6 : 3,
              offset: Offset(0, raised ? 3 : 1),
            ),
          ],
        ),
        child: style == CardStyle.classic
            ? CustomPaint(painter: CardFacePainter(card, notation: notation))
            : _SimpleFace(
                card: card,
                notation: notation,
                width: width,
                radius: radius,
              ),
      ),
    );
  }
}

/// "Simple" style: large rank and suit, very readable.
class _SimpleFace extends StatelessWidget {
  const _SimpleFace({
    required this.card,
    required this.notation,
    required this.width,
    required this.radius,
  });

  final Card card;
  final CardNotation notation;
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
              '${rankLabel(card.rank, notation)}\n${_suitSymbols[card.suit]}',
              style: TextStyle(
                color: color,
                fontSize: width * 0.26,
                height: 1,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Align(
            alignment: const Alignment(0, 0.35),
            child: Text(
              _suitSymbols[card.suit]!,
              style: TextStyle(color: color, fontSize: width * 0.5),
            ),
          ),
        ],
      ),
    );
  }
}

/// The back of a card.
class CardBack extends StatelessWidget {
  const CardBack({
    super.key,
    this.width = 26,
    this.color = const Color(0xFF1A237E),
  });

  final double width;
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: width * 1.45,
    child: CustomPaint(painter: CardBackPainter(color)),
  );
}
