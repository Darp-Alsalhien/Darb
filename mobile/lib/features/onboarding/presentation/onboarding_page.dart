import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../app/nav/role_nav.dart';
import '../../../app/post_auth_redirect.dart';
import '../../../app/theme/app_theme_tokens.dart';
import '../../../core/ui/darb_card.dart';
import '../../../core/ui/darb_feedback.dart';
import '../../../core/ui/darb_list.dart';
import '../../../core/ui/darb_mark.dart';
import '../../../core/ui/darb_metrics.dart';
import '../../../core/ui/darb_status.dart';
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
  const OnboardingPage({super.key, this.initialCode, this.initialRole});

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
  bool _searched = false;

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
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          }
          if (state.success) {
            await context.read<WorkspaceCubit>().load();
            if (!context.mounted) return;
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(l10n.onboardingSuccess)));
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
          if (pending) {
            return _PendingPane(
              mosqueName: pendingMosque,
              canCancel: role == 'TEACHER' || role == 'STUDENT',
              busy: state.busy,
              onCancel: () => context.read<OnboardingCubit>().cancelRequest(),
            );
          }
          return ListView(
            padding: const EdgeInsetsDirectional.fromSTEB(
              DarbSpace.pageGutter,
              DarbSpace.md,
              DarbSpace.pageGutter,
              DarbSpace.xl,
            ),
            children: [
              if (role == 'MOSQUE_ADMIN')
                ..._adminBody(context, state, l10n, tokens)
              else
                ..._memberBody(context, state, l10n, tokens, role, inviteCode),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _adminBody(
    BuildContext context,
    OnboardingState state,
    AppLocalizations l10n,
    AppThemeTokens tokens,
  ) {
    return [
      DarbSectionHeader(title: l10n.onboardingCreateMosque),
      LanternField(controller: _name, label: l10n.fieldMosqueName),
      const SizedBox(height: DarbSpace.sm),
      LanternField(controller: _city, label: l10n.fieldCity),
      const SizedBox(height: DarbSpace.sm),
      LanternField(controller: _state, label: l10n.fieldState),
      const SizedBox(height: DarbSpace.sm),
      _ExpandedCountryDropdown(
        label: l10n.fieldCountry,
        value: _mosqueCountry,
        onChanged: (value) => setState(() => _mosqueCountry = value),
      ),
      const SizedBox(height: DarbSpace.lg),
      DarbSectionHeader(title: l10n.sectionOptional),
      _ExpandedTimeZoneDropdown(
        label: l10n.fieldTimezoneOptional,
        value: _timezone,
        onChanged: (value) => setState(() => _timezone = value),
      ),
      const SizedBox(height: DarbSpace.sm),
      _LtrField(
        controller: _phone,
        label: l10n.fieldPhoneOptional,
        keyboardType: TextInputType.phone,
      ),
      const SizedBox(height: DarbSpace.sm),
      _LtrField(
        controller: _email,
        label: l10n.emailLabel,
        keyboardType: TextInputType.emailAddress,
      ),
      const SizedBox(height: DarbSpace.md),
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
        const SizedBox(height: DarbSpace.md),
        InviteCodesCard(codes: state.inviteCodes),
        const SizedBox(height: DarbSpace.sm),
        LanternSubmitButton(
          label: l10n.onboardingContinue,
          onPressed: () {
            final role = context.read<AuthSessionCubit>().state.mapOrNull(
              authenticated: (s) => s.session.role,
            );
            if (role != null) {
              context.go(defaultLandingPath(role));
            }
          },
        ),
      ],
      const SizedBox(height: DarbSpace.xl),
      DarbSectionHeader(title: l10n.onboardingHaveCode),
      Text(
        l10n.onboardingJoinExisting,
        style: Theme.of(context).textTheme.bodyMedium
            ?.copyWith(color: tokens.muted),
      ),
      const SizedBox(height: DarbSpace.sm),
      _LtrField(controller: _adminCode, label: l10n.joinMosqueInviteCode),
      const SizedBox(height: DarbSpace.sm),
      OutlinedButton(
        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
        onPressed: state.busy
            ? null
            : () => context.read<OnboardingCubit>().previewAdminJoin(
                _adminCode.text,
              ),
        child: Text(l10n.joinMosquePreview),
      ),
      const SizedBox(height: DarbSpace.sm),
      OutlinedButton(
        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
        onPressed: state.busy
            ? null
            : () =>
                  context.read<OnboardingCubit>().joinAsAdmin(_adminCode.text),
        child: Text(l10n.joinMosqueSubmit),
      ),
      if (state.previewName != null) ...[
        const SizedBox(height: DarbSpace.md),
        DarbCard(
          child: Column(
            children: [
              const Nuqta(size: 8),
              const SizedBox(height: DarbSpace.xs),
              Text(
                state.previewName!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ],
          ),
        ),
      ],
    ];
  }

  List<Widget> _memberBody(
    BuildContext context,
    OnboardingState state,
    AppLocalizations l10n,
    AppThemeTokens tokens,
    String role,
    String? inviteCode,
  ) {
    final canJoin = JoinRole.tryFromAuthRole(role) != null;
    final canSearch = role == 'TEACHER' || role == 'STUDENT';
    return [
      if (inviteCode != null && inviteCode.isNotEmpty) ...[
        Text(
          l10n.onboardingInvitePrefill,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: tokens.muted),
        ),
        const SizedBox(height: DarbSpace.xs),
        Text(
          inviteCode,
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            letterSpacing: Directionality.of(context) == TextDirection.rtl
                ? 0
                : 2.4,
          ),
        ),
        const SizedBox(height: DarbSpace.lg),
      ],
      if (canJoin) ...[
        DarbSectionHeader(title: l10n.onboardingHaveCode),
        Text(
          l10n.joinMosqueCtaHint,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: tokens.muted),
        ),
        const SizedBox(height: DarbSpace.sm),
        LanternSubmitButton(
          label: l10n.joinMosqueCta,
          onPressed: () => context.push(
            onboardingJoinPath(
              code: inviteCode,
              role: widget.initialRole ?? role,
            ),
          ),
        ),
      ],
      if (canSearch) ...[
        const SizedBox(height: DarbSpace.xl),
        DarbSectionHeader(title: l10n.onboardingFindMosque),
        LanternField(
          controller: _search,
          label: l10n.fieldSearch,
          requiredField: false,
          textInputAction: TextInputAction.search,
        ),
        const SizedBox(height: DarbSpace.sm),
        _ExpandedCountryDropdown(
          label: l10n.fieldCountry,
          value: _searchCountry,
          onChanged: (value) => setState(() => _searchCountry = value),
        ),
        const SizedBox(height: DarbSpace.sm),
        LanternField(
          controller: _searchCity,
          label: l10n.fieldCity,
          requiredField: false,
        ),
        const SizedBox(height: DarbSpace.md),
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
          ),
          onPressed: state.busy
              ? null
              : () {
                  setState(() => _searched = true);
                  context.read<OnboardingCubit>().search(
                    _search.text,
                    country: _searchCountry,
                    city: _searchCity.text,
                  );
                },
          child: state.busy
              ? NuqtaLoader(
                  size: 8,
                  color: tokens.lantern,
                  semanticsLabel: l10n.loadingLabel,
                )
              : Text(l10n.onboardingSearchMosque),
        ),
        const SizedBox(height: DarbSpace.md),
        if (state.busy && state.searchResults.isEmpty)
          const Center(child: NuqtaLoader(size: 8))
        else if (_searched && state.searchResults.isEmpty && !state.busy)
          DarbMessagePane(
            icon: Icons.search_off_outlined,
            title: l10n.noResults,
            body: l10n.onboardingSearchEmpty,
          )
        else
          for (final mosque in state.searchResults) ...[
            DarbCard(
              padding: EdgeInsets.zero,
              child: DarbTile(
                title: '${mosque['name'] ?? mosque['id']}',
                subtitle: '${mosque['city'] ?? ''}',
                trailing: TextButton(
                  onPressed: state.busy
                      ? null
                      : () => context.read<OnboardingCubit>().requestJoin(
                          '${mosque['id']}',
                        ),
                  child: Text(l10n.onboardingRequestJoin),
                ),
              ),
            ),
            const SizedBox(height: DarbSpace.sm),
          ],
      ],
    ];
  }
}

class _PendingPane extends StatelessWidget {
  const _PendingPane({
    required this.mosqueName,
    required this.canCancel,
    required this.busy,
    required this.onCancel,
  });

  final String? mosqueName;
  final bool canCancel;
  final bool busy;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    final named = mosqueName != null && mosqueName!.isNotEmpty;
    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(
        DarbSpace.pageGutter,
        DarbSpace.xl,
        DarbSpace.pageGutter,
        DarbSpace.xl,
      ),
      children: [
        const Center(child: Nuqta(size: 10)),
        const SizedBox(height: DarbSpace.md),
        Center(
          child: StatusPill(
            label: l10n.onboardingPendingStatus,
            tone: StatusTone.warning,
          ),
        ),
        const SizedBox(height: DarbSpace.md),
        if (named)
          Text(
            mosqueName!,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        const SizedBox(height: DarbSpace.sm),
        Text(
          named
              ? l10n.onboardingPendingMosque(mosqueName!)
              : l10n.onboardingPending,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge
              ?.copyWith(color: tokens.ink),
        ),
        const SizedBox(height: DarbSpace.sm),
        Text(
          l10n.onboardingPendingNext,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: tokens.muted),
        ),
        if (canCancel) ...[
          const SizedBox(height: DarbSpace.xl),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              foregroundColor: tokens.danger,
            ),
            onPressed: busy ? null : onCancel,
            child: busy
                ? NuqtaLoader(
                    size: 8,
                    color: tokens.danger,
                    semanticsLabel: l10n.loadingLabel,
                  )
                : Text(l10n.onboardingCancelRequest),
          ),
        ],
      ],
    );
  }
}

/// Same ISO codes as [IsoCountryDropdown], expanded so long labels cannot overflow.
class _ExpandedCountryDropdown extends StatelessWidget {
  const _ExpandedCountryDropdown({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final selected = normalizeIsoCountryCode(value ?? '');
    return DropdownButtonFormField<String>(
      key: ValueKey('country_${selected ?? ''}'),
      initialValue: selected ?? '',
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        floatingLabelBehavior: FloatingLabelBehavior.always,
      ),
      items: [
        const DropdownMenuItem(value: '', child: Text('')),
        ...kIsoCountryCodes.map(
          (code) => DropdownMenuItem(
            value: code,
            child: Text(code, overflow: TextOverflow.ellipsis),
          ),
        ),
      ],
      onChanged: (next) =>
          onChanged(next == null || next.isEmpty ? null : next),
    );
  }
}

class _ExpandedTimeZoneDropdown extends StatelessWidget {
  const _ExpandedTimeZoneDropdown({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final raw = (value ?? '').trim();
    final selected = raw.isEmpty ? '' : raw;
    final zones = [
      if (selected.isNotEmpty && !kCanonicalTimeZones.contains(selected))
        selected,
      ...kCanonicalTimeZones,
    ];
    final tokens = AppThemeTokens.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: tokens.muted, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: DarbSpace.xs),
        DropdownButtonFormField<String>(
          key: ValueKey('tz_$selected'),
          initialValue: selected,
          isExpanded: true,
          decoration: const InputDecoration(),
          items: [
            const DropdownMenuItem(value: '', child: Text('')),
            ...zones.map(
              (zone) => DropdownMenuItem(
                value: zone,
                child: Text(zone, overflow: TextOverflow.ellipsis),
              ),
            ),
          ],
          onChanged: (next) =>
              onChanged(next == null || next.isEmpty ? null : next),
        ),
      ],
    );
  }
}

/// Email, phone and invite codes stay LTR; the label keeps the page direction.
class _LtrField extends StatelessWidget {
  const _LtrField({
    required this.controller,
    required this.label,
    this.keyboardType,
  });

  final TextEditingController controller;
  final String label;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textDirection: TextDirection.ltr,
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: tokens.ink),
      decoration: InputDecoration(labelText: label),
    );
  }
}
