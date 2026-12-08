import 'package:intl/intl.dart';

import '../l10n/l10n.dart';

String _decimals(double value, int digits, AppLocalizations l10n) =>
    NumberFormat.decimalPatternDigits(
      locale: l10n.localeName,
      decimalDigits: digits,
    ).format(value);

/// A three-dart average as shown everywhere: "45.2" ("45,2" in French), or
/// "–" before any dart.
String averageLabel(double? average, AppLocalizations l10n) =>
    average == null ? '–' : _decimals(average, 1, l10n);

/// An MPR as shown everywhere: "3.00" ("3,00" in French), or "–" before any
/// dart.
String mprLabel(double? mpr, AppLocalizations l10n) =>
    mpr == null ? '–' : _decimals(mpr, 2, l10n);
