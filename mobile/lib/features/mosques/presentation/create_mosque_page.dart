import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../core/error/failure.dart';
import '../../../core/network/mutation_client.dart';
import '../../../core/ui/darb_list.dart';
import '../../../core/ui/darb_metrics.dart';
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
      bottomBar: LanternSubmitButton(
        label: l10n.createMosqueSubmit,
        busy: _saving,
        onPressed: _save,
      ),
      child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(
            DarbSpace.pageGutter,
            DarbSpace.md,
            DarbSpace.pageGutter,
            DarbSpace.lg,
          ),
          children: [
            DarbSectionHeader(title: l10n.sectionIdentity),
            LanternField(controller: _name, label: l10n.fieldMosqueName),
            const SizedBox(height: DarbSpace.lg),
            DarbSectionHeader(title: l10n.sectionLocation),
            LanternField(controller: _city, label: l10n.fieldCity),
            const SizedBox(height: DarbSpace.sm),
            LanternField(controller: _state, label: l10n.fieldState),
            const SizedBox(height: DarbSpace.sm),
            _ExpandedCountryDropdown(
              label: l10n.fieldCountry,
              value: _country,
              onChanged: (value) => setState(() => _country = value),
            ),
            const SizedBox(height: DarbSpace.sm),
            _ExpandedTimeZoneDropdown(
              label: l10n.fieldTimezoneOptional,
              value: _timezone,
              onChanged: (value) => setState(() => _timezone = value),
            ),
            const SizedBox(height: DarbSpace.lg),
            DarbSectionHeader(title: l10n.sectionOptional),
            Directionality(
              textDirection: TextDirection.ltr,
              child: LanternField(
                controller: _phone,
                label: l10n.fieldPhoneOptional,
                requiredField: false,
                keyboardType: TextInputType.phone,
              ),
            ),
            const SizedBox(height: DarbSpace.sm),
            Directionality(
              textDirection: TextDirection.ltr,
              child: LanternField(
                controller: _email,
                label: l10n.emailLabel,
                requiredField: false,
                keyboardType: TextInputType.emailAddress,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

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
      decoration: InputDecoration(labelText: label),
      items: [
        const DropdownMenuItem(value: '', child: Text('')),
        ...kIsoCountryCodes.map(
          (code) => DropdownMenuItem(
            value: code,
            child: Text(code, overflow: TextOverflow.ellipsis),
          ),
        ),
      ],
      onChanged: (next) => onChanged(next == null || next.isEmpty ? null : next),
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
    return DropdownButtonFormField<String>(
      key: ValueKey('tz_$selected'),
      initialValue: selected,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        const DropdownMenuItem(value: '', child: Text('')),
        ...zones.map(
          (zone) => DropdownMenuItem(
            value: zone,
            child: Text(zone, overflow: TextOverflow.ellipsis),
          ),
        ),
      ],
      onChanged: (next) => onChanged(next == null || next.isEmpty ? null : next),
    );
  }
}
