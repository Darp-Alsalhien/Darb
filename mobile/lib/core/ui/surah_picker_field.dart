import 'package:flutter/widgets.dart';

import '../../features/lookups/domain/entities/lookup_option.dart';
import '../../l10n/app_localizations.dart';
import '../quran/surahs.dart';
import 'entity_picker_field.dart';

/// Picks one of the 114 surahs from a searchable list, showing "78 · النبإ / An-Naba".
class SurahPickerField extends StatelessWidget {
  const SurahPickerField({
    required this.label,
    required this.value,
    required this.onChanged,
    this.requiredField = true,
    this.emptyLabel,
    super.key,
  });

  final String label;
  final int? value;
  final ValueChanged<int?> onChanged;
  final bool requiredField;

  /// When set, the list starts with a choice that clears the surah, and an empty
  /// surah shows this label. Used for optional surahs, such as a goal's target.
  final String? emptyLabel;

  static final List<LookupOption> _surahOptions = [
    for (final surah in surahs)
      LookupOption(id: '${surah.number}', label: surahOptionLabel(surah)),
  ];

  static const String _emptyId = '';

  @override
  Widget build(BuildContext context) {
    final empty = emptyLabel;
    final options = [
      if (empty != null) LookupOption(id: _emptyId, label: empty),
      ..._surahOptions,
    ];
    return EntityPickerField(
      label: label,
      options: options,
      value: value == null ? (empty == null ? null : _emptyId) : '$value',
      requiredField: requiredField,
      onChanged: (option) {
        if (option == null || option.id == _emptyId) {
          onChanged(null);
        } else {
          onChanged(int.tryParse(option.id));
        }
      },
    );
  }
}

/// The ayah count of a known surah is the limit for ayahTo. Null when it is fine or unknown.
String? ayahAboveSurahError(
  AppLocalizations l10n,
  int? surahNumber,
  String? ayahText,
) {
  final surah = findSurah(surahNumber);
  final to = int.tryParse(ayahText?.trim() ?? '');
  if (surah == null || to == null || to <= surah.ayahCount) return null;
  return l10n.ayahAboveSurah(
    surahName(surah.number, l10n.localeName),
    surah.ayahCount,
  );
}
