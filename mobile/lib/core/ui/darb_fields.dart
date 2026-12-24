import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme_tokens.dart';
import '../../l10n/app_localizations.dart';
import 'darb_chrome.dart';
import 'darb_mark.dart';
import 'darb_metrics.dart';
import 'darb_status.dart';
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
  final match =
      RegExp(r'^(\d{2}):(\d{2})(?::(\d{2}))?$').firstMatch(value.trim());
  if (match == null) return null;
  final hour = int.parse(match.group(1)!);
  final minute = int.parse(match.group(2)!);
  final second = match.group(3);
  if (hour > 23 || minute > 59) return null;
  if (second != null && int.parse(second) > 59) return null;
  return TimeOfDay(hour: hour, minute: minute);
}

bool _westernDigits(String value) =>
    !RegExp(r'[٠-٩۰-۹]').hasMatch(value);

bool get _useCupertinoPickers => defaultTargetPlatform == TargetPlatform.iOS;

DateTime _clampDate(DateTime value, DateTime first, DateTime last) {
  if (value.isBefore(first)) return first;
  if (value.isAfter(last)) return last;
  return value;
}

DateTime _dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

/// Date field. Display is localised; [controller] always holds `YYYY-MM-DD`.
///
/// Usage: `DarbDateField(controller: date, label: l10n.fieldSessionDate)`
class DarbDateField extends StatefulWidget {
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
  State<DarbDateField> createState() => _DarbDateFieldState();
}

class _DarbDateFieldState extends State<DarbDateField> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onController);
  }

  @override
  void didUpdateWidget(covariant DarbDateField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onController);
      widget.controller.addListener(_onController);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onController);
    super.dispose();
  }

  void _onController() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FormField<String>(
      validator: (_) {
        final current = widget.controller.text.trim();
        if (widget.requiredField && current.isEmpty) return l10n.fieldRequired;
        if (current.isNotEmpty &&
            (!isIsoLocalDate(current) || !_westernDigits(current))) {
          return l10n.invalidDate;
        }
        return widget.validator?.call(current);
      },
      builder: (state) {
        return _PickerDecorator(
          label: widget.label,
          errorText: state.errorText,
          display: _displayDate(context, widget.controller.text),
          hint: l10n.chooseDate,
          allowClear: widget.allowClear && widget.controller.text.isNotEmpty,
          clearLabel: l10n.clearAction,
          onClear: () {
            widget.controller.clear();
            state.didChange('');
            widget.onChanged?.call('');
          },
          onTap: () async {
            final now = DateTime.now();
            final first = _dateOnly(widget.firstDate ?? DateTime(now.year - 80));
            final last = _dateOnly(widget.lastDate ?? DateTime(now.year + 10));
            final initial = _clampDate(
              parseIsoDate(widget.controller.text) ?? _dateOnly(now),
              first,
              last,
            );
            final picked = await _pickDate(
              context: context,
              initial: initial,
              first: first,
              last: last,
              helpText: l10n.chooseDate,
            );
            if (picked == null) return;
            final iso = formatIsoDate(picked);
            widget.controller.value = TextEditingValue(
              text: iso,
              selection: TextSelection.collapsed(offset: iso.length),
            );
            state.didChange(iso);
            widget.onChanged?.call(iso);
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
class DarbTimeField extends StatefulWidget {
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
  State<DarbTimeField> createState() => _DarbTimeFieldState();
}

class _DarbTimeFieldState extends State<DarbTimeField> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onController);
  }

  @override
  void didUpdateWidget(covariant DarbTimeField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onController);
      widget.controller.addListener(_onController);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onController);
    super.dispose();
  }

  void _onController() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FormField<String>(
      validator: (_) {
        final current = widget.controller.text.trim();
        if (widget.requiredField && current.isEmpty) return l10n.fieldRequired;
        if (current.isNotEmpty &&
            (parseIsoTime(current) == null || !_westernDigits(current))) {
          return widget.validator?.call(current) ?? l10n.invalidTime;
        }
        return widget.validator?.call(current);
      },
      builder: (state) {
        return _PickerDecorator(
          label: widget.label,
          errorText: state.errorText,
          display: _displayTime(context, widget.controller.text),
          hint: l10n.chooseTime,
          allowClear: widget.allowClear && widget.controller.text.isNotEmpty,
          clearLabel: l10n.clearAction,
          onClear: () {
            widget.controller.clear();
            state.didChange('');
            widget.onChanged?.call('');
          },
          onTap: () async {
            final parsed = parseIsoTime(widget.controller.text);
            final initial = parsed ?? TimeOfDay.now();
            final picked = await _pickTime(
              context: context,
              initial: initial,
              helpText: l10n.chooseTime,
            );
            if (picked == null) return;
            final iso = formatIsoTime(picked);
            widget.controller.value = TextEditingValue(
              text: iso,
              selection: TextSelection.collapsed(offset: iso.length),
            );
            state.didChange(iso);
            widget.onChanged?.call(iso);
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

Future<DateTime?> _pickDate({
  required BuildContext context,
  required DateTime initial,
  required DateTime first,
  required DateTime last,
  required String helpText,
}) async {
  if (_useCupertinoPickers) {
    var pending = initial;
    return showDarbSheet<DateTime>(
      context: context,
      title: helpText,
      builder: (sheetContext) {
        final tokens = AppThemeTokens.of(sheetContext);
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 216,
              child: CupertinoTheme(
                data: CupertinoThemeData(
                  brightness: Theme.of(sheetContext).brightness,
                  primaryColor: tokens.lantern,
                ),
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  initialDateTime: initial,
                  minimumDate: first,
                  maximumDate: last,
                  onDateTimeChanged: (value) => pending = _dateOnly(value),
                ),
              ),
            ),
            const SizedBox(height: DarbSpace.md),
            FilledButton(
              onPressed: () => Navigator.of(sheetContext).pop(pending),
              child: Text(MaterialLocalizations.of(sheetContext).okButtonLabel),
            ),
          ],
        );
      },
    );
  }

  return showDatePicker(
    context: context,
    initialDate: initial,
    firstDate: first,
    lastDate: last,
    helpText: helpText,
  );
}

Future<TimeOfDay?> _pickTime({
  required BuildContext context,
  required TimeOfDay initial,
  required String helpText,
}) async {
  if (_useCupertinoPickers) {
    var pending = initial;
    final seed = DateTime(2020, 1, 1, initial.hour, initial.minute);
    return showDarbSheet<TimeOfDay>(
      context: context,
      title: helpText,
      builder: (sheetContext) {
        final tokens = AppThemeTokens.of(sheetContext);
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 216,
              child: CupertinoTheme(
                data: CupertinoThemeData(
                  brightness: Theme.of(sheetContext).brightness,
                  primaryColor: tokens.lantern,
                ),
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.time,
                  initialDateTime: seed,
                  use24hFormat: true,
                  onDateTimeChanged: (value) {
                    pending = TimeOfDay(hour: value.hour, minute: value.minute);
                  },
                ),
              ),
            ),
            const SizedBox(height: DarbSpace.md),
            FilledButton(
              onPressed: () => Navigator.of(sheetContext).pop(pending),
              child: Text(MaterialLocalizations.of(sheetContext).okButtonLabel),
            ),
          ],
        );
      },
    );
  }

  return showTimePicker(
    context: context,
    initialTime: initial,
    helpText: helpText,
    builder: (context, child) {
      return MediaQuery(
        data: MediaQuery.of(context).copyWith(
          alwaysUse24HourFormat: true,
        ),
        child: child ?? const SizedBox.shrink(),
      );
    },
  );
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
    final value = display.isEmpty ? hint : display;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      button: true,
      label: label,
      value: value,
      hint: errorText,
      validationResult: errorText == null
          ? SemanticsValidationResult.none
          : SemanticsValidationResult.invalid,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(DarbRadius.control),
        child: Stack(
          alignment: AlignmentDirectional.centerEnd,
          children: [
            ExcludeSemantics(
              child: InputDecorator(
                isEmpty: false,
                decoration: InputDecoration(
                  labelText: label,
                  errorText: errorText,
                  suffixIcon: allowClear
                      ? const SizedBox(width: 48, height: 48)
                      : Icon(Icons.expand_more, color: tokens.muted),
                ),
                child: Text(
                  value,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: display.isEmpty ? tokens.muted : tokens.ink,
                      ),
                ),
              ),
            ),
            if (allowClear)
              IconButton(
                tooltip: clearLabel,
                onPressed: onClear,
                icon: const Icon(Icons.close),
              ),
          ],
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
    this.enabled = true,
    this.toneOf,
    super.key,
  });

  final String label;
  final List<T> values;
  final String Function(T value) labelOf;
  final T? selected;
  final ValueChanged<T> onChanged;
  final bool requiredField;
  final bool enabled;
  final StatusTone? Function(T value)? toneOf;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    final theme = Theme.of(context);
    return FormField<T>(
      validator: (_) {
        if (!requiredField) return null;
        if (selected == null) return l10n.fieldRequired;
        return null;
      },
      builder: (state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: tokens.muted,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: DarbSpace.xs),
            LayoutBuilder(
              builder: (context, constraints) {
                return Wrap(
                  spacing: DarbSpace.xs,
                  runSpacing: DarbSpace.xs,
                  children: [
                    for (final value in values)
                      _ChoiceChip(
                        label: labelOf(value),
                        selected: value == selected,
                        enabled: enabled,
                        maxWidth: constraints.maxWidth,
                        onTap: () {
                          state.didChange(value);
                          onChanged(value);
                        },
                        lantern: tokens.lantern,
                        onLantern: tokens.onLantern,
                        ink: tokens.ink,
                        sunken: tokens.sunken,
                        outline: tokens.outline,
                        tone: toneOf?.call(value),
                        tokens: tokens,
                      ),
                  ],
                );
              },
            ),
            if (state.errorText != null) ...[
              const SizedBox(height: DarbSpace.xs),
              Text(
                state.errorText!,
                style: theme.textTheme.bodySmall?.copyWith(color: tokens.danger),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _ChoiceChip extends StatelessWidget {
  const _ChoiceChip({
    required this.label,
    required this.selected,
    required this.enabled,
    required this.maxWidth,
    required this.onTap,
    required this.lantern,
    required this.onLantern,
    required this.ink,
    required this.sunken,
    required this.outline,
    required this.tokens,
    this.tone,
  });

  final String label;
  final bool selected;
  final bool enabled;
  final double maxWidth;
  final VoidCallback onTap;
  final Color lantern;
  final Color onLantern;
  final Color ink;
  final Color sunken;
  final Color outline;
  final StatusTone? tone;
  final AppThemeTokens tokens;

  @override
  Widget build(BuildContext context) {
    final tones = tone == null ? null : toneColors(tokens, tone!);
    final selectedFill = tones?.background ?? lantern;
    final selectedInk = tones?.foreground ?? onLantern;
    final fill = !enabled
        ? sunken
        : (selected ? selectedFill : sunken);
    final textColor = !enabled
        ? tokens.muted
        : (selected ? selectedInk : ink);
    final outlined = selected && enabled && tones != null;
    return Semantics(
      button: true,
      enabled: enabled,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: enabled ? onTap : null,
      child: Material(
        color: fill,
        shape: StadiumBorder(
          side: outlined
              ? BorderSide(color: tones.foreground, width: 1.5)
              : BorderSide.none,
        ),
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(DarbRadius.pill),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: 44,
              minWidth: 44,
              maxWidth: maxWidth,
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 14, 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (selected) ...[
                    Nuqta(size: 8, color: textColor),
                    const SizedBox(width: 8),
                  ],
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: math.max(44, maxWidth - 48),
                    ),
                    child: Text(
                      label,
                      softWrap: true,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: textColor,
                          ),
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
