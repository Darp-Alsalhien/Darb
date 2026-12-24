import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme_tokens.dart';
import '../../l10n/app_localizations.dart';
import 'darb_mark.dart';
import 'darb_metrics.dart';
import 'form_guards.dart';

String formatIsoDate(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

String formatIsoTime(TimeOfDay time) {
  final hour = time.hour.toString().padLeft(2, '0');
  final minute = time.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}

DateTime? parseIsoDate(String value) {
  if (!isIsoLocalDate(value)) return null;
  return DateTime.tryParse(value.trim());
}

TimeOfDay? parseIsoTime(String value) {
  final match = RegExp(r'^(\d{2}):(\d{2})$').firstMatch(value.trim());
  if (match == null) return null;
  final hour = int.parse(match.group(1)!);
  final minute = int.parse(match.group(2)!);
  if (hour > 23 || minute > 59) return null;
  return TimeOfDay(hour: hour, minute: minute);
}

bool _westernDigits(String value) =>
    !RegExp(r'[٠-٩۰-۹]').hasMatch(value);

/// Date field. Display is localised; [controller] always holds `YYYY-MM-DD`.
///
/// Usage: `DarbDateField(controller: date, label: l10n.fieldSessionDate)`
class DarbDateField extends StatelessWidget {
  const DarbDateField({
    required this.controller,
    required this.label,
    this.requiredField = true,
    this.allowClear = false,
    this.firstDate,
    this.lastDate,
    this.validator,
    this.onChanged,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final bool requiredField;
  final bool allowClear;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FormField<String>(
      initialValue: controller.text,
      validator: (value) {
        final current = controller.text.trim();
        if (requiredField && current.isEmpty) return l10n.fieldRequired;
        if (current.isNotEmpty &&
            (!isIsoLocalDate(current) || !_westernDigits(current))) {
          return l10n.invalidDate;
        }
        return validator?.call(current);
      },
      builder: (state) {
        return _PickerDecorator(
          label: label,
          errorText: state.errorText,
          display: _displayDate(context, controller.text),
          hint: l10n.chooseDate,
          allowClear: allowClear && controller.text.isNotEmpty,
          clearLabel: l10n.clearAction,
          onClear: () {
            controller.clear();
            state.didChange('');
            onChanged?.call('');
          },
          onTap: () async {
            final now = DateTime.now();
            final initial = parseIsoDate(controller.text) ?? now;
            final first = firstDate ?? DateTime(now.year - 80);
            final last = lastDate ?? DateTime(now.year + 10);
            final picked = await showDatePicker(
              context: context,
              initialDate: initial.isBefore(first)
                  ? first
                  : (initial.isAfter(last) ? last : initial),
              firstDate: first,
              lastDate: last,
              helpText: l10n.chooseDate,
            );
            if (picked == null) return;
            final iso = formatIsoDate(picked);
            controller.value = TextEditingValue(
              text: iso,
              selection: TextSelection.collapsed(offset: iso.length),
            );
            state.didChange(iso);
            onChanged?.call(iso);
          },
        );
      },
    );
  }

  String _displayDate(BuildContext context, String raw) {
    final parsed = parseIsoDate(raw);
    if (parsed == null) return '';
    final locale = Localizations.localeOf(context).toString();
    return DateFormat.yMMMMd(locale).format(parsed);
  }
}

/// Time field. Display is localised; [controller] always holds `HH:mm`.
///
/// Usage: `DarbTimeField(controller: start, label: l10n.fieldStartTimeOptional)`
class DarbTimeField extends StatelessWidget {
  const DarbTimeField({
    required this.controller,
    required this.label,
    this.requiredField = false,
    this.allowClear = true,
    this.validator,
    this.onChanged,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final bool requiredField;
  final bool allowClear;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FormField<String>(
      initialValue: controller.text,
      validator: (value) {
        final current = controller.text.trim();
        if (requiredField && current.isEmpty) return l10n.fieldRequired;
        if (current.isNotEmpty &&
            (parseIsoTime(current) == null || !_westernDigits(current))) {
          return validator?.call(current) ?? l10n.fieldRequired;
        }
        return validator?.call(current);
      },
      builder: (state) {
        return _PickerDecorator(
          label: label,
          errorText: state.errorText,
          display: _displayTime(context, controller.text),
          hint: l10n.chooseTime,
          allowClear: allowClear && controller.text.isNotEmpty,
          clearLabel: l10n.clearAction,
          onClear: () {
            controller.clear();
            state.didChange('');
            onChanged?.call('');
          },
          onTap: () async {
            final initial =
                parseIsoTime(controller.text) ?? TimeOfDay.now();
            final picked = await showTimePicker(
              context: context,
              initialTime: initial,
              helpText: l10n.chooseTime,
              builder: (context, child) {
                return MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    alwaysUse24HourFormat: true,
                  ),
                  child: child ?? const SizedBox.shrink(),
                );
              },
            );
            if (picked == null) return;
            final iso = formatIsoTime(picked);
            controller.value = TextEditingValue(
              text: iso,
              selection: TextSelection.collapsed(offset: iso.length),
            );
            state.didChange(iso);
            onChanged?.call(iso);
          },
        );
      },
    );
  }

  String _displayTime(BuildContext context, String raw) {
    final parsed = parseIsoTime(raw);
    if (parsed == null) return '';
    final locale = Localizations.localeOf(context).toString();
    final dt = DateTime(2020, 1, 1, parsed.hour, parsed.minute);
    return DateFormat.Hm(locale).format(dt);
  }
}

class _PickerDecorator extends StatelessWidget {
  const _PickerDecorator({
    required this.label,
    required this.display,
    required this.hint,
    required this.onTap,
    required this.allowClear,
    required this.clearLabel,
    required this.onClear,
    this.errorText,
  });

  final String label;
  final String display;
  final String hint;
  final VoidCallback onTap;
  final bool allowClear;
  final String clearLabel;
  final VoidCallback onClear;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(DarbRadius.control),
      child: InputDecorator(
        isEmpty: display.isEmpty,
        decoration: InputDecoration(
          labelText: label,
          errorText: errorText,
          suffixIcon: allowClear
              ? IconButton(
                  tooltip: clearLabel,
                  onPressed: onClear,
                  icon: const Icon(Icons.close),
                )
              : Icon(Icons.expand_more, color: tokens.muted),
        ),
        child: Text(
          display.isEmpty ? hint : display,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: display.isEmpty ? tokens.muted : tokens.ink,
              ),
        ),
      ),
    );
  }
}

/// One-of-few selection as wrapping chips. Selection is a nuqta plus colour.
///
/// Usage: `DarbChoiceField(label: l10n.fieldStatus, values: …, selected: …)`
class DarbChoiceField<T> extends StatelessWidget {
  const DarbChoiceField({
    required this.label,
    required this.values,
    required this.labelOf,
    required this.selected,
    required this.onChanged,
    this.requiredField = true,
    super.key,
  });

  final String label;
  final List<T> values;
  final String Function(T value) labelOf;
  final T? selected;
  final ValueChanged<T> onChanged;
  final bool requiredField;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    return FormField<T>(
      initialValue: selected,
      validator: (value) {
        if (!requiredField) return null;
        if (value == null) return l10n.fieldRequired;
        return null;
      },
      builder: (state) {
        return InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            errorText: state.errorText,
            filled: false,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
          ),
          child: Padding(
            padding: const EdgeInsets.only(top: DarbSpace.xs),
            child: Wrap(
              spacing: DarbSpace.xs,
              runSpacing: DarbSpace.xs,
              children: [
                for (final value in values)
                  _ChoiceChip(
                    label: labelOf(value),
                    selected: value == selected,
                    onTap: () {
                      state.didChange(value);
                      onChanged(value);
                    },
                    lantern: tokens.lantern,
                    onLantern: tokens.onLantern,
                    ink: tokens.ink,
                    sunken: tokens.sunken,
                    gold: tokens.gold,
                    outline: tokens.outline,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ChoiceChip extends StatelessWidget {
  const _ChoiceChip({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.lantern,
    required this.onLantern,
    required this.ink,
    required this.sunken,
    required this.gold,
    required this.outline,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color lantern;
  final Color onLantern;
  final Color ink;
  final Color sunken;
  final Color gold;
  final Color outline;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: selected ? lantern : sunken,
        borderRadius: BorderRadius.circular(DarbRadius.pill),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(DarbRadius.pill),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 14, 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (selected) ...[
                    Nuqta(size: 8, color: gold),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    label,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: selected ? onLantern : ink,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
