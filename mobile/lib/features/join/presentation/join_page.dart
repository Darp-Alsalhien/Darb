import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../app/nav/role_nav.dart';
import '../../../app/theme/app_theme_tokens.dart';
import '../../../core/ui/darb_app_bar.dart';
import '../../../core/ui/darb_card.dart';
import '../../../core/ui/darb_chrome.dart';
import '../../../core/ui/darb_fields.dart';
import '../../../core/ui/darb_mark.dart';
import '../../../core/ui/darb_metrics.dart';
import '../../../core/ui/darb_status.dart';
import '../../../core/ui/iso_options.dart';
import '../../../core/ui/lantern_form.dart';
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
  const JoinPage({super.key, this.cubit, this.initialCode, this.initialRole});

  final JoinCubit? cubit;
  final String? initialCode;
  final String? initialRole;

  @override
  Widget build(BuildContext context) {
    final child = _JoinView(initialCode: initialCode, initialRole: initialRole);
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
      extendBodyBehindAppBar: true,
      appBar: DarbAppBar(
        title: l10n.joinMosqueTitle,
        backgroundColor: Colors.transparent,
      ),
      body: LanternSkyBackground(
        child: SafeArea(
          bottom: false,
          child: BlocConsumer<JoinCubit, JoinState>(
            listenWhen: (prev, next) => !prev.success && next.success,
            listener: (context, state) async {
              if (!state.success) return;
              await context.read<WorkspaceCubit>().load();
              if (!context.mounted) return;
              final role = context.read<AuthSessionCubit>().state.mapOrNull(
                authenticated: (s) => s.session.role,
              );
              if (role != null) {
                context.go(defaultLandingPath(role));
              }
            },
            builder: (context, state) {
              return Column(
                children: [
                  Expanded(
                    child: Center(
                      child: Form(
                        key: _formKey,
                        child: ListView(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            DarbSpace.pageGutter,
                            DarbSpace.sm,
                            DarbSpace.pageGutter,
                            DarbSpace.md,
                          ),
                          children: [
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 420),
                              child: DarbEntrance(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Semantics(
                                      header: true,
                                      child: Text(
                                        l10n.joinMosqueSubtitle,
                                        style: theme.textTheme.titleLarge,
                                      ),
                                    ),
                                    const SizedBox(height: DarbSpace.xs),
                                    Text(
                                      l10n.joinMosqueHint,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(color: tokens.muted),
                                    ),
                                    const SizedBox(height: DarbSpace.lg),
                                    _InviteCodeField(
                                      controller: _inviteCode,
                                      enabled: !state.submitting,
                                      onChanged: context
                                          .read<JoinCubit>()
                                          .setInviteCode,
                                      onSubmitted: () => _submit(context),
                                      onPaste: () => _paste(context),
                                    ),
                                    const SizedBox(height: DarbSpace.md),
                                    if (!_roleLocked)
                                      DarbChoiceField<JoinRole>(
                                        label: l10n.fieldRole,
                                        values: JoinRole.values,
                                        labelOf: (role) =>
                                            _roleLabel(role, l10n),
                                        selected: state.role,
                                        enabled: !state.submitting,
                                        onChanged: (role) => context
                                            .read<JoinCubit>()
                                            .setRole(role),
                                      )
                                    else
                                      Align(
                                        alignment:
                                            AlignmentDirectional.centerStart,
                                        child: StatusPill(
                                          label: _roleLabel(state.role, l10n),
                                          tone: StatusTone.neutral,
                                        ),
                                      ),
                                    const SizedBox(height: DarbSpace.sm),
                                    OutlinedButton(
                                      style: OutlinedButton.styleFrom(
                                        minimumSize: const Size.fromHeight(48),
                                      ),
                                      onPressed:
                                          state.submitting || state.previewing
                                          ? null
                                          : () {
                                              context
                                                  .read<JoinCubit>()
                                                  .setInviteCode(
                                                    _inviteCode.text,
                                                  );
                                              context
                                                  .read<JoinCubit>()
                                                  .preview();
                                            },
                                      child: state.previewing
                                          ? NuqtaLoader(
                                              size: 8,
                                              color: tokens.lantern,
                                              semanticsLabel: l10n.loadingLabel,
                                            )
                                          : Text(l10n.joinMosquePreview),
                                    ),
                                    if (state.previewLabel != null) ...[
                                      const SizedBox(height: DarbSpace.md),
                                      _PreviewPlace(label: state.previewLabel!),
                                    ],
                                    if (state.errorMessage != null) ...[
                                      const SizedBox(height: DarbSpace.md),
                                      _ToneBanner(
                                        tone: StatusTone.danger,
                                        text: state.errorMessage!,
                                      ),
                                    ],
                                    if (state.success) ...[
                                      const SizedBox(height: DarbSpace.md),
                                      _ToneBanner(
                                        tone: StatusTone.success,
                                        text: l10n.joinMosqueSuccess,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  DarbBottomBar(
                    child: LanternSubmitButton(
                      label: l10n.joinMosqueSubmit,
                      busy: state.submitting,
                      onPressed: () => _submit(context),
                    ),
                  ),
                ],
              );
            },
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

  Future<void> _paste(BuildContext context) async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim();
    if (text == null || text.isEmpty) return;
    _inviteCode.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    if (!context.mounted) return;
    context.read<JoinCubit>().setInviteCode(text);
  }

  void _submit(BuildContext context) {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<JoinCubit>().submit(inviteCode: _inviteCode.text);
  }
}

class _InviteCodeField extends StatelessWidget {
  const _InviteCodeField({
    required this.controller,
    required this.enabled,
    required this.onChanged,
    required this.onSubmitted,
    required this.onPaste,
  });

  final TextEditingController controller;
  final bool enabled;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;
  final VoidCallback onPaste;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    final theme = Theme.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return TextFormField(
      controller: controller,
      enabled: enabled,
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
      textCapitalization: TextCapitalization.characters,
      textInputAction: TextInputAction.done,
      keyboardType: TextInputType.visiblePassword,
      enableSuggestions: false,
      autocorrect: false,
      style: theme.textTheme.headlineSmall?.copyWith(
        color: tokens.ink,
        letterSpacing: rtl ? 0 : 3.2,
      ),
      onChanged: onChanged,
      onFieldSubmitted: (_) => onSubmitted(),
      decoration: InputDecoration(
        labelText: l10n.joinMosqueInviteCode,
        floatingLabelBehavior: lanternLabelBehavior(context),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: DarbSpace.md,
          vertical: DarbSpace.lg,
        ),
        suffixIcon: IconButton(
          tooltip: l10n.pasteInviteCode,
          onPressed: enabled ? onPaste : null,
          icon: const Icon(Icons.content_paste_outlined),
        ),
      ),
      validator: (v) {
        if (v == null || v.trim().isEmpty) {
          return l10n.joinMosqueInviteRequired;
        }
        return null;
      },
    );
  }
}

class _PreviewPlace extends StatelessWidget {
  const _PreviewPlace({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    final theme = Theme.of(context);
    final parts = label.split(' · ');
    final name = parts.first;
    final rawRest = parts.length > 1 ? parts.sublist(1).join(' · ') : null;
    final rest = rawRest == null
        ? null
        : _localizeCountryCode(l10n, rawRest);
    return DarbCard(
      child: Column(
        children: [
          const Nuqta(size: 8),
          const SizedBox(height: DarbSpace.xs),
          Text(
            name,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          if (rest != null && rest.isNotEmpty) ...[
            const SizedBox(height: DarbSpace.xxs),
            Text(
              rest,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: tokens.muted),
            ),
          ],
        ],
      ),
    );
  }
}

String _localizeCountryCode(AppLocalizations l10n, String address) {
  final parts = address.split(', ');
  if (parts.isEmpty) return address;
  final last = parts.last.trim();
  if (!isIsoCountryCode(last)) return address;
  return [
    ...parts.sublist(0, parts.length - 1),
    countryLabel(l10n, last),
  ].join(', ');
}

class _ToneBanner extends StatelessWidget {
  const _ToneBanner({required this.tone, required this.text});

  final StatusTone tone;
  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final colors = toneColors(tokens, tone);
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.background,
          borderRadius: BorderRadius.circular(DarbRadius.control),
        ),
        child: Padding(
          padding: const EdgeInsets.all(DarbSpace.sm),
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: colors.foreground),
          ),
        ),
      ),
    );
  }
}
