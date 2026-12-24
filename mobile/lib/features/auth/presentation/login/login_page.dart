import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di.dart';
import '../../../../app/post_auth_redirect.dart';
import '../../../../core/ui/darb_mark.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../workspace/presentation/workspace_error_banner.dart';
import '../session/auth_session_cubit.dart';
import '../widgets/lantern_sky_background.dart';
import 'login_cubit.dart';
import 'login_state.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LoginCubit(
        loginUseCase: getIt(),
        sessionCubit: context.read<AuthSessionCubit>(),
      ),
      child: const _LoginView(),
    );
  }
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      body: LanternSkyBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: BlocConsumer<LoginCubit, LoginState>(
                  listenWhen: (p, c) =>
                      p.errorMessage != c.errorMessage &&
                      c.errorMessage != null,
                  listener: (context, state) {
                    final msg = state.errorMessage ?? l10n.loginFailed;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(msg)),
                    );
                  },
                  builder: (context, state) {
                    return Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 24),
                          Icon(
                            Icons.lightbulb_outline,
                            size: 48,
                            color: theme.colorScheme.primary,
                            semanticLabel: l10n.appTitle,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            l10n.appTitle,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l10n.loginTitle,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.loginSubtitle,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 32),
                          const WorkspaceErrorBanner(),
                          TextFormField(
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                            autofillHints: const [AutofillHints.email],
                            textInputAction: TextInputAction.next,
                            decoration: InputDecoration(
                              labelText: l10n.emailLabel,
                            ),
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) {
                                return l10n.fieldRequired;
                              }
                              if (!v.contains('@')) {
                                return l10n.invalidEmail;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _password,
                            obscureText: true,
                            autofillHints: const [AutofillHints.password],
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => _submit(context),
                            decoration: InputDecoration(
                              labelText: l10n.passwordLabel,
                            ),
                            validator: (v) {
                              if (v == null || v.isEmpty) {
                                return l10n.fieldRequired;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 24),
                          FilledButton(
                            onPressed: state.submitting
                                ? null
                                : () => _submit(context),
                            child: state.submitting
                                ? NuqtaLoader(
                                    size: 8,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onPrimary,
                                    semanticsLabel: l10n.loadingLabel,
                                  )
                                : Text(l10n.loginButton),
                          ),
                          TextButton(
                            onPressed: () => context.go(
                              authRouteWithNext(
                                '/register',
                                GoRouterState.of(context)
                                    .uri
                                    .queryParameters['next'],
                              ),
                            ),
                            child: Text(l10n.registerCta),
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

  void _submit(BuildContext context) {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<LoginCubit>().submit(
          email: _email.text,
          password: _password.text,
        );
  }
}
