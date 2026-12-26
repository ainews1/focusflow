import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:focusflow/app/di/injection.dart';
import 'package:focusflow/l10n/app_localizations.dart';

export 'package:focusflow/l10n/app_localizations.dart';

/// A language the whole UI is translated into.
class AppLanguage {
  const AppLanguage(this.code, this.nativeName, this.englishName);

  final String code;
  final String nativeName;
  final String englishName;

  Locale get locale => Locale(code);
}

/// The languages offered to the user. The first one is the fallback for
/// devices set to anything else.
///
/// `assets/l10n` holds more files than this; those are only partly translated.
const appLanguages = [
  AppLanguage('en', 'English', 'English'),
  AppLanguage('de', 'Deutsch', 'German'),
  AppLanguage('es', 'Español', 'Spanish'),
  AppLanguage('fr', 'Français', 'French'),
  AppLanguage('it', 'Italiano', 'Italian'),
  AppLanguage('lv', 'Latviešu', 'Latvian'),
  AppLanguage('lt', 'Lietuvių', 'Lithuanian'),
  AppLanguage('nl', 'Nederlands', 'Dutch'),
  AppLanguage('nb', 'Norsk', 'Norwegian'),
  AppLanguage('ru', 'Русский', 'Russian'),
  AppLanguage('sa', 'संस्कृतम्', 'Sanskrit'),
  AppLanguage('zh', '中文', 'Chinese (Simplified)'),
];

final List<Locale> appLocales = [for (final l in appLanguages) l.locale];

const appLocalizationsDelegates = <LocalizationsDelegate<dynamic>>[
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
  _SanskritFallback<MaterialLocalizations>(
    GlobalMaterialLocalizations.delegate,
  ),
  _SanskritFallback<WidgetsLocalizations>(GlobalWidgetsLocalizations.delegate),
  _SanskritFallback<CupertinoLocalizations>(
    GlobalCupertinoLocalizations.delegate,
  ),
];

/// Flutter ships no Sanskrit for its own widgets (date picker, tooltips) or for
/// dates. Hindi is the closest it has.
class _SanskritFallback<T> extends LocalizationsDelegate<T> {
  const _SanskritFallback(this._inner);

  final LocalizationsDelegate<T> _inner;

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'sa';

  @override
  Future<T> load(Locale locale) => _inner.load(const Locale('hi'));

  @override
  bool shouldReload(_SanskritFallback<T> old) => false;
}

/// Picks the UI language from the device's list. Devices may report Norwegian
/// as `no` or `nn`; the app has one Norwegian, `nb`.
Locale resolveAppLocale(List<Locale>? preferred, Iterable<Locale> supported) =>
    basicLocaleListResolution(
      [
        for (final l in preferred ?? const <Locale>[])
          l.languageCode == 'no' || l.languageCode == 'nn'
              ? const Locale('nb')
              : l,
      ],
      supported,
    );

/// Strings for code that has no [BuildContext], such as API errors. The app
/// widget keeps this on the language being shown.
AppLocalizations currentL10n = _english;

final AppLocalizations _english = lookupAppLocalizations(const Locale('en'));

/// The language being shown.
AppLanguage get currentLanguage => appLanguages.firstWhere(
      (l) => l.code == currentL10n.localeName,
      orElse: () => appLanguages.first,
    );

extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this) ?? _english;

  /// Locale name to pass to `DateFormat`.
  String get dateLocale {
    final locale = Localizations.localeOf(this);
    return locale.languageCode == 'sa' ? 'hi' : locale.toString();
  }
}

/// The language the user picked, or null to follow the device.
final localeProvider =
    NotifierProvider<LocaleController, Locale?>(LocaleController.new);

class LocaleController extends Notifier<Locale?> {
  static const _key = 'app_locale';

  @override
  Locale? build() {
    final code = getIt<SharedPreferences>().getString(_key);
    return appLanguages.any((l) => l.code == code) ? Locale(code!) : null;
  }

  Future<void> select(Locale? locale) async {
    state = locale;
    final prefs = getIt<SharedPreferences>();
    if (locale == null) {
      await prefs.remove(_key);
    } else {
      await prefs.setString(_key, locale.languageCode);
    }
  }
}
