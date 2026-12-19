import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme_tokens.dart';
import '../../features/lookups/domain/entities/lookup_option.dart';
import '../../l10n/app_localizations.dart';

/// Searchable dropdown that stores an entity id while showing a human label.
class EntityPickerField extends StatelessWidget {
  const EntityPickerField({
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    this.requiredField = true,
    this.enabled = true,
    super.key,
  });

  final String label;
  final List<LookupOption> options;
  final String? value;
  final ValueChanged<LookupOption?> onChanged;
  final bool requiredField;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    LookupOption? selected;
    for (final option in options) {
      if (option.id == value) {
        selected = option;
        break;
      }
    }

    return FormField<String>(
      key: ValueKey('${label}_$value'),
      initialValue: value,
      validator: (current) {
        if (!requiredField) return null;
        if (current == null || current.isEmpty) return l10n.fieldRequired;
        return null;
      },
      builder: (state) {
        return InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            filled: true,
            fillColor: tokens.fieldFill,
            errorText: state.errorText,
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: selected?.id,
              hint: Text(l10n.pickerHint),
              dropdownColor: tokens.surface,
              items: [
                for (final option in options)
                  DropdownMenuItem(
                    value: option.id,
                    child: Text(
                      option.subtitle == null || option.subtitle!.isEmpty
                          ? option.label
                          : '${option.label} · ${option.subtitle}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: !enabled
                  ? null
                  : (id) {
                      LookupOption? match;
                      for (final option in options) {
                        if (option.id == id) {
                          match = option;
                          break;
                        }
                      }
                      state.didChange(id);
                      onChanged(match);
                    },
            ),
          ),
        );
      },
    );
  }
}
