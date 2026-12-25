import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme_tokens.dart';
import '../../../core/ui/darb_metrics.dart';
import '../../../core/ui/darb_status.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/session/auth_session_cubit.dart';
import 'workspace_cubit.dart';
import 'workspace_state.dart';

/// Shown when an authenticated session cannot load `/me/profile`.
class WorkspaceErrorBanner extends StatelessWidget {
  const WorkspaceErrorBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WorkspaceCubit, WorkspaceState>(
      builder: (context, state) {
        final message = state.mapOrNull(error: (s) => s.message);
        if (message == null) return const SizedBox.shrink();
        final l10n = AppLocalizations.of(context);
        final tokens = AppThemeTokens.of(context);
        final colors = toneColors(tokens, StatusTone.danger);
        return Padding(
          padding: const EdgeInsets.only(bottom: DarbSpace.md),
          child: Semantics(
            liveRegion: true,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.background,
                borderRadius: BorderRadius.circular(DarbRadius.card),
              ),
              child: Padding(
                padding: const EdgeInsets.all(DarbSpace.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.loadFailed,
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(color: colors.foreground),
                    ),
                    const SizedBox(height: DarbSpace.xs),
                    Text(
                      message,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: tokens.ink),
                    ),
                    const SizedBox(height: DarbSpace.sm),
                    FilledButton(
                      onPressed: () => context.read<WorkspaceCubit>().load(),
                      child: Text(l10n.retry),
                    ),
                    TextButton(
                      style: TextButton.styleFrom(
                        minimumSize: const Size.fromHeight(44),
                      ),
                      onPressed: () =>
                          context.read<AuthSessionCubit>().logout(),
                      child: Text(l10n.logoutButton),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
