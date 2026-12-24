import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme_tokens.dart';
import '../../features/lookups/domain/entities/lookup_option.dart';
import '../../l10n/app_localizations.dart';
import '../l10n/enum_labels.dart';
import 'darb_chrome.dart';
import 'darb_mark.dart';
import 'darb_metrics.dart';

String? _localizedSubtitle(AppLocalizations l10n, String? subtitle) {
  if (subtitle == null || subtitle.isEmpty) return null;
  return enumLabel(l10n, subtitle);
}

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
    final subtitle = _localizedSubtitle(l10n, selected?.subtitle);
    final displayLabel = selected?.label ?? l10n.pickerHint;

    return FormField<String>(
      validator: (_) {
        if (!requiredField) return null;
        final current = value;
        if (current == null || current.isEmpty) return l10n.fieldRequired;
        return null;
      },
      builder: (state) {
        return Semantics(
          container: true,
          button: true,
          enabled: enabled,
          label: label,
          value: subtitle == null ? displayLabel : '$displayLabel, $subtitle',
          hint: state.errorText,
          validationResult: state.errorText == null
              ? SemanticsValidationResult.none
              : SemanticsValidationResult.invalid,
          onTap: !enabled
              ? null
              : () async {
                  final picked = await showDarbSheet<LookupOption>(
                    context: context,
                    title: label,
                    builder: (sheetContext) => _EntityPickerSheet(
                      options: options,
                      selectedId: value,
                    ),
                  );
                  if (picked == null) return;
                  state.didChange(picked.id);
                  onChanged(picked);
                },
          excludeSemantics: true,
          child: InkWell(
            onTap: !enabled
                ? null
                : () async {
                    final picked = await showDarbSheet<LookupOption>(
                      context: context,
                      title: label,
                      builder: (sheetContext) => _EntityPickerSheet(
                        options: options,
                        selectedId: value,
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayLabel,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: selected == null ? tokens.muted : tokens.ink,
                        ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: tokens.muted,
                          ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _EntityPickerSheet extends StatefulWidget {
  const _EntityPickerSheet({
    required this.options,
    required this.selectedId,
  });

  final List<LookupOption> options;
  final String? selectedId;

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
    final showSearch = widget.options.length > 7;
    final q = _query.text.trim().toLowerCase();
    final filtered = !showSearch || q.isEmpty
        ? widget.options
        : widget.options.where((option) {
            final hay =
                '${option.label} ${option.subtitle ?? ''}'.toLowerCase();
            return hay.contains(q);
          }).toList();
    final maxListHeight = MediaQuery.sizeOf(context).height * 0.5;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showSearch) ...[
          TextField(
            controller: _query,
            autofocus: false,
            decoration: InputDecoration(
              hintText: l10n.fieldSearch,
              prefixIcon: const Icon(Icons.search),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: DarbSpace.sm),
        ],
        if (filtered.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: DarbSpace.lg),
            child: Text(
              l10n.noResults,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: tokens.muted),
            ),
          )
        else
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxListHeight),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final option = filtered[index];
                final selected = option.id == widget.selectedId;
                final subtitle = _localizedSubtitle(l10n, option.subtitle);
                return Semantics(
                  button: true,
                  selected: selected,
                  label: subtitle == null
                      ? option.label
                      : '${option.label}, $subtitle',
                  excludeSemantics: true,
                  onTap: () => Navigator.of(context).pop(option),
                  child: InkWell(
                    onTap: () => Navigator.of(context).pop(option),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          DarbSpace.xs,
                          DarbSpace.sm,
                          DarbSpace.xs,
                          DarbSpace.sm,
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 16,
                              child: selected
                                  ? Nuqta(size: 8, color: tokens.gold)
                                  : const SizedBox.shrink(),
                            ),
                            const SizedBox(width: DarbSpace.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    option.label,
                                    style:
                                        Theme.of(context).textTheme.bodyLarge,
                                  ),
                                  if (subtitle != null)
                                    Text(
                                      subtitle,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(color: tokens.muted),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
