import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../features/auth/presentation/session/auth_session_cubit.dart';
import '../features/auth/presentation/session/auth_session_state.dart';
import '../features/settings/presentation/locale_cubit.dart';
import '../features/workspace/presentation/mosque_context_cubit.dart';
import '../features/workspace/presentation/selected_child_cubit.dart';
import '../features/workspace/presentation/workspace_cubit.dart';
import '../features/workspace/presentation/workspace_state.dart';
import '../core/l10n/app_l10n.dart';
import '../core/l10n/western_digits.dart';
import '../core/network/audit_reason.dart';
import '../l10n/app_localizations.dart';
import 'di.dart';
import 'router.dart';
import 'theme/app_theme.dart';

class DarbApp extends StatefulWidget {
  const DarbApp({super.key});

  @override
  State<DarbApp> createState() => _DarbAppState();
}

class _DarbAppState extends State<DarbApp> with WidgetsBindingObserver {
  late final AuthSessionCubit _sessionCubit = getIt<AuthSessionCubit>();
  late final WorkspaceCubit _workspaceCubit = getIt<WorkspaceCubit>();
  late final SelectedChildCubit _selectedChildCubit = getIt<SelectedChildCubit>();
  late final MosqueContextCubit _mosqueContextCubit = getIt<MosqueContextCubit>();
  late final LocaleCubit _localeCubit = getIt<LocaleCubit>();
  late final _router = createRouter(_sessionCubit, _workspaceCubit);
  StreamSubscription<AuthSessionState>? _authSub;
  StreamSubscription<WorkspaceState>? _workspaceSub;

  @override
  void initState() {
    useWesternDigitsInArabic();
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_localeCubit.restore());
    _authSub = _sessionCubit.stream.listen((state) {
      if (state is AuthSessionAuthenticated) {
        unawaited(_workspaceCubit.load());
      } else if (state is AuthSessionUnauthenticated) {
        _mosqueContextCubit.clear();
        _selectedChildCubit.clear();
        getIt<AuditReasonHolder>().reason = null;
        _workspaceCubit.reset();
      }
    });
    unawaited(_sessionCubit.restore());
    _workspaceSub = _workspaceCubit.stream.listen((state) {
      final profile = state.mapOrNull(ready: (s) => s.profile);
      _selectedChildCubit.syncFromProfile(profile);
      _mosqueContextCubit.syncFromProfile(profile);
    });
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    setState(() {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_authSub?.cancel() ?? Future<void>.value());
    unawaited(_workspaceSub?.cancel() ?? Future<void>.value());
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _sessionCubit),
        BlocProvider.value(value: _workspaceCubit),
        BlocProvider.value(value: _selectedChildCubit),
        BlocProvider.value(value: _mosqueContextCubit),
        BlocProvider.value(value: _localeCubit),
      ],
      child: BlocBuilder<LocaleCubit, Locale?>(
        builder: (context, locale) {
          final typeLocale = _typeLocale(locale);
          return MaterialApp.router(
            title: 'Darb',
            theme: AppTheme.build(kLightTheme, locale: typeLocale),
            darkTheme: AppTheme.build(kDarkTheme, locale: typeLocale),
            themeMode: ThemeMode.system,
            locale: locale,
            routerConfig: _router,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) {
              AppL10n.current = AppLocalizations.of(context);
              return child ?? const SizedBox.shrink();
            },
          );
        },
      ),
    );
  }

  Locale _typeLocale(Locale? override) {
    if (override != null) return override;
    final locales = WidgetsBinding.instance.platformDispatcher.locales;
    if (locales.isNotEmpty) return locales.first;
    return WidgetsBinding.instance.platformDispatcher.locale;
  }
}
