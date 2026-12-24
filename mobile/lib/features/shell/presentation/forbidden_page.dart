import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme_tokens.dart';
import '../../../core/ui/darb_feedback.dart';
import '../../../l10n/app_localizations.dart';

class ForbiddenPage extends StatelessWidget {
  const ForbiddenPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);

    return Scaffold(
      backgroundColor: tokens.sky,
      body: SafeArea(
        child: DarbMessagePane(
          icon: Icons.lock_outline,
          title: l10n.forbiddenTitle,
          body: l10n.forbiddenBody,
          actionLabel: l10n.backHome,
          onAction: () => context.go('/home'),
        ),
      ),
    );
  }
}
