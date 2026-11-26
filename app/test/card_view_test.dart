import 'package:belote_gasy/settings/settings.dart';
import 'package:belote_gasy/ui/cards/card_back_painter.dart';
import 'package:belote_gasy/ui/cards/card_face_painter.dart';
import 'package:belote_gasy/ui/playing_card.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';
import 'package:giretra_engine/giretra_engine.dart';

Widget withStyle(CardStyle style, Widget child) => Directionality(
      textDirection: TextDirection.ltr,
      child: SettingsScope(
        controller: SettingsController.inMemory(AppSettings(cardStyle: style)),
        child: Center(child: child),
      ),
    );

bool paintsWith<T extends CustomPainter>(WidgetTester tester) => tester
    .widgetList<CustomPaint>(find.byType(CustomPaint))
    .any((p) => p.painter is T);

void main() {
  testWidgets('style classique : la carte est dessinée (figures, symboles)',
      (tester) async {
    await tester.pumpWidget(withStyle(CardStyle.classic,
        const PlayingCardView(Card(Suit.hearts, Rank.king))));
    expect(paintsWith<CardFacePainter>(tester), isTrue);
  });

  testWidgets('style simple : la carte reste sobre', (tester) async {
    await tester.pumpWidget(withStyle(
        CardStyle.simple, const PlayingCardView(Card(Suit.hearts, Rank.king))));
    expect(paintsWith<CardFacePainter>(tester), isFalse);
    expect(find.textContaining('R'), findsWidgets);
  });

  testWidgets('le dos des cartes utilise la couleur choisie', (tester) async {
    await tester.pumpWidget(
        withStyle(CardStyle.classic, const CardBack(color: Color(0xFFB71C1C))));
    final painter = tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((p) => p.painter)
        .whereType<CardBackPainter>()
        .single;
    expect(painter.color, const Color(0xFFB71C1C));
  });

  testWidgets('chaque carte a un libellé lisible pour l\'accessibilité',
      (tester) async {
    await tester.pumpWidget(withStyle(
        CardStyle.classic, const PlayingCardView(Card(Suit.spades, Rank.ten))));
    expect(find.bySemanticsLabel('10♠'), findsOneWidget);
  });
}
