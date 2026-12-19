import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di.dart';
import '../../../../app/post_auth_redirect.dart';
import '../../../../app/theme/app_theme_tokens.dart';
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
    return Scaffold(
      body: LanternSkyBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: BlocConsumer<RegisterCubit, RegisterState>(
                  listener: (context, state) {
                    if (state.success) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.registerSuccess)),
                      );
                      context.go(
                        authRouteWithNext(
                          '/login',
                          GoRouterState.of(context).uri.queryParameters['next'],
                        ),
                      );
                    } else if (state.errorMessage != null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(state.errorMessage!)),
                      );
                    }
                  },
                  builder: (context, state) {
                    return Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            l10n.registerTitle,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 16),
                          const WorkspaceErrorBanner(),
                          LanternField(
                            controller: _name,
                            label: l10n.fieldFullName,
                          ),
                          const SizedBox(height: 12),
                          LanternField(
                            controller: _email,
                            label: l10n.emailLabel,
                            keyboardType: TextInputType.emailAddress,
                            validator: (value) {
                              final email = (value ?? '').trim();
                              final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                  .hasMatch(email);
                              return ok ? null : l10n.invalidEmail;
                            },
                          ),
                          const SizedBox(height: 12),
                          LanternField(
                            controller: _phone,
                            label: l10n.fieldPhoneOptional,
                            requiredField: false,
                          ),
                          const SizedBox(height: 12),
                          LanternField(
                            controller: _password,
                            label: l10n.passwordLabel,
                            obscure: true,
                            minLength: 8,
                          ),
                          const SizedBox(height: 12),
                          LanternField(
                            controller: _confirmPassword,
                            label: l10n.confirmPasswordLabel,
                            obscure: true,
                            minLength: 8,
                            validator: (value) {
                              if ((value ?? '').trim() != _password.text.trim()) {
                                return l10n.passwordsDoNotMatch;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            initialValue: _role,
                            decoration: InputDecoration(
                              labelText: l10n.fieldRole,
                              filled: true,
                              fillColor: tokens.fieldFill,
                            ),
                            items: [
                              DropdownMenuItem(
                                value: 'STUDENT',
                                child: Text(l10n.joinRoleStudent),
                              ),
                              DropdownMenuItem(
                                value: 'TEACHER',
                                child: Text(l10n.joinRoleTeacher),
                              ),
                              DropdownMenuItem(
                                value: 'PARENT',
                                child: Text(l10n.joinRoleParent),
                              ),
                              DropdownMenuItem(
                                value: 'MOSQUE_ADMIN',
                                child: Text(l10n.roleMosqueAdmin),
                              ),
                            ],
                            onChanged: (v) =>
                                setState(() => _role = v ?? 'STUDENT'),
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String?>(
                            initialValue: _gender,
                            decoration: InputDecoration(
                              labelText: l10n.fieldGenderOptional,
                              filled: true,
                              fillColor: tokens.fieldFill,
                            ),
                            items: [
                              DropdownMenuItem<String?>(
                                value: null,
                                child: Text(l10n.fieldNone),
                              ),
                              DropdownMenuItem<String?>(
                                value: 'MALE',
                                child: Text(l10n.genderMale),
                              ),
                              DropdownMenuItem<String?>(
                                value: 'FEMALE',
                                child: Text(l10n.genderFemale),
                              ),
                            ],
                            onChanged: (v) => setState(() => _gender = v),
                          ),
                          const SizedBox(height: 12),
                          LanternField(
                            controller: _dateOfBirth,
                            label: l10n.fieldDateOfBirthOptional,
                            requiredField: false,
                            validator: (value) {
                              final text = (value ?? '').trim();
                              if (text.isEmpty) return null;
                              return isIsoLocalDate(text)
                                  ? null
                                  : l10n.invalidDate;
                            },
                          ),
                          const SizedBox(height: 24),
                          LanternSubmitButton(
                            label: l10n.registerSubmit,
                            busy: state.submitting,
                            onPressed: () {
                              if (!(_formKey.currentState?.validate() ??
                                  false)) {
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
                          TextButton(
                            onPressed: () => context.go(
                              authRouteWithNext(
                                '/login',
                                GoRouterState.of(context)
                                    .uri
                                    .queryParameters['next'],
                              ),
                            ),
                            child: Text(l10n.loginButton),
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
}
