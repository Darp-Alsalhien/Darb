import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Bundled OFL display faces. Body text stays on the platform font.
abstract final class DarbFonts {
  static const String cormorant = 'Cormorant';
  static const String notoNaskhArabic = 'NotoNaskhArabic';

  static const List<String> displayFallback = [notoNaskhArabic];

  /// Variable `wght` axis matching [weight], so the outline actually changes.
  static List<FontVariation> wght(FontWeight weight) => [
        FontVariation('wght', weight.value.toDouble()),
      ];

  /// Registers the SIL Open Font License texts with [LicenseRegistry].
  static void registerLicenses() {
    LicenseRegistry.addLicense(() async* {
      final cormorantLicense =
          await rootBundle.loadString('assets/fonts/Cormorant-OFL.txt');
      yield LicenseEntryWithLineBreaks(const ['Cormorant'], cormorantLicense);
      final naskhLicense =
          await rootBundle.loadString('assets/fonts/NotoNaskhArabic-OFL.txt');
      yield LicenseEntryWithLineBreaks(
        const ['NotoNaskhArabic'],
        naskhLicense,
      );
    });
  }
}
