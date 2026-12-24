import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../core/error/failure.dart';
import '../../../core/network/mutation_client.dart';
import '../../../core/ui/darb_avatar.dart';
import '../../../core/ui/darb_feedback.dart';
import '../../../core/ui/darb_fields.dart';
import '../../../core/ui/darb_list.dart';
import '../../../core/ui/darb_mark.dart';
import '../../../app/theme/app_theme_tokens.dart';
import '../../../core/ui/darb_metrics.dart';
import '../../../core/ui/form_guards.dart';
import '../../../core/ui/lantern_form.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/session/auth_session_cubit.dart';
import '../../auth/presentation/session/auth_session_state.dart';
import 'locale_cubit.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _dateOfBirth = TextEditingController();
  String? _gender;
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _dateOfBirth.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final me = await getIt<MutationClient>().getMap('/api/v1/users/me');
      _name.text = '${me['fullName'] ?? ''}';
      _phone.text = '${me['phone'] ?? ''}';
      _dateOfBirth.text = '${me['dateOfBirth'] ?? ''}';
      setState(() {
        final gender = me['gender']?.toString();
        _gender = (gender == 'MALE' || gender == 'FEMALE') ? gender : null;
        _loading = false;
        _error = null;
      });
    } on Failure catch (e) {
      setState(() {
        _loading = false;
        _error = e.message;
      });
    }
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).fieldRequired)),
      );
      return;
    }
    final dob = _dateOfBirth.text.trim();
    if (dob.isNotEmpty && !isIsoLocalDate(dob)) {
      showInvalidDateSnack(context);
      return;
    }
    setState(() => _saving = true);
    try {
      await getIt<MutationClient>().put('/api/v1/users/me', {
        'fullName': _name.text.trim(),
        if (_phone.text.trim().isNotEmpty) 'phone': _phone.text.trim(),
        if (_gender != null && _gender!.isNotEmpty) 'gender': _gender,
        if (dob.isNotEmpty) 'dateOfBirth': dob,
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).profileSaved)),
      );
    } on Failure catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = Theme.of(context);
    final role = context.select<AuthSessionCubit, String>(
      (cubit) =>
          cubit.state.mapOrNull(authenticated: (s) => s.session.role) ?? '',
    );
    final roleLabel = _roleLabel(l10n, role);
    final compact =
        MediaQuery.sizeOf(context).height < 640 ||
        MediaQuery.textScalerOf(context).scale(15) / 15 > 1.15;
    return LanternPage(
      title: l10n.navProfile,
      bottomBar: (!_loading && _error == null)
          ? LanternSubmitButton(
              label: l10n.saveChanges,
              busy: _saving,
              onPressed: _save,
            )
          : null,
      child: _loading
          ? const Center(child: NuqtaLoader())
          : _error != null
          ? DarbMessagePane(
              icon: Icons.error_outline,
              title: l10n.loadFailed,
              body: _error,
              actionLabel: l10n.retry,
              onAction: () {
                setState(() {
                  _loading = true;
                  _error = null;
                });
                _load();
              },
            )
          : ListView(
              padding: EdgeInsetsDirectional.fromSTEB(
                DarbSpace.pageGutter,
                DarbSpace.md,
                DarbSpace.pageGutter,
                compact ? 220 : 180,
              ),
              children: [
                Column(
                  children: [
                    DarbAvatar(name: _name.text, size: compact ? 56 : 72),
                    const SizedBox(height: DarbSpace.md),
                    Semantics(
                      header: true,
                      child: Text(
                        _name.text,
                        textAlign: TextAlign.center,
                        style: tokens.textTheme.headlineSmall,
                      ),
                    ),
                    if (roleLabel.isNotEmpty) ...[
                      const SizedBox(height: DarbSpace.xxs),
                      Text(
                        roleLabel,
                        textAlign: TextAlign.center,
                        style: tokens.textTheme.bodySmall?.copyWith(
                          color: AppThemeTokens.of(context).muted,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: DarbSpace.lg),
                DarbSectionHeader(title: l10n.sectionDetails),
                LanternField(controller: _name, label: l10n.fieldFullName),
                const SizedBox(height: DarbSpace.lg),
                DarbSectionHeader(title: l10n.sectionOptional),
                _PhoneField(controller: _phone, label: l10n.fieldPhoneOptional),
                const SizedBox(height: DarbSpace.sm),
                DarbChoiceField<String?>(
                  label: l10n.fieldGenderOptional,
                  requiredField: false,
                  values: const [null, 'MALE', 'FEMALE'],
                  selected: _gender,
                  labelOf: (value) => switch (value) {
                    'MALE' => l10n.genderMale,
                    'FEMALE' => l10n.genderFemale,
                    _ => l10n.fieldNone,
                  },
                  onChanged: (v) => setState(() => _gender = v),
                ),
                const SizedBox(height: DarbSpace.sm),
                DarbDateField(
                  controller: _dateOfBirth,
                  label: l10n.fieldDateOfBirthOptional,
                  requiredField: false,
                  allowClear: true,
                  lastDate: DateTime.now(),
                ),
                const SizedBox(height: DarbSpace.lg),
                DarbGroup(
                  title: l10n.moreGroupAccount,
                  children: [
                    DarbTile(
                      leading: const DarbIconBadge(
                        icon: Icons.language_outlined,
                      ),
                      title: l10n.languageTitle,
                      subtitle: _languageName(
                        l10n,
                        context.watch<LocaleCubit>().state?.languageCode ??
                            Localizations.localeOf(context).languageCode,
                      ),
                      chevron: true,
                      onTap: () => context.push('/settings/language'),
                    ),
                    DarbTile(
                      leading: const DarbIconBadge(icon: Icons.lock_outline),
                      title: l10n.changePasswordTitle,
                      chevron: true,
                      onTap: () => context.push('/settings/password'),
                    ),
                    DarbTile(
                      leading: Icon(
                        Icons.logout,
                        color: AppThemeTokens.of(context).danger,
                      ),
                      title: l10n.logoutButton,
                      destructive: true,
                      onTap: () => context.read<AuthSessionCubit>().logout(),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}

String _languageName(AppLocalizations l10n, String code) {
  return switch (code) {
    'ar' => l10n.languageNameArabic,
    'de' => l10n.languageNameGerman,
    _ => l10n.languageNameEnglish,
  };
}

String _roleLabel(AppLocalizations l10n, String role) {
  if (role.isEmpty) return '';
  return switch (role.toUpperCase().replaceAll('-', '_')) {
    'STUDENT' => l10n.joinRoleStudent,
    'TEACHER' => l10n.joinRoleTeacher,
    'PARENT' => l10n.joinRoleParent,
    'MOSQUE_ADMIN' => l10n.roleMosqueAdmin,
    'SUPER_ADMIN' => l10n.roleSuperAdmin,
    _ => role,
  };
}

/// Phone stays LTR; the label and the number sit on the page reading edge.
class _PhoneField extends StatelessWidget {
  const _PhoneField({required this.controller, required this.label});

  final TextEditingController controller;
  final String label;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.phone,
      textDirection: TextDirection.ltr,
      textAlign: rtl ? TextAlign.right : TextAlign.left,
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: tokens.ink),
      decoration: InputDecoration(labelText: label),
    );
  }
}

class LanguagePage extends StatelessWidget {
  const LanguagePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final current =
        context.watch<LocaleCubit>().state?.languageCode ??
        Localizations.localeOf(context).languageCode;
    return LanternPage(
      title: l10n.languageTitle,
      child: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(
          DarbSpace.pageGutter,
          DarbSpace.md,
          DarbSpace.pageGutter,
          DarbSpace.xl,
        ),
        children: [
          DarbGroup(
            children: [
              _LanguageRow(
                code: 'en',
                label: l10n.languageNameEnglish,
                selected: current == 'en',
              ),
              _LanguageRow(
                code: 'ar',
                label: l10n.languageNameArabic,
                selected: current == 'ar',
              ),
              _LanguageRow(
                code: 'de',
                label: l10n.languageNameGerman,
                selected: current == 'de',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LanguageRow extends StatelessWidget {
  const _LanguageRow({
    required this.code,
    required this.label,
    required this.selected,
  });

  final String code;
  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: selected ? '${l10n.languageSelected}, $label' : label,
      excludeSemantics: true,
      child: DarbTile(
        title: label,
        trailing: selected ? const Nuqta(size: 10) : null,
        onTap: () async {
          await context.read<LocaleCubit>().setLocale(Locale(code));
          if (context.mounted) context.pop();
        },
      ),
    );
  }
}
