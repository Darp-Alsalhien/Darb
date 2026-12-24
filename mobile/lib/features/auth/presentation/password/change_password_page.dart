import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di.dart';
import '../../../../app/theme/app_theme_tokens.dart';
import '../../../../core/ui/darb_metrics.dart';
import '../../../../core/ui/lantern_form.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/repositories/auth_repository.dart';
import 'change_password_cubit.dart';

class ChangePasswordPage extends StatelessWidget {
  const ChangePasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ChangePasswordCubit(getIt<AuthRepository>()),
      child: const _ChangePasswordView(),
    );
  }
}

class _ChangePasswordView extends StatefulWidget {
  const _ChangePasswordView();

  @override
  State<_ChangePasswordView> createState() => _ChangePasswordViewState();
}

class _ChangePasswordViewState extends State<_ChangePasswordView> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    return BlocConsumer<ChangePasswordCubit, ChangePasswordState>(
      listener: (context, state) {
        if (state.success) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(l10n.changePasswordSuccess)));
          if (context.canPop()) context.pop();
        } else if (state.errorMessage != null) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.errorMessage!)));
        }
      },
      builder: (context, state) {
        return LanternPage(
          title: l10n.changePasswordTitle,
          bottomBar: LanternSubmitButton(
            label: l10n.changePasswordSubmit,
            busy: state.submitting,
            onPressed: () {
              if (!(_formKey.currentState?.validate() ?? false)) {
                return;
              }
              context.read<ChangePasswordCubit>().submit(
                currentPassword: _current.text,
                newPassword: _next.text,
              );
            },
          ),
          child: AutofillGroup(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  DarbSpace.pageGutter,
                  DarbSpace.md,
                  DarbSpace.pageGutter,
                  DarbSpace.lg,
                ),
                children: [
                  Text(
                    l10n.changePasswordLead,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: tokens.muted),
                  ),
                  const SizedBox(height: DarbSpace.lg),
                  LanternField(
                    controller: _current,
                    label: l10n.fieldCurrentPassword,
                    obscure: true,
                    autofillHints: const [AutofillHints.password],
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: DarbSpace.sm),
                  LanternField(
                    controller: _next,
                    label: l10n.fieldNewPassword,
                    obscure: true,
                    minLength: 8,
                    helper: l10n.passwordMinLength,
                    autofillHints: const [AutofillHints.newPassword],
                    textInputAction: TextInputAction.done,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
