import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di.dart';
import '../../../../app/post_auth_redirect.dart';
import '../../../../app/theme/app_theme_tokens.dart';
import '../../../../core/ui/darb_chrome.dart';
import '../../../../core/ui/darb_mark.dart';
import '../../../../core/ui/darb_metrics.dart';
import '../../../../core/ui/lantern_form.dart';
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
  final _passwordFocus = FocusNode();
  bool _obscure = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _passwordFocus.dispose();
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
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxHeight < 560;
              final markSize = compact ? 72.0 : 88.0;
              return Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    DarbSpace.pageGutter,
                    DarbSpace.sm,
                    DarbSpace.pageGutter,
                    DarbSpace.md,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: 420,
                      minHeight: (constraints.maxHeight - DarbSpace.xl).clamp(
                        0,
                        double.infinity,
                      ),
                    ),
                    child: IntrinsicHeight(
                      child: BlocConsumer<LoginCubit, LoginState>(
                        listenWhen: (p, c) =>
                            p.errorMessage != c.errorMessage &&
                            c.errorMessage != null,
                        listener: (context, state) {
                          final msg = state.errorMessage ?? l10n.loginFailed;
                          ScaffoldMessenger.of(context)
                              .showSnackBar(SnackBar(content: Text(msg)));
                        },
                        builder: (context, state) {
                          return AutofillGroup(
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  DarbEntrance(
                                    child: _LoginEmblem(markSize: markSize),
                                  ),
                                  SizedBox(
                                    height: compact
                                        ? DarbSpace.xs
                                        : DarbSpace.sm,
                                  ),
                                  DarbEntrance(
                                    index: 1,
                                    child: Semantics(
                                      header: true,
                                      child: Text(
                                        l10n.appTitle,
                                        textAlign: TextAlign.center,
                                        style: theme.textTheme.displayLarge,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: DarbSpace.xs),
                                  DarbEntrance(
                                    index: 2,
                                    child: Column(
                                      children: [
                                        Text(
                                          l10n.loginTitle,
                                          textAlign: TextAlign.center,
                                          style: theme.textTheme.titleMedium,
                                        ),
                                        const SizedBox(height: DarbSpace.xxs),
                                        Text(
                                          l10n.loginSubtitle,
                                          textAlign: TextAlign.center,
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(color: tokens.muted),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (!compact) const Spacer(),
                                  const SizedBox(height: DarbSpace.md),
                                  const WorkspaceErrorBanner(),
                                  TextFormField(
                                    controller: _email,
                                    keyboardType: TextInputType.emailAddress,
                                    textDirection: TextDirection.ltr,
                                    autofillHints: const [
                                      AutofillHints.username,
                                      AutofillHints.email,
                                    ],
                                    textInputAction: TextInputAction.next,
                                    onFieldSubmitted: (_) =>
                                        _passwordFocus.requestFocus(),
                                    style: theme.textTheme.bodyLarge?.copyWith(
                                      color: tokens.ink,
                                    ),
                                    decoration: InputDecoration(
                                      labelText: l10n.emailLabel,
                                      floatingLabelBehavior:
                                          lanternLabelBehavior(context),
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
                                  const SizedBox(height: DarbSpace.sm),
                                  TextFormField(
                                    controller: _password,
                                    focusNode: _passwordFocus,
                                    obscureText: _obscure,
                                    keyboardType: TextInputType.visiblePassword,
                                    autofillHints: const [
                                      AutofillHints.password,
                                    ],
                                    textInputAction: TextInputAction.done,
                                    onFieldSubmitted: (_) => _submit(context),
                                    style: theme.textTheme.bodyLarge?.copyWith(
                                      color: tokens.ink,
                                    ),
                                    decoration: InputDecoration(
                                      labelText: l10n.passwordLabel,
                                      floatingLabelBehavior:
                                          lanternLabelBehavior(context),
                                      suffixIcon: IconButton(
                                        tooltip: _obscure
                                            ? l10n.showPassword
                                            : l10n.hidePassword,
                                        onPressed: () => setState(
                                          () => _obscure = !_obscure,
                                        ),
                                        icon: Icon(
                                          _obscure
                                              ? Icons.visibility_outlined
                                              : Icons.visibility_off_outlined,
                                        ),
                                      ),
                                    ),
                                    validator: (v) {
                                      if (v == null || v.isEmpty) {
                                        return l10n.fieldRequired;
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: DarbSpace.lg),
                                  LanternSubmitButton(
                                    label: l10n.loginButton,
                                    busy: state.submitting,
                                    onPressed: () => _submit(context),
                                  ),
                                  const SizedBox(height: DarbSpace.xs),
                                  TextButton(
                                    style: TextButton.styleFrom(
                                      minimumSize: const Size.fromHeight(44),
                                    ),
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
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              );
            },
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

/// Brand mark with the lantern glow centred on it by layout.
class _LoginEmblem extends StatelessWidget {
  const _LoginEmblem({required this.markSize});

  final double markSize;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final glowRadius = markSize * 1.55;
    return SizedBox(
      height: markSize + DarbSpace.lg,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _LoginPathPainter(
                gold: tokens.gold,
                rtl: Directionality.of(context) == TextDirection.rtl,
              ),
            ),
          ),
          LanternGlow(
            key: const Key('login-emblem-glow'),
            radius: glowRadius,
            child: DarbMark(size: markSize),
          ),
        ],
      ),
    );
  }
}

/// One shallow arch behind the mark — the path, used once.
class _LoginPathPainter extends CustomPainter {
  _LoginPathPainter({required this.gold, required this.rtl});

  final Color gold;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    double x(double t) => rtl ? size.width * (1 - t) : size.width * t;
    final y = size.height * 0.72;
    final crest = size.height * 0.18;
    final path = Path()
      ..moveTo(x(0.04), y)
      ..cubicTo(x(0.28), y, x(0.38), crest, x(0.5), crest)
      ..cubicTo(x(0.62), crest, x(0.72), y, x(0.96), y);
    canvas.drawPath(
      path,
      Paint()
        ..color = gold.withValues(alpha: 0.38)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _LoginPathPainter oldDelegate) =>
      oldDelegate.gold != gold || oldDelegate.rtl != rtl;
}
