import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../app/nav/role_nav.dart';
import '../../../app/theme/app_theme_tokens.dart';
import '../../../core/ui/darb_mark.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/session/auth_session_cubit.dart';
import '../../auth/presentation/session/auth_session_state.dart';
import '../../auth/presentation/widgets/lantern_sky_background.dart';
import '../../workspace/presentation/workspace_cubit.dart';
import '../domain/entities/join_role.dart';
import 'join_cubit.dart';
import 'join_state.dart';

/// Invite-code join form. Provide [cubit] or wrap with [BlocProvider].
class JoinPage extends StatelessWidget {
  const JoinPage({
    super.key,
    this.cubit,
    this.initialCode,
    this.initialRole,
  });

  final JoinCubit? cubit;
  final String? initialCode;
  final String? initialRole;

  @override
  Widget build(BuildContext context) {
    final child = _JoinView(
      initialCode: initialCode,
      initialRole: initialRole,
    );
    return BlocProvider<JoinCubit>(
      create: (_) => cubit ?? getIt<JoinCubit>(),
      child: child,
    );
  }
}

class _JoinView extends StatefulWidget {
  const _JoinView({this.initialCode, this.initialRole});

  final String? initialCode;
  final String? initialRole;

  @override
  State<_JoinView> createState() => _JoinViewState();
}

class _JoinViewState extends State<_JoinView> {
  final _formKey = GlobalKey<FormState>();
  final _inviteCode = TextEditingController();
  bool _roleLocked = false;

  @override
  void initState() {
    super.initState();
    final code = widget.initialCode?.trim();
    if (code != null && code.isNotEmpty) {
      _inviteCode.text = code;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<JoinCubit>().reset();
      if (code != null && code.isNotEmpty) {
        context.read<JoinCubit>().setInviteCode(code);
      }
      _lockRoleFromSession();
      final queryRole = widget.initialRole;
      if (!_roleLocked && queryRole != null && queryRole.isNotEmpty) {
        final joinRole = JoinRole.tryFromAuthRole(queryRole);
        if (joinRole != null) {
          context.read<JoinCubit>().setRole(joinRole);
        }
      }
    });
  }

  void _lockRoleFromSession() {
    if (!mounted) return;
    final authRole = context.read<AuthSessionCubit>().state.mapOrNull(
          authenticated: (s) => s.session.role,
        );
    final joinRole = authRole == null
        ? null
        : JoinRole.tryFromAuthRole(authRole);
    if (joinRole == null) return;
    context.read<JoinCubit>().setRole(joinRole);
    setState(() => _roleLocked = true);
  }

  @override
  void dispose() {
    _inviteCode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: tokens.sky,
      appBar: AppBar(
        title: Text(l10n.joinMosqueTitle),
        backgroundColor: tokens.sky,
        foregroundColor: tokens.ink,
      ),
      body: LanternSkyBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: BlocConsumer<JoinCubit, JoinState>(
                  listenWhen: (prev, next) => !prev.success && next.success,
                  listener: (context, state) async {
                    if (!state.success) return;
                    await context.read<WorkspaceCubit>().load();
                    if (!context.mounted) return;
                    final role = context
                        .read<AuthSessionCubit>()
                        .state
                        .mapOrNull(authenticated: (s) => s.session.role);
                    if (role != null) {
                      context.go(defaultLandingPath(role));
                    }
                  },
                  builder: (context, state) {
                    return Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            l10n.joinMosqueSubtitle,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: tokens.ink,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l10n.joinMosqueHint,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: tokens.muted,
                            ),
                          ),
                          const SizedBox(height: 24),
                          if (!_roleLocked)
                            SegmentedButton<JoinRole>(
                              segments: [
                                ButtonSegment(
                                  value: JoinRole.student,
                                  label: Text(l10n.joinRoleStudent),
                                  icon: const Icon(Icons.school_outlined),
                                ),
                                ButtonSegment(
                                  value: JoinRole.teacher,
                                  label: Text(l10n.joinRoleTeacher),
                                  icon: const Icon(Icons.menu_book_outlined),
                                ),
                                ButtonSegment(
                                  value: JoinRole.parent,
                                  label: Text(l10n.joinRoleParent),
                                  icon: const Icon(
                                    Icons.family_restroom_outlined,
                                  ),
                                ),
                              ],
                              selected: {state.role},
                              onSelectionChanged: state.submitting
                                  ? null
                                  : (roles) {
                                      if (roles.isEmpty) return;
                                      context
                                          .read<JoinCubit>()
                                          .setRole(roles.first);
                                    },
                              style: ButtonStyle(
                                backgroundColor:
                                    WidgetStateProperty.resolveWith((states) {
                                  if (states.contains(WidgetState.selected)) {
                                    return tokens.lantern
                                        .withValues(alpha: 0.25);
                                  }
                                  return tokens.fieldFill;
                                }),
                                foregroundColor:
                                    WidgetStatePropertyAll(tokens.ink),
                                side: WidgetStatePropertyAll(
                                  BorderSide(color: tokens.surfaceBorder),
                                ),
                              ),
                            )
                          else
                            Text(
                              _roleLabel(state.role, l10n),
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: tokens.lantern,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          const SizedBox(height: 20),
                          TextFormField(
                            controller: _inviteCode,
                            enabled: !state.submitting,
                            textCapitalization: TextCapitalization.characters,
                            textInputAction: TextInputAction.done,
                            onChanged: context.read<JoinCubit>().setInviteCode,
                            onFieldSubmitted: (_) => _submit(context),
                            decoration: InputDecoration(
                              labelText: l10n.joinMosqueInviteCode,
                              filled: true,
                              fillColor: tokens.fieldFill,
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(tokens.radius),
                                borderSide:
                                    BorderSide(color: tokens.surfaceBorder),
                              ),
                            ),
                            style: TextStyle(color: tokens.ink),
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) {
                                return l10n.joinMosqueInviteRequired;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton(
                            onPressed: state.submitting || state.previewing
                                ? null
                                : () {
                                    context
                                        .read<JoinCubit>()
                                        .setInviteCode(_inviteCode.text);
                                    context.read<JoinCubit>().preview();
                                  },
                            child: state.previewing
                                ? SizedBox(
                                    height: 18,
                                    width: 18,
                                    child: NuqtaLoader(
                                      size: 8,
                                      color: tokens.onLantern,
                                    ),
                                  )
                                : Text(l10n.joinMosquePreview),
                          ),
                          if (state.previewLabel != null) ...[
                            const SizedBox(height: 12),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: tokens.surface,
                                borderRadius:
                                    BorderRadius.circular(tokens.radius),
                                border: Border.all(color: tokens.lantern),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Text(
                                  state.previewLabel!,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: tokens.ink,
                                  ),
                                ),
                              ),
                            ),
                          ],
                          if (state.errorMessage != null) ...[
                            const SizedBox(height: 16),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: theme.colorScheme.errorContainer,
                                borderRadius:
                                    BorderRadius.circular(tokens.radius),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Text(
                                  state.errorMessage!,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onErrorContainer,
                                  ),
                                ),
                              ),
                            ),
                          ],
                          if (state.success) ...[
                            const SizedBox(height: 16),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: tokens.lantern.withValues(alpha: 0.2),
                                borderRadius:
                                    BorderRadius.circular(tokens.radius),
                                border: Border.all(color: tokens.lantern),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Text(
                                  l10n.joinMosqueSuccess,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: tokens.ink,
                                  ),
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 24),
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: tokens.lantern,
                              foregroundColor: tokens.ink,
                            ),
                            onPressed: state.submitting
                                ? null
                                : () => _submit(context),
                            child: state.submitting
                                ? SizedBox(
                                    height: 22,
                                    width: 22,
                                    child: NuqtaLoader(
                                      size: 8,
                                      color: tokens.onLantern,
                                    ),
                                  )
                                : Text(l10n.joinMosqueSubmit),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _roleLabel(JoinRole role, AppLocalizations l10n) {
    return switch (role) {
      JoinRole.student => l10n.joinRoleStudent,
      JoinRole.teacher => l10n.joinRoleTeacher,
      JoinRole.parent => l10n.joinRoleParent,
    };
  }

  void _submit(BuildContext context) {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<JoinCubit>().submit(inviteCode: _inviteCode.text);
  }
}
