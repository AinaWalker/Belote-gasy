import 'package:belote_engine/belote_engine.dart';

import '../l10n/gen/app_localizations.dart';

/// Display names of engine concepts, in the chosen language.
String modeName(AppLocalizations l10n, GameMode mode) => switch (mode) {
      GameMode.clubs => l10n.modeClubs,
      GameMode.diamonds => l10n.modeDiamonds,
      GameMode.hearts => l10n.modeHearts,
      GameMode.spades => l10n.modeSpades,
      GameMode.noTrumps => l10n.modeNoTrumps,
      GameMode.allTrumps => l10n.modeAllTrumps,
    };

String seatName(AppLocalizations l10n, Seat seat) => switch (seat) {
      Seat.south => l10n.you,
      Seat.north => l10n.partner,
      Seat.west => l10n.west,
      Seat.east => l10n.east,
    };

String teamName(AppLocalizations l10n, Team team) =>
    team == Team.ns ? l10n.us : l10n.them;

String bidLabel(AppLocalizations l10n, BidAction action) => switch (action) {
      Announce(:final mode) => modeName(l10n, mode),
      Accept() => l10n.accept,
      Double(:final target) =>
        l10n.actionOnMode(l10n.doubleLabel, modeName(l10n, target)),
      Redouble(:final target) =>
        l10n.actionOnMode(l10n.redoubleLabel, modeName(l10n, target)),
    };

String multiplierLabel(Multiplier multiplier) => switch (multiplier) {
      Multiplier.normal => '',
      Multiplier.doubled => ' ×2',
      Multiplier.redoubled => ' ×4',
    };

/// "Cœur ×2 · Nous" (Hearts ×2 · Us)
String contractLabel(AppLocalizations l10n, BidResult contract) =>
    '${modeName(l10n, contract.mode)}${multiplierLabel(contract.multiplier)}'
    ' · ${teamName(l10n, contract.announcer)}';
