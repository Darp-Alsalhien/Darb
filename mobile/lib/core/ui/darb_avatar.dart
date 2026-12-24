import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme_tokens.dart';

/// Initials avatar with a deterministic calm tint from the token palette.
///
/// Usage: `DarbAvatar(name: student.fullName, size: 40)`
class DarbAvatar extends StatelessWidget {
  const DarbAvatar({
    required this.name,
    this.size = 40,
    super.key,
  });

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final initials = darbInitials(name);
    final tint = _tint(tokens, name);
    return Semantics(
      label: name,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: tint.background,
          shape: BoxShape.circle,
        ),
        child: Text(
          initials,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: tint.foreground,
                fontSize: size * 0.36,
                height: 1,
              ),
        ),
      ),
    );
  }
}

/// First letters of the first two words; a single first letter for Arabic.
String darbInitials(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList();
  if (parts.isEmpty) return '';
  final first = parts.first.characters.first;
  if (_isArabic(first) || parts.length == 1) {
    return first.toUpperCase();
  }
  return (first + parts[1].characters.first).toUpperCase();
}

bool _isArabic(String letter) {
  if (letter.isEmpty) return false;
  final code = letter.runes.first;
  return code >= 0x0600 && code <= 0x06FF;
}

({Color foreground, Color background}) _tint(AppThemeTokens tokens, String name) {
  final palette = [
    (foreground: tokens.lantern, background: tokens.sunken),
    (foreground: tokens.info, background: tokens.infoBg),
    (foreground: tokens.success, background: tokens.successBg),
    (foreground: tokens.goldInk, background: tokens.warningBg),
    (foreground: tokens.ink, background: tokens.sunken),
  ];
  var hash = 0;
  for (final unit in name.codeUnits) {
    hash = 0x1fffffff & (hash * 31 + unit);
  }
  return palette[hash % palette.length];
}
