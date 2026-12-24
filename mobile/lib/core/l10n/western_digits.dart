import 'package:intl/intl.dart';

/// Uses Western digits (0-9) for dates formatted in the Arabic locale, while
/// keeping localized month and weekday names. Covers Material and Cupertino
/// date and time pickers because they create their [DateFormat]s lazily.
void useWesternDigitsInArabic() {
  DateFormat.useNativeDigitsByDefaultFor('ar', false);
}
