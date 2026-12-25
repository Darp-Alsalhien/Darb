import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme_tokens.dart';
import '../../l10n/app_localizations.dart';
import 'darb_app_bar.dart';
import 'darb_chrome.dart';
import 'darb_mark.dart';
import 'darb_metrics.dart';

/// Page scaffold with the Sanctuary sky, optional actions, FAB and bottom bar.
///
/// Usage: `LanternPage(title: l10n.navHome, child: body, bottomBar: submit)`
class LanternPage extends StatelessWidget {
  const LanternPage({
    required this.title,
    required this.child,
    this.actions,
    this.fab,
    this.bottomBar,
    super.key,
  });

  final String title;
  final Widget child;
  final List<Widget>? actions;
  final Widget? fab;
  final Widget? bottomBar;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    return Scaffold(
      backgroundColor: tokens.sky,
      appBar: DarbAppBar(
        title: title,
        actions: actions,
      ),
      floatingActionButton: fab,
      bottomNavigationBar:
          bottomBar == null ? null : DarbBottomBar(child: bottomBar!),
      body: child,
    );
  }
}

/// Floats the label early on narrow screens or large text.
FloatingLabelBehavior lanternLabelBehavior(BuildContext context) {
  final compact = MediaQuery.sizeOf(context).width < 360 ||
      MediaQuery.textScalerOf(context).scale(1) > 1.15;
  return compact ? FloatingLabelBehavior.always : FloatingLabelBehavior.auto;
}

/// Standard labelled text field used across forms.
///
/// Usage: `LanternField(controller: email, label: l10n.emailLabel)`
class LanternField extends StatefulWidget {
  const LanternField({
    required this.controller,
    required this.label,
    this.requiredField = true,
    this.obscure = false,
    this.keyboardType,
    this.maxLines = 1,
    this.minLength,
    this.validator,
    this.autofillHints,
    this.textInputAction,
    this.prefixIcon,
    this.hint,
    this.helper,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final bool requiredField;
  final bool obscure;
  final TextInputType? keyboardType;
  final int maxLines;
  final int? minLength;
  final String? Function(String?)? validator;
  final Iterable<String>? autofillHints;
  final TextInputAction? textInputAction;
  final Widget? prefixIcon;
  final String? hint;
  final String? helper;

  @override
  State<LanternField> createState() => _LanternFieldState();
}

class _LanternFieldState extends State<LanternField> {
  late bool _obscured = widget.obscure;
  final _fieldKey = GlobalKey<FormFieldState<String>>();

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final keyboard =
        widget.keyboardType ??
        (widget.obscure
            ? TextInputType.visiblePassword
            : (widget.maxLines > 1
                  ? TextInputType.multiline
                  : TextInputType.text));
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final latin =
        keyboard == TextInputType.phone ||
        keyboard == TextInputType.emailAddress;
    return LayoutBuilder(
      builder: (context, constraints) {
        final behavior = lanternLabelBehavior(context);
        final width = constraints.maxWidth;
        final inputTheme = theme.inputDecorationTheme;
        final direction = Directionality.of(context);
        final scaler = MediaQuery.textScalerOf(context);
        final locale = Localizations.maybeLocaleOf(context);
        final resolvedPadding =
            inputTheme.contentPadding?.resolve(direction) ?? EdgeInsets.zero;
        final contentStart = direction == TextDirection.rtl
            ? resolvedPadding.right
            : resolvedPadding.left;
        final contentEnd = direction == TextDirection.rtl
            ? resolvedPadding.left
            : resolvedPadding.right;
        final border = inputTheme.border;
        final inputGap = border is OutlineInputBorder ? border.gapPadding : 0.0;
        final iconConstraint = theme.visualDensity.effectiveConstraints(
          const BoxConstraints(
            minWidth: kMinInteractiveDimension,
            minHeight: kMinInteractiveDimension,
          ),
        );
        final iconWidth = iconConstraint.minWidth;
        final hasPrefix = widget.prefixIcon != null;
        final hasSuffix = widget.obscure;
        final prefixSpace = hasPrefix ? iconWidth : contentStart;
        final floatingRoom = width - inputGap * 2 - prefixSpace - contentEnd;
        final inlineRoom =
            width -
            inputGap * 2 -
            prefixSpace -
            (hasSuffix ? iconWidth : contentEnd);
        final baseStyle =
            theme.textTheme.bodyLarge?.copyWith(color: tokens.ink) ??
            const TextStyle();
        final inlineLabelStyle =
            (theme.textTheme.titleMedium ?? const TextStyle())
                .merge(baseStyle)
                .merge(inputTheme.labelStyle)
                .copyWith(height: 1);
        final rawFloatingStyle = inputTheme.floatingLabelStyle;
        final resolvedFloatingStyle = rawFloatingStyle == null
            ? inputTheme.labelStyle
            : WidgetStateProperty.resolveAs<TextStyle>(
                rawFloatingStyle,
                const <WidgetState>{},
              );
        final floatingLabelStyle =
            (theme.textTheme.titleMedium ?? const TextStyle())
                .merge(baseStyle)
                .merge(resolvedFloatingStyle)
                .copyWith(height: 1);
        final fitsFloating = _labelFits(
          widget.label,
          floatingLabelStyle,
          floatingRoom,
          direction: direction,
          scaler: scaler,
          locale: locale,
          scale: 0.75,
        );
        final fitsInline = _labelFits(
          widget.label,
          inlineLabelStyle,
          inlineRoom,
          direction: direction,
          scaler: scaler,
          locale: locale,
        );
        final showAbove = switch (behavior) {
          FloatingLabelBehavior.always => !fitsFloating,
          FloatingLabelBehavior.auto => !fitsFloating || !fitsInline,
          FloatingLabelBehavior.never => !fitsInline,
        };
        final field = TextFormField(
          key: _fieldKey,
          controller: widget.controller,
          obscureText: widget.obscure && _obscured,
          keyboardType: keyboard,
          maxLines: widget.obscure ? 1 : widget.maxLines,
          textInputAction: widget.textInputAction,
          autofillHints: widget.autofillHints,
          textDirection: latin ? TextDirection.ltr : null,
          textAlign: latin
              ? (rtl ? TextAlign.right : TextAlign.left)
              : TextAlign.start,
          style: theme.textTheme.bodyLarge?.copyWith(color: tokens.ink),
          decoration: InputDecoration(
            labelText: showAbove ? null : widget.label,
            hintText: widget.hint,
            helperText: widget.helper,
            helperMaxLines: 3,
            errorMaxLines: 3,
            alignLabelWithHint: !widget.obscure && widget.maxLines > 1
                ? true
                : null,
            floatingLabelBehavior: behavior,
            prefixIcon: widget.prefixIcon,
            suffixIcon: widget.obscure
                ? IconButton(
                    tooltip: _obscured ? l10n.showPassword : l10n.hidePassword,
                    onPressed: () => setState(() => _obscured = !_obscured),
                    icon: Icon(
                      _obscured
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  )
                : null,
          ),
          validator: (value) {
            final l10n = AppLocalizations.of(context);
            if (widget.requiredField &&
                (value == null || value.trim().isEmpty)) {
              return l10n.fieldRequired;
            }
            if (widget.minLength != null &&
                (value ?? '').trim().length < widget.minLength!) {
              return l10n.passwordMinLength;
            }
            return widget.validator?.call(value);
          },
        );
        if (!showAbove) return field;
        final aboveStyle =
            (theme.textTheme.labelSmall ?? const TextStyle()).copyWith(
          color: resolvedFloatingStyle?.color ?? tokens.muted,
          fontWeight: resolvedFloatingStyle?.fontWeight ?? FontWeight.w500,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: DarbSpace.xs),
              child: ExcludeSemantics(
                child: Text(widget.label, style: aboveStyle),
              ),
            ),
            Semantics(label: widget.label, child: field),
          ],
        );
      },
    );
  }
}

bool _labelFits(
  String text,
  TextStyle style,
  double room, {
  required TextDirection direction,
  required TextScaler scaler,
  required Locale? locale,
  double scale = 1.0,
}) {
  if (room <= 0) return false;
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    maxLines: 1,
    textDirection: direction,
    textScaler: scaler,
    locale: locale,
  )..layout();
  final fits = painter.width <= room / scale + 0.01;
  painter.dispose();
  return fits;
}

/// Primary submit control. Uses onLantern text and a nuqta loader when busy.
///
/// Usage: `LanternSubmitButton(label: l10n.loginButton, onPressed: submit)`
class LanternSubmitButton extends StatelessWidget {
  const LanternSubmitButton({
    required this.label,
    required this.onPressed,
    this.busy = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final l10n = AppLocalizations.of(context);
    return FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: tokens.lantern,
        foregroundColor: tokens.onLantern,
        minimumSize: const Size.fromHeight(52),
      ),
      onPressed: busy ? null : onPressed,
      child: busy
          ? NuqtaLoader(
              size: 8,
              color: tokens.onLantern,
              semanticsLabel: l10n.loadingLabel,
            )
          : Text(label),
    );
  }
}
