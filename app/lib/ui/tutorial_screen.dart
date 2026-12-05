import 'package:material_ui/material_ui.dart' hide Card;
import 'package:belote_engine/belote_engine.dart';

import '../l10n/gen/app_localizations.dart';
import '../settings/settings.dart';
import 'dealer_chip.dart';
import 'labels.dart';
import 'playing_card.dart';

/// A tutorial lesson: a title, a picture and a text.
class _Lesson {
  const _Lesson(this.title, this.body, [this.picture]);

  final String title;
  final String body;
  final Widget? picture;
}

/// Beginner tutorial, page by page.
class TutorialScreen extends StatefulWidget {
  const TutorialScreen({super.key});

  @override
  State<TutorialScreen> createState() => _TutorialScreenState();
}

class _TutorialScreenState extends State<TutorialScreen> {
  final _pages = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  List<_Lesson> _lessons(AppLocalizations l10n) => [
    _Lesson(l10n.lessonGoalTitle, l10n.lessonGoalBody, const _SeatsPicture()),
    _Lesson(l10n.lessonCardsTitle, l10n.lessonCardsBody, const _RanksPicture()),
    _Lesson(l10n.lessonDealTitle, l10n.lessonDealBody, const _DealPicture()),
    _Lesson(l10n.lessonBidTitle, l10n.lessonBidBody, const _ModesPicture()),
    _Lesson(
      l10n.lessonPlayTitle,
      l10n.lessonPlayBody,
      const _PlayablePicture(),
    ),
    _Lesson(l10n.lessonScoreTitle, l10n.lessonScoreBody),
    _Lesson(l10n.lessonCapotTitle, l10n.lessonCapotBody, const _CapotPicture()),
  ];

  void _go(int page) => _pages.animateToPage(
    page,
    duration: const Duration(milliseconds: 300),
    curve: Curves.easeOut,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lessons = _lessons(l10n);
    final felt = SettingsScope.of(context).settings.tableColor.color;
    final last = _index == lessons.length - 1;
    return Scaffold(
      key: const Key('tutorial'),
      backgroundColor: Color.lerp(felt, Colors.black, 0.55),
      appBar: AppBar(
        title: Text(l10n.learn),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView(
              controller: _pages,
              onPageChanged: (i) => setState(() => _index = i),
              children: [
                for (final lesson in lessons)
                  SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lesson.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (lesson.picture != null) ...[
                          const SizedBox(height: 20),
                          Center(child: lesson.picture),
                        ],
                        const SizedBox(height: 20),
                        Text(
                          lesson.body,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
              child: Row(
                children: [
                  SizedBox(
                    width: 110,
                    child: _index == 0
                        ? null
                        : TextButton(
                            key: const Key('tutorial-previous'),
                            onPressed: () => _go(_index - 1),
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.white70,
                            ),
                            child: Text(l10n.tutorialPrevious),
                          ),
                  ),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < lessons.length; i++)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: i == _index ? 16 : 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: i == _index
                                  ? const Color(0xFFFFC107)
                                  : Colors.white38,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 110,
                    child: FilledButton(
                      key: Key(last ? 'tutorial-done' : 'tutorial-next'),
                      onPressed: last
                          ? () => Navigator.of(context).pop()
                          : () => _go(_index + 1),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFFFC107),
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      child: Text(
                        last ? l10n.tutorialDone : l10n.tutorialNext,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Widget _pill(String text, {bool highlight = false}) => Container(
  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
  decoration: BoxDecoration(
    color: highlight ? const Color(0xFFFFC107) : Colors.black38,
    borderRadius: BorderRadius.circular(12),
  ),
  child: Text(
    text,
    style: TextStyle(
      color: highlight ? Colors.black : Colors.white,
      fontSize: 13,
    ),
  ),
);

/// The 4 seats around the table, partner opposite.
class _SeatsPicture extends StatelessWidget {
  const _SeatsPicture();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      width: 260,
      height: 170,
      child: Stack(
        children: [
          Center(
            child: Container(
              width: 110,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.white10,
                borderRadius: BorderRadius.circular(40),
                border: Border.all(color: Colors.white24),
              ),
              child: const Icon(Icons.rotate_left, color: Colors.white54),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: _pill(seatName(l10n, Seat.north), highlight: true),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: _pill(seatName(l10n, Seat.south), highlight: true),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: _pill(seatName(l10n, Seat.west)),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: _pill(seatName(l10n, Seat.east)),
          ),
        ],
      ),
    );
  }
}

/// Card order, normal then in trump.
class _RanksPicture extends StatelessWidget {
  const _RanksPicture();

  static const _normal = [
    Rank.ace, Rank.ten, Rank.king, Rank.queen, //
    Rank.jack, Rank.nine, Rank.eight, Rank.seven,
  ];
  static const _trump = [
    Rank.jack, Rank.nine, Rank.ace, Rank.ten, //
    Rank.king, Rank.queen, Rank.eight, Rank.seven,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget row(String label, Suit suit, List<Rank> ranks) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 6),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final rank in ranks)
              Padding(
                padding: const EdgeInsets.only(right: 3),
                child: PlayingCardView(Card(suit, rank), width: 34),
              ),
          ],
        ),
      ],
    );
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          row(l10n.normalOrder, Suit.hearts, _normal),
          const SizedBox(height: 14),
          row(l10n.trumpOrder, Suit.spades, _trump),
        ],
      ),
    );
  }
}

/// 5 cards, then 3, and the dealer chip.
class _DealPicture extends StatelessWidget {
  const _DealPicture();

  @override
  Widget build(BuildContext context) {
    final back = SettingsScope.of(context).settings.cardBack.color;
    Widget fan(int n) => SizedBox(
      width: 28 + 10.0 * (n - 1),
      height: 28 * 1.45,
      child: Stack(
        children: [
          for (var i = 0; i < n; i++)
            Positioned(
              left: 10.0 * i,
              child: CardBack(width: 28, color: back),
            ),
        ],
      ),
    );
    const style = TextStyle(
      color: Colors.white,
      fontSize: 22,
      fontWeight: FontWeight.bold,
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const DealerChip(size: 34),
        const SizedBox(width: 20),
        fan(5),
        const Text('  +  ', style: style),
        fan(3),
      ],
    );
  }
}

/// The mode ranking.
class _ModesPicture extends StatelessWidget {
  const _ModesPicture();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      runSpacing: 8,
      children: [
        for (final mode in GameMode.values) ...[
          if (mode != GameMode.clubs)
            const Text('<', style: TextStyle(color: Colors.white70)),
          _pill(modeName(l10n, mode), highlight: mode == GameMode.allTrumps),
        ],
      ],
    );
  }
}

/// Playable (raised) and forbidden (greyed-out) cards.
class _PlayablePicture extends StatelessWidget {
  const _PlayablePicture();

  @override
  Widget build(BuildContext context) => const Row(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      PlayingCardView(Card(Suit.hearts, Rank.ace), width: 48, raised: true),
      SizedBox(width: 6),
      PlayingCardView(Card(Suit.hearts, Rank.nine), width: 48, raised: true),
      SizedBox(width: 6),
      PlayingCardView(Card(Suit.clubs, Rank.king), width: 48, dimmed: true),
      SizedBox(width: 6),
      PlayingCardView(Card(Suit.spades, Rank.ten), width: 48, dimmed: true),
    ],
  );
}

/// A capot: all 8 tricks.
class _CapotPicture extends StatelessWidget {
  const _CapotPicture();

  @override
  Widget build(BuildContext context) => const Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(Icons.emoji_events, color: Color(0xFFFFC107), size: 56),
      SizedBox(width: 12),
      Text(
        '8 / 8',
        style: TextStyle(
          color: Colors.white,
          fontSize: 34,
          fontWeight: FontWeight.w900,
        ),
      ),
    ],
  );
}
