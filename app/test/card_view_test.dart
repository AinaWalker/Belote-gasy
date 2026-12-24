import 'package:belote_gasy/settings/settings.dart';
import 'package:belote_gasy/ui/cards/card_back_painter.dart';
import 'package:belote_gasy/ui/cards/card_face_painter.dart';
import 'package:belote_gasy/ui/playing_card.dart';
import 'package:material_ui/material_ui.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';
import 'package:belote_engine/belote_engine.dart';

Widget withStyle(
  CardStyle style,
  Widget child, {
  CardNotation notation = CardNotation.french,
}) => Directionality(
  textDirection: TextDirection.ltr,
  child: SettingsScope(
    controller: SettingsController.inMemory(
      AppSettings(cardStyle: style, cardNotation: notation),
    ),
    child: Center(child: child),
  ),
);

bool paintsWith<T extends CustomPainter>(WidgetTester tester) => tester
    .widgetList<CustomPaint>(find.byType(CustomPaint))
    .any((p) => p.painter is T);

void main() {
  testWidgets('classic style: the card is drawn (court figures, pips)', (
    tester,
  ) async {
    await tester.pumpWidget(
      withStyle(
        CardStyle.classic,
        const PlayingCardView(Card(Suit.hearts, Rank.king)),
      ),
    );
    expect(paintsWith<CardFacePainter>(tester), isTrue);
  });

  testWidgets('simple style: the card stays plain', (tester) async {
    await tester.pumpWidget(
      withStyle(
        CardStyle.simple,
        const PlayingCardView(Card(Suit.hearts, Rank.king)),
      ),
    );
    expect(paintsWith<CardFacePainter>(tester), isFalse);
    expect(find.textContaining('R'), findsWidgets);
  });

  testWidgets('card backs use the chosen colour', (tester) async {
    await tester.pumpWidget(
      withStyle(CardStyle.classic, const CardBack(color: Color(0xFFB71C1C))),
    );
    final painter = tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((p) => p.painter)
        .whereType<CardBackPainter>()
        .single;
    expect(painter.color, const Color(0xFFB71C1C));
  });

  testWidgets('each card has a readable accessibility label', (tester) async {
    await tester.pumpWidget(
      withStyle(
        CardStyle.classic,
        const PlayingCardView(Card(Suit.spades, Rank.ten)),
      ),
    );
    expect(find.bySemanticsLabel('10♠'), findsOneWidget);
  });

  test('court cards read R D V in French notation, K Q J in English', () {
    expect(rankLabel(Rank.king, CardNotation.french), 'R');
    expect(rankLabel(Rank.queen, CardNotation.french), 'D');
    expect(rankLabel(Rank.jack, CardNotation.french), 'V');
    expect(rankLabel(Rank.king, CardNotation.english), 'K');
    expect(rankLabel(Rank.queen, CardNotation.english), 'Q');
    expect(rankLabel(Rank.jack, CardNotation.english), 'J');
    for (final notation in CardNotation.values) {
      expect(rankLabel(Rank.ace, notation), 'A');
      expect(rankLabel(Rank.ten, notation), '10');
    }
  });

  testWidgets('simple style follows the chosen notation', (tester) async {
    await tester.pumpWidget(
      withStyle(
        CardStyle.simple,
        const PlayingCardView(Card(Suit.hearts, Rank.queen)),
        notation: CardNotation.english,
      ),
    );
    expect(find.textContaining('Q'), findsOneWidget);
    expect(find.textContaining('D'), findsNothing);
    expect(find.bySemanticsLabel('Q♥'), findsOneWidget);
  });

  testWidgets('classic style follows the chosen notation', (tester) async {
    await tester.pumpWidget(
      withStyle(
        CardStyle.classic,
        const PlayingCardView(Card(Suit.clubs, Rank.jack)),
        notation: CardNotation.english,
      ),
    );
    final painter = tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((p) => p.painter)
        .whereType<CardFacePainter>()
        .single;
    expect(painter.notation, CardNotation.english);
    expect(find.bySemanticsLabel('J♣'), findsOneWidget);
  });
}
