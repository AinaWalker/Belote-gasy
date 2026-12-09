import 'package:material_ui/material_ui.dart' hide Card;
import 'package:belote_engine/belote_engine.dart';

import '../l10n/gen/app_localizations.dart';
import '../settings/settings.dart';
import 'dealer_chip.dart';
import 'labels.dart';
import 'playing_card.dart';

/// A tutorial lesson: a title, a picture and a text.
class _Lesson {
  const _Lesson(this.id, this.title, this.body, [this.picture]);

  /// Stable name, used in widget keys.
  final String id;
  final String title;
  final String body;
  final Widget? picture;
}

/// A chapter of the tutorial: a few lessons on one topic.
class _Chapter {
  const _Chapter(this.title, this.icon, this.lessons);

  final String title;
  final IconData icon;
  final List<_Lesson> lessons;
}

List<_Chapter> _chapters(AppLocalizations l10n) => [
  _Chapter(l10n.chapterBasics, Icons.school_outlined, [
    _Lesson(
      'goal',
      l10n.lessonGoalTitle,
      l10n.lessonGoalBody,
      const _SeatsPicture(),
    ),
    _Lesson(
      'cards',
      l10n.lessonCardsTitle,
      l10n.lessonCardsBody,
      const _RanksPicture(),
    ),
    _Lesson(
      'deal',
      l10n.lessonDealTitle,
      l10n.lessonDealBody,
      const _DealPicture(),
    ),
  ]),
  _Chapter(l10n.chapterBidding, Icons.campaign_outlined, [
    _Lesson(
      'modes',
      l10n.lessonModesTitle,
      l10n.lessonModesBody,
      const _ModesPicture(),
    ),
    _Lesson('bid', l10n.lessonBidTitle, l10n.lessonBidBody),
    _Lesson('double', l10n.lessonDoubleTitle, l10n.lessonDoubleBody),
    _Lesson('lock', l10n.lessonLockTitle, l10n.lessonLockBody),
  ]),
  _Chapter(l10n.chapterPlay, Icons.back_hand_outlined, [
    _Lesson(
      'play',
      l10n.lessonPlayTitle,
      l10n.lessonPlayBody,
      const _PlayablePicture(),
    ),
    _Lesson('trump', l10n.lessonTrumpTitle, l10n.lessonTrumpBody),
    _Lesson('higher', l10n.lessonHigherTitle, l10n.lessonHigherBody),
    _Lesson(
      'trick-winner',
      l10n.lessonTrickWinnerTitle,
      l10n.lessonTrickWinnerBody,
      const _TrickPicture(),
    ),
  ]),
  _Chapter(l10n.chapterScoring, Icons.calculate_outlined, [
    _Lesson(
      'values',
      l10n.lessonValuesTitle,
      l10n.lessonValuesBody,
      const _ValuesPicture(),
    ),
    _Lesson('totals', l10n.lessonTotalsTitle, l10n.lessonTotalsBody),
    _Lesson('score', l10n.lessonScoreTitle, l10n.lessonScoreBody),
    _Lesson('split', l10n.lessonSplitTitle, l10n.lessonSplitBody),
    _Lesson(
      'capot',
      l10n.lessonCapotTitle,
      l10n.lessonCapotBody,
      const _CapotPicture(),
    ),
  ]),
  _Chapter(l10n.chapterMatch, Icons.emoji_events_outlined, [
    _Lesson('match-end', l10n.lessonMatchEndTitle, l10n.lessonMatchEndBody),
  ]),
];

const _amber = Color(0xFFFFC107);

/// Beginner tutorial: the chapters and their lessons.
class TutorialScreen extends StatelessWidget {
  const TutorialScreen({super.key});

  void _open(BuildContext context, int index) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => _LessonPager(start: index)));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final chapters = _chapters(l10n);
    final felt = SettingsScope.of(context).settings.tableColor.color;
    // Lessons are numbered across chapters for the pager.
    final firsts = <int>[];
    var count = 0;
    for (final chapter in chapters) {
      firsts.add(count);
      count += chapter.lessons.length;
    }
    return Scaffold(
      key: const Key('tutorial'),
      backgroundColor: Color.lerp(felt, Colors.black, 0.55),
      appBar: AppBar(
        title: Text(l10n.learn),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
      ),
      // Keeps the end of the list above the phone's navigation bar.
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            Text(
              l10n.tutorialIntro,
              style: const TextStyle(color: Colors.white70, fontSize: 15),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              key: const Key('tutorial-start'),
              onPressed: () => _open(context, 0),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                backgroundColor: _amber,
                foregroundColor: Colors.black,
              ),
              icon: const Icon(Icons.menu_book_rounded),
              label: Text(l10n.tutorialStart),
            ),
            const SizedBox(height: 8),
            for (final (i, chapter) in chapters.indexed)
              _ChapterCard(
                number: i + 1,
                chapter: chapter,
                firstIndex: firsts[i],
                onOpen: (index) => _open(context, index),
              ),
          ],
        ),
      ),
    );
  }
}

class _ChapterCard extends StatelessWidget {
  const _ChapterCard({
    required this.number,
    required this.chapter,
    required this.firstIndex,
    required this.onOpen,
  });

  final int number;
  final _Chapter chapter;

  /// Index of the chapter's first lesson among all lessons.
  final int firstIndex;
  final void Function(int index) onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // A Material, so the lessons' ink shows on the card.
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Material(
        color: Colors.white.withValues(alpha: 0.08),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Colors.white24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: _amber,
                    foregroundColor: Colors.black,
                    child: Icon(chapter.icon, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$number. ${chapter.title}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          l10n.lessonsCount(chapter.lessons.length),
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            for (final (i, lesson) in chapter.lessons.indexed)
              ListTile(
                key: Key('lesson-${lesson.id}'),
                onTap: () => onOpen(firstIndex + i),
                dense: true,
                textColor: Colors.white,
                iconColor: Colors.white54,
                contentPadding: const EdgeInsets.symmetric(horizontal: 18),
                title: Text(lesson.title, style: const TextStyle(fontSize: 15)),
                trailing: const Icon(Icons.chevron_right),
              ),
            const SizedBox(height: 6),
          ],
        ),
      ),
    );
  }
}

/// The lessons, page by page, from [start] to the end.
class _LessonPager extends StatefulWidget {
  const _LessonPager({required this.start});

  final int start;

  @override
  State<_LessonPager> createState() => _LessonPagerState();
}

class _LessonPagerState extends State<_LessonPager> {
  late final _pages = PageController(initialPage: widget.start);
  late int _index = widget.start;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int page) => _pages.animateToPage(
    page,
    duration: const Duration(milliseconds: 300),
    curve: Curves.easeOut,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final chapters = _chapters(l10n);
    final lessons = [
      for (final chapter in chapters)
        for (final lesson in chapter.lessons) (chapter, lesson),
    ];
    final felt = SettingsScope.of(context).settings.tableColor.color;
    final last = _index == lessons.length - 1;
    final (chapter, _) = lessons[_index];
    return Scaffold(
      key: const Key('tutorial-lessons'),
      backgroundColor: Color.lerp(felt, Colors.black, 0.55),
      appBar: AppBar(
        title: Text(chapter.title),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${_index + 1} / ${lessons.length}',
                style: const TextStyle(color: Colors.white70),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Progress through the whole tutorial.
          LinearProgressIndicator(
            value: (_index + 1) / lessons.length,
            minHeight: 3,
            color: _amber,
            backgroundColor: Colors.white12,
          ),
          Expanded(
            child: PageView(
              controller: _pages,
              onPageChanged: (i) => setState(() => _index = i),
              children: [
                for (final (_, lesson) in lessons)
                  SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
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
                    width: 120,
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
                  const Spacer(),
                  SizedBox(
                    width: 120,
                    child: FilledButton(
                      key: Key(last ? 'tutorial-done' : 'tutorial-next'),
                      onPressed: last
                          ? () => Navigator.of(context).pop()
                          : () => _go(_index + 1),
                      style: FilledButton.styleFrom(
                        backgroundColor: _amber,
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

/// A trick won by a small trump (lesson "who wins the trick").
class _TrickPicture extends StatelessWidget {
  const _TrickPicture();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget play(Seat seat, Card card, {bool winner = false}) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: winner ? _amber : Colors.transparent,
              width: 2,
            ),
          ),
          child: PlayingCardView(card, width: 44),
        ),
        const SizedBox(height: 4),
        _pill(seatName(l10n, seat), highlight: winner),
      ],
    );
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        children: [
          _pill(l10n.trumpIs(modeName(l10n, GameMode.spades))),
          const SizedBox(height: 10),
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              play(Seat.south, const Card(Suit.diamonds, Rank.ten)),
              const SizedBox(width: 6),
              play(Seat.east, const Card(Suit.diamonds, Rank.ace)),
              const SizedBox(width: 6),
              play(
                Seat.north,
                const Card(Suit.spades, Rank.seven),
                winner: true,
              ),
              const SizedBox(width: 6),
              play(Seat.west, const Card(Suit.diamonds, Rank.king)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Card values, in trump and not in trump.
class _ValuesPicture extends StatelessWidget {
  const _ValuesPicture();

  static const _trump = [
    (Rank.jack, 20), (Rank.nine, 14), (Rank.ace, 11), (Rank.ten, 10), //
    (Rank.king, 4), (Rank.queen, 3), (Rank.eight, 0), (Rank.seven, 0),
  ];
  static const _normal = [
    (Rank.ace, 11), (Rank.ten, 10), (Rank.king, 4), (Rank.queen, 3), //
    (Rank.jack, 2), (Rank.nine, 0), (Rank.eight, 0), (Rank.seven, 0),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget row(String label, Suit suit, List<(Rank, int)> values, int total) =>
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$label · $total',
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (rank, points) in values)
                  Padding(
                    padding: const EdgeInsets.only(right: 3),
                    child: Column(
                      children: [
                        PlayingCardView(Card(suit, rank), width: 34),
                        const SizedBox(height: 4),
                        Text(
                          '$points',
                          style: TextStyle(
                            color: points == 0 ? Colors.white38 : _amber,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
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
          row(l10n.trumpOrder, Suit.spades, _trump, 62),
          const SizedBox(height: 14),
          row(l10n.normalOrder, Suit.hearts, _normal, 30),
          const SizedBox(height: 12),
          _pill(l10n.lastTrickBonus, highlight: true),
        ],
      ),
    );
  }
}
