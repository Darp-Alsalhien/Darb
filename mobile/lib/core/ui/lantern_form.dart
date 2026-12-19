import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme_tokens.dart';
import '../../l10n/app_localizations.dart';

class LanternPage extends StatelessWidget {
  const LanternPage({
    required this.title,
    required this.child,
    this.actions,
    this.fab,
    super.key,
  });

  final String title;
  final Widget child;
  final List<Widget>? actions;
  final Widget? fab;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    return Scaffold(
      backgroundColor: tokens.sky,
      appBar: AppBar(
        title: Text(title),
        backgroundColor: tokens.sky,
        foregroundColor: tokens.ink,
        actions: actions,
      ),
      floatingActionButton: fab,
      body: child,
    );
  }
}

class LanternField extends StatelessWidget {
  const LanternField({
    required this.controller,
    required this.label,
    this.requiredField = true,
    this.obscure = false,
    this.keyboardType,
    this.maxLines = 1,
    this.minLength,
    this.validator,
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

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: TextStyle(color: tokens.ink),
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: tokens.fieldFill,
      ),
      validator: (value) {
        final l10n = AppLocalizations.of(context);
        if (requiredField && (value == null || value.trim().isEmpty)) {
          return l10n.fieldRequired;
        }
        if (minLength != null && (value ?? '').trim().length < minLength!) {
          return l10n.passwordMinLength;
        }
        return validator?.call(value);
      },
    );
  }
}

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
    return FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: tokens.lantern,
        foregroundColor: tokens.ink,
      ),
      onPressed: busy ? null : onPressed,
      child: busy
          ? SizedBox(
              height: 22,
              width: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: tokens.ink,
              ),
            )
          : Text(label),
    );
  }
}
