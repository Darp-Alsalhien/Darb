import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../app/nav/role_nav.dart';
import '../../../app/post_auth_redirect.dart';
import '../../../app/theme/app_theme_tokens.dart';
import '../../../core/ui/invite_codes_card.dart';
import '../../../core/ui/iso_options.dart';
import '../../../core/ui/lantern_form.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/session/auth_session_cubit.dart';
import '../../auth/presentation/session/auth_session_state.dart';
import '../../join/domain/entities/join_role.dart';
import '../../workspace/presentation/workspace_cubit.dart';
import '../../workspace/presentation/workspace_state.dart';
import '../domain/repositories/onboarding_repository.dart';
import 'onboarding_cubit.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({
    super.key,
    this.initialCode,
    this.initialRole,
  });

  final String? initialCode;
  final String? initialRole;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OnboardingCubit(getIt<OnboardingRepository>()),
      child: _OnboardingView(
        initialCode: initialCode,
        initialRole: initialRole,
      ),
    );
  }
}

class _OnboardingView extends StatefulWidget {
  const _OnboardingView({this.initialCode, this.initialRole});

  final String? initialCode;
  final String? initialRole;

  @override
  State<_OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<_OnboardingView> {
  final _name = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  String? _mosqueCountry;
  String? _timezone = kDefaultTimeZone;
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _adminCode = TextEditingController();
  final _search = TextEditingController();
  String? _searchCountry;
  final _searchCity = TextEditingController();

  @override
  void initState() {
    super.initState();
    final code = widget.initialCode?.trim();
    if (code != null && code.isNotEmpty) {
      _adminCode.text = code;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _city.dispose();
    _state.dispose();
    _phone.dispose();
    _email.dispose();
    _adminCode.dispose();
    _search.dispose();
    _searchCity.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    final role = context.select<AuthSessionCubit, String>(
      (c) => c.state.mapOrNull(authenticated: (s) => s.session.role) ?? '',
    );
    final pending = context.select<WorkspaceCubit, bool>((c) {
      final profile = c.state.mapOrNull(ready: (s) => s.profile);
      return profile?.membershipStatus?.toUpperCase() == 'PENDING';
    });
    final pendingMosque = context.select<WorkspaceCubit, String?>((c) {
      return c.state.mapOrNull(ready: (s) => s.profile?.pendingMosqueName);
    });
    final inviteCode = widget.initialCode?.trim();

    return LanternPage(
      title: l10n.onboardingTitle,
      actions: [
        TextButton(
          onPressed: () => context.read<AuthSessionCubit>().logout(),
          child: Text(l10n.logoutButton),
        ),
      ],
      child: BlocConsumer<OnboardingCubit, OnboardingState>(
        listener: (context, state) async {
          if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.errorMessage!)),
            );
          }
          if (state.success) {
            await context.read<WorkspaceCubit>().load();
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.onboardingSuccess)),
            );
            if (state.inviteCodes != null) return;
            final role = context.read<AuthSessionCubit>().state.mapOrNull(
                  authenticated: (s) => s.session.role,
                );
            if (role != null) {
              context.go(defaultLandingPath(role));
            }
          }
        },
        builder: (context, state) {
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (pending) ...[
                Text(
                  (pendingMosque != null && pendingMosque.isNotEmpty)
                      ? l10n.onboardingPendingMosque(pendingMosque)
                      : l10n.onboardingPending,
                  style: TextStyle(color: tokens.muted),
                ),
                const SizedBox(height: 12),
                if (role == 'TEACHER' || role == 'STUDENT')
                  LanternSubmitButton(
                    label: l10n.onboardingCancelRequest,
                    busy: state.busy,
                    onPressed: () =>
                        context.read<OnboardingCubit>().cancelRequest(),
                  ),
                const SizedBox(height: 24),
              ],
              if (role == 'MOSQUE_ADMIN') ...[
                Text(l10n.onboardingCreateMosque,
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                LanternField(controller: _name, label: l10n.fieldMosqueName),
                const SizedBox(height: 8),
                LanternField(controller: _city, label: l10n.fieldCity),
                const SizedBox(height: 8),
                LanternField(controller: _state, label: l10n.fieldState),
                const SizedBox(height: 8),
                IsoCountryDropdown(
                  label: l10n.fieldCountry,
                  value: _mosqueCountry,
                  onChanged: (value) => setState(() => _mosqueCountry = value),
                ),
                const SizedBox(height: 8),
                CanonicalTimeZoneDropdown(
                  label: l10n.fieldTimezoneOptional,
                  value: _timezone,
                  onChanged: (value) => setState(() => _timezone = value),
                ),
                const SizedBox(height: 8),
                LanternField(
                  controller: _phone,
                  label: l10n.fieldPhoneOptional,
                  requiredField: false,
                ),
                const SizedBox(height: 8),
                LanternField(
                  controller: _email,
                  label: l10n.emailLabel,
                  requiredField: false,
                ),
                const SizedBox(height: 12),
                LanternSubmitButton(
                  label: l10n.onboardingCreateMosque,
                  busy: state.busy,
                  onPressed: () => context.read<OnboardingCubit>().onboardMosque(
                        name: _name.text,
                        city: _city.text,
                        addressState: _state.text,
                        phone: _phone.text,
                        email: _email.text,
                        addressCountry: _mosqueCountry,
                        timezone: _timezone,
                      ),
                ),
                if (state.inviteCodes != null) ...[
                  const SizedBox(height: 12),
                  InviteCodesCard(codes: state.inviteCodes),
                  const SizedBox(height: 8),
                  LanternSubmitButton(
                    label: l10n.onboardingContinue,
                    onPressed: () {
                      final role = context
                          .read<AuthSessionCubit>()
                          .state
                          .mapOrNull(authenticated: (s) => s.session.role);
                      if (role != null) {
                        context.go(defaultLandingPath(role));
                      }
                    },
                  ),
                ],
                const SizedBox(height: 24),
                Text(l10n.onboardingJoinExisting,
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                LanternField(
                  controller: _adminCode,
                  label: l10n.joinMosqueInviteCode,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: state.busy
                            ? null
                            : () => context
                                .read<OnboardingCubit>()
                                .previewAdminJoin(_adminCode.text),
                        child: Text(l10n.joinMosquePreview),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: LanternSubmitButton(
                        label: l10n.joinMosqueSubmit,
                        busy: state.busy,
                        onPressed: () => context
                            .read<OnboardingCubit>()
                            .joinAsAdmin(_adminCode.text),
                      ),
                    ),
                  ],
                ),
                if (state.previewName != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(state.previewName!),
                  ),
              ] else ...[
                if (inviteCode != null && inviteCode.isNotEmpty) ...[
                  Text(
                    l10n.onboardingInvitePrefill,
                    style: TextStyle(color: tokens.muted),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    inviteCode,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                ],
                if (JoinRole.tryFromAuthRole(role) != null)
                  LanternSubmitButton(
                    label: l10n.joinMosqueCta,
                    onPressed: () => context.push(
                      onboardingJoinPath(
                        code: inviteCode,
                        role: widget.initialRole ?? role,
                      ),
                    ),
                  ),
                if (role == 'TEACHER' || role == 'STUDENT') ...[
                  const SizedBox(height: 24),
                  Text(l10n.onboardingSearchMosque,
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  LanternField(
                    controller: _search,
                    label: l10n.fieldSearch,
                    requiredField: false,
                  ),
                  const SizedBox(height: 8),
                  IsoCountryDropdown(
                    label: l10n.fieldCountry,
                    value: _searchCountry,
                    onChanged: (value) => setState(() => _searchCountry = value),
                  ),
                  const SizedBox(height: 8),
                  LanternField(
                    controller: _searchCity,
                    label: l10n.fieldCity,
                    requiredField: false,
                  ),
                  const SizedBox(height: 8),
                  LanternSubmitButton(
                    label: l10n.onboardingSearchMosque,
                    busy: state.busy,
                    onPressed: () => context.read<OnboardingCubit>().search(
                          _search.text,
                          country: _searchCountry,
                          city: _searchCity.text,
                        ),
                  ),
                  const SizedBox(height: 12),
                  for (final mosque in state.searchResults)
                    ListTile(
                      title: Text('${mosque['name'] ?? mosque['id']}'),
                      subtitle: Text('${mosque['city'] ?? ''}'),
                      trailing: TextButton(
                        onPressed: state.busy
                            ? null
                            : () => context
                                .read<OnboardingCubit>()
                                .requestJoin('${mosque['id']}'),
                        child: Text(l10n.onboardingRequestJoin),
                      ),
                    ),
                ],
              ],
            ],
          );
        },
      ),
    );
  }
}
