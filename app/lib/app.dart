import 'package:flutter/material.dart';

import 'game/table_controller.dart';
import 'l10n/gen/app_localizations.dart';
import 'l10n/malagasy_fallback.dart';
import 'ui/table_screen.dart';

class BeloteGasyApp extends StatefulWidget {
  const BeloteGasyApp(
      {super.key, required this.controller, this.initialLocale});

  final TableController controller;

  /// Langue au démarrage. Par défaut : celle du téléphone si elle est
  /// proposée (français ou malgache), sinon le français.
  final Locale? initialLocale;

  @override
  State<BeloteGasyApp> createState() => _BeloteGasyAppState();
}

class _BeloteGasyAppState extends State<BeloteGasyApp> {
  late Locale? _locale = widget.initialLocale;

  void _toggleLanguage(Locale current) {
    setState(() {
      _locale = current.languageCode == 'mg'
          ? const Locale('fr')
          : const Locale('mg');
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      locale: _locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        ...AppLocalizations.localizationsDelegates,
        ...malagasyFallbackDelegates,
      ],
      localeResolutionCallback: (device, supported) {
        for (final locale in supported) {
          if (locale.languageCode == device?.languageCode) return locale;
        }
        return const Locale('fr');
      },
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1B5E20)),
        useMaterial3: true,
      ),
      home: Builder(
        builder: (context) => TableScreen(
          controller: widget.controller,
          onToggleLanguage: () =>
              _toggleLanguage(Localizations.localeOf(context)),
        ),
      ),
    );
  }
}
