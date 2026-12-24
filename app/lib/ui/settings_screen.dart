import 'package:belote_engine/belote_engine.dart' show Card, Rank, Suit;
import 'package:material_ui/material_ui.dart' hide Card;

import '../l10n/gen/app_localizations.dart';
import '../settings/settings.dart';
import 'playing_card.dart';

/// Settings screen: a preview of the table, then appearance, game and
/// language, each on its own card.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = SettingsScope.of(context);
    final s = controller.settings;
    void set(AppSettings next) => controller.update(next);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
      appBar: AppBar(
        title: Text(l10n.settingsTitle),
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
      ),
      // Keeps the end of the list above the phone's navigation bar.
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            _Preview(settings: s),
            _Group(
              icon: Icons.palette_outlined,
              title: l10n.sectionAppearance,
              children: [
                _Label(l10n.tableColorLabel),
                _ColorChoices<TableColor>(
                  keyPrefix: 'table-color',
                  values: TableColor.values,
                  selected: s.tableColor,
                  colorOf: (c) => c.color,
                  nameOf: (c) => _tableColorName(l10n, c),
                  onSelected: (c) => set(s.copyWith(tableColor: c)),
                ),
                _Label(l10n.cardBackLabel),
                _ColorChoices<CardBackColor>(
                  keyPrefix: 'card-back',
                  values: CardBackColor.values,
                  selected: s.cardBack,
                  colorOf: (c) => c.color,
                  nameOf: (c) => _cardBackName(l10n, c),
                  onSelected: (c) => set(s.copyWith(cardBack: c)),
                ),
                _Label(l10n.cardStyleLabel),
                Row(
                  children: [
                    for (final style in CardStyle.values) ...[
                      if (style != CardStyle.values.first)
                        const SizedBox(width: 12),
                      Expanded(
                        child: _StyleTile(
                          style: style,
                          label: switch (style) {
                            CardStyle.classic => l10n.cardStyleClassic,
                            CardStyle.simple => l10n.cardStyleSimple,
                          },
                          selected: s.cardStyle == style,
                          onTap: () => set(s.copyWith(cardStyle: style)),
                        ),
                      ),
                    ],
                  ],
                ),
                _Label(l10n.cardNotationLabel),
                _Choices<CardNotation>(
                  values: CardNotation.values,
                  selected: s.cardNotation,
                  labelOf: (v) => switch (v) {
                    CardNotation.french => 'R D V',
                    CardNotation.english => 'K Q J',
                  },
                  onSelected: (v) => set(s.copyWith(cardNotation: v)),
                ),
              ],
            ),
            _Group(
              icon: Icons.style_outlined,
              title: l10n.sectionGame,
              children: [
                _Label(l10n.difficultyLabel),
                _Choices<Difficulty>(
                  values: Difficulty.values,
                  selected: s.difficulty,
                  labelOf: (v) => switch (v) {
                    Difficulty.easy => l10n.difficultyEasy,
                    Difficulty.medium => l10n.difficultyMedium,
                    Difficulty.hard => l10n.difficultyHard,
                  },
                  onSelected: (v) => set(s.copyWith(difficulty: v)),
                ),
                _Label(l10n.speedLabel),
                _Choices<GameSpeed>(
                  values: GameSpeed.values,
                  selected: s.speed,
                  labelOf: (v) => switch (v) {
                    GameSpeed.slow => l10n.speedSlow,
                    GameSpeed.normal => l10n.speedNormal,
                    GameSpeed.fast => l10n.speedFast,
                  },
                  onSelected: (v) => set(s.copyWith(speed: v)),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  key: const Key('sort-hand'),
                  contentPadding: EdgeInsets.zero,
                  secondary: const Icon(Icons.sort),
                  title: Text(l10n.sortHandLabel),
                  subtitle: Text(l10n.sortHandHint),
                  value: s.sortHand,
                  onChanged: (v) => set(s.copyWith(sortHand: v)),
                ),
              ],
            ),
            _Group(
              icon: Icons.translate,
              title: l10n.languageLabel,
              children: [
                const SizedBox(height: 4),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<String>(
                    showSelectedIcon: false,
                    emptySelectionAllowed: true,
                    segments: const [
                      ButtonSegment(value: 'fr', label: Text('Français')),
                      ButtonSegment(value: 'mg', label: Text('Malagasy')),
                    ],
                    selected: {?s.languageCode},
                    onSelectionChanged: (codes) {
                      if (codes.isEmpty) return;
                      set(s.copyWith(languageCode: codes.single));
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static String _tableColorName(AppLocalizations l10n, TableColor c) =>
      switch (c) {
        TableColor.green => l10n.colorGreen,
        TableColor.blue => l10n.colorBlue,
        TableColor.red => l10n.colorRed,
        TableColor.purple => l10n.colorPurple,
        TableColor.brown => l10n.colorBrown,
      };

  static String _cardBackName(AppLocalizations l10n, CardBackColor c) =>
      switch (c) {
        CardBackColor.blue => l10n.colorBlue,
        CardBackColor.red => l10n.colorRed,
        CardBackColor.green => l10n.colorGreen,
        CardBackColor.black => l10n.colorBlack,
      };
}

/// What the table looks like with the current choices.
class _Preview extends StatelessWidget {
  const _Preview({required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final felt = settings.tableColor.color;
    return AnimatedContainer(
      key: const Key('settings-preview'),
      duration: const Duration(milliseconds: 250),
      height: 112,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: RadialGradient(
          radius: 1.2,
          colors: [
            Color.lerp(felt, Colors.white, 0.18)!,
            felt,
            Color.lerp(felt, Colors.black, 0.45)!,
          ],
          stops: const [0, 0.55, 1],
        ),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 3)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CardBack(width: 46, color: settings.cardBack.color),
          const SizedBox(width: 10),
          CardBack(width: 46, color: settings.cardBack.color),
          const SizedBox(width: 22),
          const PlayingCardView(Card(Suit.hearts, Rank.jack), width: 52),
          const SizedBox(width: 8),
          const PlayingCardView(Card(Suit.spades, Rank.ace), width: 52),
        ],
      ),
    );
  }
}

/// A group of settings on its own card, with an icon and a title.
class _Group extends StatelessWidget {
  const _Group({
    required this.icon,
    required this.title,
    required this.children,
  });

  final IconData icon;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // A Material, not a decorated box, so the switch's ink stays visible.
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: scheme.primaryContainer,
                    child: Icon(
                      icon,
                      size: 18,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 14, bottom: 8),
    child: Text(
      text,
      style: Theme.of(context).textTheme.labelLarge
          ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
    ),
  );
}

/// One choice among a few, as a segmented button across the card.
class _Choices<T> extends StatelessWidget {
  const _Choices({
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
  });

  final List<T> values;
  final T selected;
  final String Function(T) labelOf;
  final void Function(T) onSelected;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: SegmentedButton<T>(
      showSelectedIcon: false,
      segments: [
        for (final v in values)
          ButtonSegment(
            value: v,
            label: Text(labelOf(v), maxLines: 1, overflow: TextOverflow.fade),
          ),
      ],
      selected: {selected},
      onSelectionChanged: (choice) => onSelected(choice.single),
    ),
  );
}

/// A card style to pick, shown with a card drawn in it.
class _StyleTile extends StatelessWidget {
  const _StyleTile({
    required this.style,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final CardStyle style;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? scheme.secondaryContainer : scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          key: Key('card-style-${style.name}'),
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    PlayingCardView(
                      const Card(Suit.diamonds, Rank.king),
                      width: 34,
                      style: style,
                    ),
                    const SizedBox(width: 4),
                    PlayingCardView(
                      const Card(Suit.clubs, Rank.ten),
                      width: 34,
                      style: style,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ColorChoices<T extends Enum> extends StatelessWidget {
  const _ColorChoices({
    required this.keyPrefix,
    required this.values,
    required this.selected,
    required this.colorOf,
    required this.nameOf,
    required this.onSelected,
  });

  final String keyPrefix;
  final List<T> values;
  final T selected;
  final Color Function(T) colorOf;
  final String Function(T) nameOf;
  final void Function(T) onSelected;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 12,
    runSpacing: 8,
    children: [
      for (final v in values)
        Semantics(
          label: nameOf(v),
          selected: v == selected,
          button: true,
          child: GestureDetector(
            key: Key('$keyPrefix-${v.name}'),
            onTap: () => onSelected(v),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: colorOf(v),
                shape: BoxShape.circle,
                border: Border.all(
                  color: v == selected ? Colors.amber : Colors.black26,
                  width: v == selected ? 4 : 1,
                ),
              ),
              child: v == selected
                  ? const Icon(Icons.check, color: Colors.white)
                  : null,
            ),
          ),
        ),
    ],
  );
}
