import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../core/error/failure.dart';
import '../../../core/network/mutation_client.dart';
import '../../../core/ui/darb_mark.dart';
import '../../../core/ui/form_guards.dart';
import '../../../core/ui/lantern_form.dart';
import '../../../l10n/app_localizations.dart';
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
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return LanternPage(
      title: l10n.navProfile,
      child: _loading
          ? const Center(child: NuqtaLoader())
          : _error != null
              ? Center(child: Text(_error!))
              : ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    LanternField(controller: _name, label: l10n.fieldFullName),
                    const SizedBox(height: 12),
                    LanternField(
                      controller: _phone,
                      label: l10n.fieldPhoneOptional,
                      requiredField: false,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String?>(
                      initialValue: _gender,
                      decoration: InputDecoration(
                        labelText: l10n.fieldGenderOptional,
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
                        return isIsoLocalDate(text) ? null : l10n.invalidDate;
                      },
                    ),
                    const SizedBox(height: 16),
                    LanternSubmitButton(
                      label: l10n.saveChanges,
                      busy: _saving,
                      onPressed: _save,
                    ),
                    const SizedBox(height: 24),
                    ListTile(
                      title: Text(l10n.changePasswordTitle),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/settings/password'),
                    ),
                    ListTile(
                      title: Text(l10n.languageTitle),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/settings/language'),
                    ),
                  ],
                ),
    );
  }
}

class LanguagePage extends StatelessWidget {
  const LanguagePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return LanternPage(
      title: l10n.languageTitle,
      child: ListView(
        children: [
          ListTile(
            title: const Text('English'),
            onTap: () async {
              await context.read<LocaleCubit>().setLocale(const Locale('en'));
              if (context.mounted) context.pop();
            },
          ),
          ListTile(
            title: const Text('العربية'),
            onTap: () async {
              await context.read<LocaleCubit>().setLocale(const Locale('ar'));
              if (context.mounted) context.pop();
            },
          ),
          ListTile(
            title: const Text('Deutsch'),
            onTap: () async {
              await context.read<LocaleCubit>().setLocale(const Locale('de'));
              if (context.mounted) context.pop();
            },
          ),
        ],
      ),
    );
  }
}
