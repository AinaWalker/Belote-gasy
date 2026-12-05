import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;

/// Flutter ships no built-in translations for Malagasy (`mg`).
/// For the widgets' internal texts (system buttons, accessibility…), French is
/// used when the app is in Malagasy.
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

/// Delegates to pass to `MaterialApp.localizationsDelegates`, in addition to
/// the app's own.
const malagasyFallbackDelegates = <LocalizationsDelegate<Object>>[
  MalagasyMaterialFallback(),
  MalagasyCupertinoFallback(),
  MalagasyWidgetsFallback(),
];
