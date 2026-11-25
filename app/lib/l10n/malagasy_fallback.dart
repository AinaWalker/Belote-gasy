import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

/// Flutter ne fournit pas de traductions intégrées pour le malgache (`mg`).
/// Pour les textes internes des widgets (boutons système, accessibilité…),
/// on utilise le français quand l'application est en malgache.
const _fallback = Locale('fr');

bool _isMalagasy(Locale locale) => locale.languageCode == 'mg';

class MalagasyMaterialFallback
    extends LocalizationsDelegate<MaterialLocalizations> {
  const MalagasyMaterialFallback();

  @override
  bool isSupported(Locale locale) => _isMalagasy(locale);

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      GlobalMaterialLocalizations.delegate.load(_fallback);

  @override
  bool shouldReload(MalagasyMaterialFallback old) => false;
}

class MalagasyCupertinoFallback
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const MalagasyCupertinoFallback();

  @override
  bool isSupported(Locale locale) => _isMalagasy(locale);

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      GlobalCupertinoLocalizations.delegate.load(_fallback);

  @override
  bool shouldReload(MalagasyCupertinoFallback old) => false;
}

class MalagasyWidgetsFallback
    extends LocalizationsDelegate<WidgetsLocalizations> {
  const MalagasyWidgetsFallback();

  @override
  bool isSupported(Locale locale) => _isMalagasy(locale);

  @override
  Future<WidgetsLocalizations> load(Locale locale) =>
      GlobalWidgetsLocalizations.delegate.load(_fallback);

  @override
  bool shouldReload(MalagasyWidgetsFallback old) => false;
}

/// Délégués à donner à `MaterialApp.localizationsDelegates`, en plus de ceux
/// de l'application.
const malagasyFallbackDelegates = <LocalizationsDelegate<Object>>[
  MalagasyMaterialFallback(),
  MalagasyCupertinoFallback(),
  MalagasyWidgetsFallback(),
];
