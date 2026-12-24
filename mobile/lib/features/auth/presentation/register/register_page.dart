import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di.dart';
import '../../../../app/post_auth_redirect.dart';
import '../../../../app/theme/app_theme_tokens.dart';
import '../../../../core/ui/darb_chrome.dart';
import '../../../../core/ui/darb_fields.dart';
import '../../../../core/ui/darb_list.dart';
import '../../../../core/ui/darb_mark.dart';
import '../../../../core/ui/darb_metrics.dart';
import '../../../../core/ui/form_guards.dart';
import '../../../../core/ui/lantern_form.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../workspace/presentation/workspace_error_banner.dart';
import '../../domain/repositories/auth_repository.dart';
import '../widgets/lantern_sky_background.dart';
import 'register_cubit.dart';

class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RegisterCubit(getIt<AuthRepository>()),
      child: const _RegisterView(),
    );
  }
}

class _RegisterView extends StatefulWidget {
  const _RegisterView();

  @override
  State<_RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<_RegisterView> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  final _dateOfBirth = TextEditingController();
  String _role = 'STUDENT';
  String? _gender;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    _dateOfBirth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      body: LanternSkyBackground(
        child: SafeArea(
          child: BlocConsumer<RegisterCubit, RegisterState>(
            listener: (context, state) {
              if (state.success) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(l10n.registerSuccess)));
                context.go(
                  authRouteWithNext(
                    '/login',
                    GoRouterState.of(context).uri.queryParameters['next'],
                  ),
                );
              } else if (state.errorMessage != null) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(state.errorMessage!)));
              }
            },
            builder: (context, state) {
              return LayoutBuilder(
                builder: (context, constraints) {
                  final compact = constraints.maxHeight < 640;
                  return Column(
                    children: [
                      Expanded(
                        child: Center(
                          child: AutofillGroup(
                            child: Form(
                              key: _formKey,
                              child: ListView(
                                padding: const EdgeInsetsDirectional.fromSTEB(
                                  DarbSpace.pageGutter,
                                  DarbSpace.sm,
                                  DarbSpace.pageGutter,
                                  DarbSpace.lg,
                                ),
                                children: [
                                  ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: 420,
                                    ),
                                    child: DarbEntrance(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          Center(
                                            child: DarbMark(
                                              size: compact ? 36 : 48,
                                            ),
                                          ),
                                          SizedBox(
                                            height: compact
                                                ? DarbSpace.xs
                                                : DarbSpace.sm,
                                          ),
                                          Semantics(
                                            header: true,
                                            child: Text(
                                              l10n.registerTitle,
                                              textAlign: TextAlign.center,
                                              style: compact
                                                  ? theme.textTheme.titleLarge
                                                  : theme
                                                        .textTheme
                                                        .headlineSmall,
                                            ),
                                          ),
                                          const SizedBox(height: DarbSpace.xs),
                                          Text(
                                            l10n.registerSubtitle,
                                            textAlign: TextAlign.center,
                                            style: theme.textTheme.bodyMedium
                                                ?.copyWith(color: tokens.muted),
                                          ),
                                          SizedBox(
                                            height: compact
                                                ? DarbSpace.sm
                                                : DarbSpace.md,
                                          ),
                                          const WorkspaceErrorBanner(),
                                          DarbSectionHeader(
                                            title: l10n.sectionDetails,
                                          ),
                                          LanternField(
                                            controller: _name,
                                            label: l10n.fieldFullName,
                                            autofillHints: const [
                                              AutofillHints.name,
                                            ],
                                            textInputAction:
                                                TextInputAction.next,
                                          ),
                                          const SizedBox(height: DarbSpace.sm),
                                          TextFormField(
                                            controller: _email,
                                            keyboardType:
                                                TextInputType.emailAddress,
                                            textDirection: TextDirection.ltr,
                                            autofillHints: const [
                                              AutofillHints.email,
                                            ],
                                            textInputAction:
                                                TextInputAction.next,
                                            style: theme.textTheme.bodyLarge
                                                ?.copyWith(color: tokens.ink),
                                            decoration: InputDecoration(
                                              labelText: l10n.emailLabel,
                                            ),
                                            validator: (value) {
                                              final email = (value ?? '')
                                                  .trim();
                                              if (email.isEmpty) {
                                                return l10n.fieldRequired;
                                              }
                                              final ok = RegExp(
                                                r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                                              ).hasMatch(email);
                                              return ok
                                                  ? null
                                                  : l10n.invalidEmail;
                                            },
                                          ),
                                          const SizedBox(height: DarbSpace.sm),
                                          LanternField(
                                            controller: _password,
                                            label: l10n.passwordLabel,
                                            obscure: true,
                                            minLength: 8,
                                            autofillHints: const [
                                              AutofillHints.newPassword,
                                            ],
                                            textInputAction:
                                                TextInputAction.next,
                                          ),
                                          const SizedBox(height: DarbSpace.md),
                                          LanternField(
                                            controller: _confirmPassword,
                                            label: l10n.confirmPasswordLabel,
                                            obscure: true,
                                            minLength: 8,
                                            autofillHints: const [
                                              AutofillHints.newPassword,
                                            ],
                                            textInputAction:
                                                TextInputAction.next,
                                            validator: (value) {
                                              if ((value ?? '').trim() !=
                                                  _password.text.trim()) {
                                                return l10n.passwordsDoNotMatch;
                                              }
                                              return null;
                                            },
                                          ),
                                          const SizedBox(height: DarbSpace.lg),
                                          DarbChoiceField<String>(
                                            label: l10n.fieldRole,
                                            values: const [
                                              'STUDENT',
                                              'TEACHER',
                                              'PARENT',
                                              'MOSQUE_ADMIN',
                                            ],
                                            labelOf: (role) =>
                                                _roleLabel(role, l10n),
                                            selected: _role,
                                            onChanged: (v) =>
                                                setState(() => _role = v),
                                          ),
                                          const SizedBox(height: DarbSpace.lg),
                                          DarbSectionHeader(
                                            title: l10n.sectionOptional,
                                          ),
                                          TextFormField(
                                            controller: _phone,
                                            keyboardType: TextInputType.phone,
                                            textDirection: TextDirection.ltr,
                                            autofillHints: const [
                                              AutofillHints.telephoneNumber,
                                            ],
                                            textInputAction:
                                                TextInputAction.next,
                                            style: theme.textTheme.bodyLarge
                                                ?.copyWith(color: tokens.ink),
                                            decoration: InputDecoration(
                                              labelText:
                                                  l10n.fieldPhoneOptional,
                                            ),
                                          ),
                                          const SizedBox(height: DarbSpace.sm),
                                          DarbChoiceField<String?>(
                                            label: l10n.fieldGenderOptional,
                                            requiredField: false,
                                            values: const [
                                              null,
                                              'MALE',
                                              'FEMALE',
                                            ],
                                            labelOf: (value) => switch (value) {
                                              'MALE' => l10n.genderMale,
                                              'FEMALE' => l10n.genderFemale,
                                              _ => l10n.fieldNone,
                                            },
                                            selected: _gender,
                                            onChanged: (v) =>
                                                setState(() => _gender = v),
                                          ),
                                          const SizedBox(height: DarbSpace.sm),
                                          DarbDateField(
                                            controller: _dateOfBirth,
                                            label:
                                                l10n.fieldDateOfBirthOptional,
                                            requiredField: false,
                                            allowClear: true,
                                            lastDate: DateTime.now(),
                                            validator: (value) {
                                              final text = (value ?? '').trim();
                                              if (text.isEmpty) return null;
                                              return isIsoLocalDate(text)
                                                  ? null
                                                  : l10n.invalidDate;
                                            },
                                          ),
                                          const SizedBox(height: DarbSpace.md),
                                          TextButton(
                                            style: TextButton.styleFrom(
                                              minimumSize:
                                                  const Size.fromHeight(44),
                                            ),
                                            onPressed: () => context.go(
                                              authRouteWithNext(
                                                '/login',
                                                GoRouterState.of(context)
                                                    .uri
                                                    .queryParameters['next'],
                                              ),
                                            ),
                                            child: Text(l10n.haveAccountCta),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      DarbBottomBar(
                        child: LanternSubmitButton(
                          label: l10n.registerSubmit,
                          busy: state.submitting,
                          onPressed: () {
                            if (!(_formKey.currentState?.validate() ?? false)) {
                              return;
                            }
                            context.read<RegisterCubit>().submit(
                              fullName: _name.text,
                              email: _email.text,
                              password: _password.text,
                              phone: _phone.text,
                              role: _role,
                              gender: _gender,
                              dateOfBirth: _dateOfBirth.text,
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  String _roleLabel(String role, AppLocalizations l10n) {
    return switch (role) {
      'TEACHER' => l10n.joinRoleTeacher,
      'PARENT' => l10n.joinRoleParent,
      'MOSQUE_ADMIN' => l10n.roleMosqueAdmin,
      _ => l10n.joinRoleStudent,
    };
  }
}
