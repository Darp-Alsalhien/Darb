import 'package:material_ui/material_ui.dart';

/// Keeps Latin and numeric text left-to-right while aligning it to the reading edge.
class ReadingEdgeText extends StatelessWidget {
  const ReadingEdgeText(
    this.text, {
    super.key,
    this.style,
    this.maxLines = 4,
    this.forceLtr = false,
  });

  final String text;
  final TextStyle? style;
  final int maxLines;
  final bool forceLtr;

  @override
  Widget build(BuildContext context) {
    final direction = Directionality.of(context);
    final email = text.contains('@') && !text.contains(' ');
    final latin =
        forceLtr ||
        email ||
        looksLatinOnly(text) ||
        looksNumericToken(text);
    final ltr = latin || forceLtr;
    final rtl = direction == TextDirection.rtl;
    final display = email
        ? text.replaceAll('@', '\u200B@').replaceAll('.', '\u200B.')
        : text;
    return SizedBox(
      width: double.infinity,
      child: Text(
        display,
        semanticsLabel: email ? text : null,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
        softWrap: maxLines > 1,
        textAlign: rtl ? TextAlign.right : TextAlign.left,
        textDirection: ltr ? TextDirection.ltr : direction,
        style: style,
      ),
    );
  }
}

bool looksLatinOnly(String line) {
  var latin = false;
  for (final rune in line.runes) {
    if ((rune >= 0x0590 && rune <= 0x08FF) ||
        (rune >= 0xFB1D && rune <= 0xFDFF) ||
        (rune >= 0xFE70 && rune <= 0xFEFF)) {
      return false;
    }
    if ((rune >= 0x0041 && rune <= 0x005A) ||
        (rune >= 0x0061 && rune <= 0x007A) ||
        (rune >= 0x00C0 && rune <= 0x024F)) {
      latin = true;
    }
  }
  return latin;
}

bool looksNumericToken(String line) {
  final text = line
      .replaceAll(RegExp(r'[\u2066-\u2069\u200E\u200F\u00A0]'), '')
      .trim();
  if (text.isEmpty) return false;
  return RegExp(
    r'^[0-9\u0660-\u0669\u06F0-\u06F9]+([.:/\-][0-9\u0660-\u0669\u06F0-\u06F9]+)*$',
  ).hasMatch(text);
}
