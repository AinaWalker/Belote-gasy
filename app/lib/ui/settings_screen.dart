import 'package:flutter/material.dart';

import '../l10n/gen/app_localizations.dart';
import '../settings/settings.dart';

/// Écran des paramètres : apparence, jeu, langue.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = SettingsScope.of(context);
    final s = controller.settings;
    void set(AppSettings next) => controller.update(next);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Section(l10n.sectionAppearance),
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
          _Choices<CardStyle>(
            values: CardStyle.values,
            selected: s.cardStyle,
            labelOf: (v) => switch (v) {
              CardStyle.classic => l10n.cardStyleClassic,
              CardStyle.simple => l10n.cardStyleSimple,
            },
            onSelected: (v) => set(s.copyWith(cardStyle: v)),
          ),
          _Section(l10n.sectionGame),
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
          SwitchListTile(
            key: const Key('sort-hand'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.sortHandLabel),
            subtitle: Text(l10n.sortHandHint),
            value: s.sortHand,
            onChanged: (v) => set(s.copyWith(sortHand: v)),
          ),
          _Label(l10n.languageLabel),
          Wrap(
            spacing: 8,
            children: [
              for (final (code, name) in const [
                ('fr', 'Français'),
                ('mg', 'Malagasy'),
              ])
                ChoiceChip(
                  label: Text(name),
                  selected: s.languageCode == code,
                  onSelected: (_) => set(s.copyWith(languageCode: code)),
                ),
            ],
          ),
        ],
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

class _Section extends StatelessWidget {
  const _Section(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 4),
        child: Text(text, style: Theme.of(context).textTheme.titleLarge),
      );
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 12, bottom: 6),
        child: Text(text, style: Theme.of(context).textTheme.titleSmall),
      );
}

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
  Widget build(BuildContext context) => Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final v in values)
            ChoiceChip(
              label: Text(labelOf(v)),
              selected: v == selected,
              onSelected: (_) => onSelected(v),
            ),
        ],
      );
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
