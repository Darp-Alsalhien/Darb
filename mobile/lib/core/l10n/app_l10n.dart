import '../../l10n/app_localizations.dart';

/// Holds the active [AppLocalizations] so Cubits can emit localized fallbacks
/// without depending on a [BuildContext].
final class AppL10n {
  AppL10n._();

  static AppLocalizations? current;

  static String text(String Function(AppLocalizations l10n) pick, String fallback) {
    final l10n = current;
    if (l10n == null) return fallback;
    return pick(l10n);
  }
}
