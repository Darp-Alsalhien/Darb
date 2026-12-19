import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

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
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(message, textAlign: TextAlign.center),
            TextButton(
              onPressed: () => context.read<WorkspaceCubit>().load(),
              child: Text(l10n.retry),
            ),
            TextButton(
              onPressed: () => context.read<AuthSessionCubit>().logout(),
              child: Text(l10n.logoutButton),
            ),
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }
}
