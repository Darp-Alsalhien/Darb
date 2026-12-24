import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme_tokens.dart';
import '../../../../core/l10n/enum_labels.dart';
import '../../../../core/ui/darb_chrome.dart';
import '../../../../core/ui/darb_mark.dart';
import '../../../../core/ui/darb_metrics.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../lookups/domain/entities/lookup_option.dart';

/// Compact circle control for the roster header.
///
/// The teacher still picks from the same circle list; the closed row stays one
/// line so the first student's status buttons remain on screen at 320pt.
class RosterCirclePicker extends StatelessWidget {
  const RosterCirclePicker({
    required this.options,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final List<LookupOption> options;
  final String? value;
  final ValueChanged<LookupOption?> onChanged;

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
    final display = selected?.label ?? l10n.pickerHint;

    Future<void> open() async {
      final picked = await showDarbSheet<LookupOption>(
        context: context,
        title: l10n.fieldCircle,
        builder: (sheetContext) =>
            _RosterCircleSheet(options: options, selectedId: value),
      );
      if (picked != null) onChanged(picked);
    }

    return Semantics(
      container: true,
      button: true,
      label: l10n.fieldCircle,
      value: display,
      onTap: open,
      excludeSemantics: true,
      child: Material(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(DarbRadius.control),
        child: InkWell(
          onTap: open,
          borderRadius: BorderRadius.circular(DarbRadius.control),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                DarbSpace.md,
                DarbSpace.xs,
                DarbSpace.sm,
                DarbSpace.xs,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          l10n.fieldCircle,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: tokens.muted),
                        ),
                        Text(
                          display,
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(color: tokens.ink),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.expand_more, color: tokens.muted),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RosterCircleSheet extends StatelessWidget {
  const _RosterCircleSheet({required this.options, required this.selectedId});

  final List<LookupOption> options;
  final String? selectedId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final option in options)
          Builder(
            builder: (context) {
              final selected = option.id == selectedId;
              final subtitle =
                  option.subtitle == null || option.subtitle!.isEmpty
                  ? null
                  : enumLabel(l10n, option.subtitle!);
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
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                                if (subtitle != null)
                                  Text(
                                    subtitle,
                                    style: Theme.of(context).textTheme.bodySmall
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
      ],
    );
  }
}
