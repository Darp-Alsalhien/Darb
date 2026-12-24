import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme_tokens.dart';
import '../../l10n/app_localizations.dart';
import 'darb_app_bar.dart';
import 'darb_chrome.dart';
import 'darb_mark.dart';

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

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final l10n = AppLocalizations.of(context);
    final keyboard = widget.keyboardType ??
        (widget.obscure
            ? TextInputType.visiblePassword
            : (widget.maxLines > 1
                ? TextInputType.multiline
                : TextInputType.text));
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final latin = keyboard == TextInputType.phone ||
        keyboard == TextInputType.emailAddress;
    return TextFormField(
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
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: tokens.ink),
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hint,
        helperText: widget.helper,
        helperMaxLines: 3,
        errorMaxLines: 3,
        alignLabelWithHint:
            !widget.obscure && widget.maxLines > 1 ? true : null,
        floatingLabelBehavior: lanternLabelBehavior(context),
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
        if (widget.requiredField && (value == null || value.trim().isEmpty)) {
          return l10n.fieldRequired;
        }
        if (widget.minLength != null &&
            (value ?? '').trim().length < widget.minLength!) {
          return l10n.passwordMinLength;
        }
        return widget.validator?.call(value);
      },
    );
  }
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
