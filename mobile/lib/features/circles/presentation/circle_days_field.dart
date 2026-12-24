import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme_tokens.dart';
import '../../../core/ui/darb_mark.dart';
import '../../../core/ui/darb_metrics.dart';
import '../../../core/ui/lantern_form.dart';
import '../../../l10n/app_localizations.dart';
import 'circle_days.dart';

/// Seven round day toggles that write [controller] in the submitted string format.
///
/// Usage: `CircleDaysField(controller: daysOfWeek)`
class CircleDaysField extends StatefulWidget {
  const CircleDaysField({
    required this.controller,
    super.key,
  });

  final TextEditingController controller;

  @override
  State<CircleDaysField> createState() => _CircleDaysFieldState();
}

class _CircleDaysFieldState extends State<CircleDaysField> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onController);
  }

  @override
  void didUpdateWidget(covariant CircleDaysField oldWidget) {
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

  void _toggle(String code) {
    final parsed = parseCircleDays(widget.controller.text) ?? <String>{};
    if (parsed.contains(code)) {
      parsed.remove(code);
    } else {
      parsed.add(code);
    }
    final encoded = encodeCircleDays(parsed);
    widget.controller.value = TextEditingValue(
      text: encoded,
      selection: TextSelection.collapsed(offset: encoded.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    final parsed = parseCircleDays(widget.controller.text);
    if (parsed == null) {
      return LanternField(
        controller: widget.controller,
        label: l10n.fieldDaysOfWeekOptional,
        requiredField: false,
      );
    }

    final locale = Localizations.localeOf(context).toString();
    final first = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    final codes = circleDaysInLocaleOrder(first);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.fieldDaysOfWeekOptional,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: tokens.muted,
                fontWeight: FontWeight.w500,
              ),
        ),
        const SizedBox(height: DarbSpace.xs),
        LayoutBuilder(
          builder: (context, constraints) {
            final maxWidth = constraints.maxWidth;
            final size = math.min(48.0, (maxWidth - 6 * 4) / 7);
            final oneRow = size >= 44;
            final circleSize = oneRow ? size : 48.0;
            final toggles = [
              for (final code in codes)
                _DayToggle(
                  code: code,
                  size: circleSize,
                  selected: parsed.contains(code),
                  shortLabel: _shortDay(l10n, code),
                  fullLabel: _fullDay(locale, code),
                  onTap: () => _toggle(code),
                ),
            ];
            if (oneRow) {
              final rowWidth = math.min(maxWidth, 7 * size + 6 * 12);
              return Align(
                alignment: AlignmentDirectional.centerStart,
                child: SizedBox(
                  width: rowWidth,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: toggles,
                  ),
                ),
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < 4; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      toggles[i],
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 4; i < 7; i++) ...[
                      if (i > 4) const SizedBox(width: 8),
                      toggles[i],
                    ],
                  ],
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _DayToggle extends StatelessWidget {
  const _DayToggle({
    required this.code,
    required this.size,
    required this.selected,
    required this.shortLabel,
    required this.fullLabel,
    required this.onTap,
  });

  final String code;
  final double size;
  final bool selected;
  final String shortLabel;
  final String fullLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final fill = selected ? tokens.lantern : tokens.surface;
    final ink = selected ? tokens.onLantern : tokens.ink;
    return Semantics(
      button: true,
      selected: selected,
      label: fullLabel,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: fill,
        shape: CircleBorder(
          side: BorderSide(
            color: selected ? tokens.lantern : tokens.outline,
            width: 1.5,
          ),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: size,
            height: size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    shortLabel,
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: ink,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                if (selected)
                  PositionedDirectional(
                    top: 4,
                    child: Nuqta(size: 5, color: tokens.onLantern),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

DateTime _dateForCode(String code) {
  // 2026-12-20 is a Sunday.
  final index = kCircleDayCodes.indexOf(code);
  return DateTime(2026, 12, 20 + (index < 0 ? 0 : index));
}

String _fullDay(String locale, String code) {
  return DateFormat.EEEE(locale).format(_dateForCode(code));
}

String _shortDay(AppLocalizations l10n, String code) {
  return switch (code) {
    'SUN' => l10n.daySunShort,
    'MON' => l10n.dayMonShort,
    'TUE' => l10n.dayTueShort,
    'WED' => l10n.dayWedShort,
    'THU' => l10n.dayThuShort,
    'FRI' => l10n.dayFriShort,
    'SAT' => l10n.daySatShort,
    _ => code,
  };
}
