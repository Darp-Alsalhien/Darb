import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../core/error/failure.dart';
import '../../../core/network/mutation_client.dart';
import '../../../core/ui/iso_options.dart';
import '../../../core/ui/lantern_form.dart';
import '../../../l10n/app_localizations.dart';

class CreateMosquePage extends StatefulWidget {
  const CreateMosquePage({super.key});

  @override
  State<CreateMosquePage> createState() => _CreateMosquePageState();
}

class _CreateMosquePageState extends State<CreateMosquePage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  String? _country;
  String? _timezone = kDefaultTimeZone;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _city.dispose();
    _state.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      await getIt<MutationClient>().post('/api/v1/mosques', {
        'name': _name.text.trim(),
        'city': _city.text.trim(),
        'addressState': _state.text.trim(),
        if (_country != null && _country!.isNotEmpty) 'addressCountry': _country,
        if (_timezone != null && _timezone!.isNotEmpty) 'timezone': _timezone,
        if (_phone.text.trim().isNotEmpty) 'phone': _phone.text.trim(),
        if (_email.text.trim().isNotEmpty) 'email': _email.text.trim(),
      });
      if (!mounted) return;
      if (context.canPop()) context.pop();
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
      title: l10n.createMosqueTitle,
      child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            LanternField(controller: _name, label: l10n.fieldMosqueName),
            const SizedBox(height: 12),
            LanternField(controller: _city, label: l10n.fieldCity),
            const SizedBox(height: 12),
            LanternField(controller: _state, label: l10n.fieldState),
            const SizedBox(height: 12),
            IsoCountryDropdown(
              label: l10n.fieldCountry,
              value: _country,
              onChanged: (value) => setState(() => _country = value),
            ),
            const SizedBox(height: 12),
            CanonicalTimeZoneDropdown(
              label: l10n.fieldTimezoneOptional,
              value: _timezone,
              onChanged: (value) => setState(() => _timezone = value),
            ),
            const SizedBox(height: 12),
            LanternField(
              controller: _phone,
              label: l10n.fieldPhoneOptional,
              requiredField: false,
            ),
            const SizedBox(height: 12),
            LanternField(
              controller: _email,
              label: l10n.emailLabel,
              requiredField: false,
            ),
            const SizedBox(height: 20),
            LanternSubmitButton(
              label: l10n.createMosqueSubmit,
              busy: _saving,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
