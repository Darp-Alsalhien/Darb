import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme_tokens.dart';
import '../../features/lookups/domain/entities/lookup_option.dart';
import '../../l10n/app_localizations.dart';
import 'darb_chrome.dart';
import 'darb_metrics.dart';

/// Searchable picker that stores an entity id while showing a human label.
///
/// Usage: `EntityPickerField(label: l10n.fieldStudent, options: options, value: id, onChanged: …)`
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
        final display = selected == null
            ? l10n.pickerHint
            : (selected.subtitle == null || selected.subtitle!.isEmpty
                ? selected.label
                : '${selected.label} · ${selected.subtitle}');
        return InkWell(
          onTap: !enabled
              ? null
              : () async {
                  final picked = await showDarbSheet<LookupOption>(
                    context: context,
                    title: label,
                    builder: (sheetContext) => _EntityPickerSheet(
                      options: options,
                    ),
                  );
                  if (picked == null) return;
                  state.didChange(picked.id);
                  onChanged(picked);
                },
          borderRadius: BorderRadius.circular(DarbRadius.control),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: label,
              errorText: state.errorText,
              suffixIcon: Icon(Icons.expand_more, color: tokens.muted),
            ),
            child: Text(
              display,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: selected == null ? tokens.muted : tokens.ink,
                  ),
            ),
          ),
        );
      },
    );
  }
}

class _EntityPickerSheet extends StatefulWidget {
  const _EntityPickerSheet({required this.options});

  final List<LookupOption> options;

  @override
  State<_EntityPickerSheet> createState() => _EntityPickerSheetState();
}

class _EntityPickerSheetState extends State<_EntityPickerSheet> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    final q = _query.text.trim().toLowerCase();
    final filtered = q.isEmpty
        ? widget.options
        : widget.options.where((option) {
            final hay =
                '${option.label} ${option.subtitle ?? ''}'.toLowerCase();
            return hay.contains(q);
          }).toList();

    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.55,
      child: Column(
        children: [
          TextField(
            controller: _query,
            autofocus: true,
            decoration: InputDecoration(
              hintText: l10n.fieldSearch,
              prefixIcon: const Icon(Icons.search),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: DarbSpace.sm),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text(
                      l10n.noResults,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: tokens.muted),
                    ),
                  )
                : ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final option = filtered[index];
                      return ListTile(
                        title: Text(option.label),
                        subtitle: option.subtitle == null ||
                                option.subtitle!.isEmpty
                            ? null
                            : Text(option.subtitle!),
                        onTap: () => Navigator.of(context).pop(option),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
