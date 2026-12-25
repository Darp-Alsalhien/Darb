import 'package:material_ui/material_ui.dart';

/// Width of the widest whitespace-separated word of [text], laid out on one
/// line with [style], [textScaler], [direction] and [locale].
double darbLongestWordWidth({
  required String text,
  required TextStyle style,
  required TextDirection direction,
  required TextScaler textScaler,
  required Locale? locale,
}) {
  var widest = 0.0;
  for (final word in text.split(RegExp(r'\s+'))) {
    if (word.isEmpty) continue;
    final painter = TextPainter(
      text: TextSpan(text: word, style: style),
      maxLines: 1,
      textDirection: direction,
      textScaler: textScaler,
      locale: locale,
    )..layout();
    if (painter.width > widest) widest = painter.width;
    painter.dispose();
  }
  return widest;
}
