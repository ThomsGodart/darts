import 'package:flutter/widgets.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

extension L10n on BuildContext {
  /// The app's texts in the language in use: `context.l10n.appTitle`.
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// The language the app speaks for a [device] locale: French for any
/// French, English for everything else (ADR 0011).
Locale resolveLocale(Locale? device) =>
    device?.languageCode == 'fr' ? const Locale('fr') : const Locale('en');
