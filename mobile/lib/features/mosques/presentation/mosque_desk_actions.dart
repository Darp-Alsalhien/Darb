import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../app/nav/role_nav.dart';
import '../../../core/error/failure.dart';
import '../../../core/network/mutation_client.dart';
import '../../../core/ui/darb_list.dart';
import '../../../core/ui/darb_metrics.dart';
import '../../../core/ui/invite_codes_card.dart';
import '../../../core/ui/iso_options.dart';
import '../../../core/ui/lantern_form.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/session/auth_session_cubit.dart';
import '../../auth/presentation/session/auth_session_state.dart';

class MosqueDeskActions extends StatefulWidget {
  const MosqueDeskActions({required this.mosqueId, super.key});

  final String mosqueId;

  @override
  State<MosqueDeskActions> createState() => _MosqueDeskActionsState();
}

class _MosqueDeskActionsState extends State<MosqueDeskActions> {
  Map<String, dynamic>? _codes;
  final _name = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  String? _country;
  String? _timezone;
  final _phone = TextEditingController();
  final _email = TextEditingController();
  bool _editing = false;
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

  Future<void> _loadCodes() async {
    try {
      final codes = await getIt<MutationClient>().getMap(
        '/api/v1/mosques/${widget.mosqueId}/invite-codes',
      );
      if (mounted) setState(() => _codes = codes);
    } on Failure catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _rotate() async {
    try {
      final codes = await getIt<MutationClient>().post(
        '/api/v1/mosques/${widget.mosqueId}/invite-codes/rotate',
      );
      if (mounted) setState(() => _codes = codes);
    } on Failure catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _startEdit() async {
    try {
      final mosque = await getIt<MutationClient>().getMap(
        '/api/v1/mosques/${widget.mosqueId}',
      );
      _name.text = '${mosque['name'] ?? ''}';
      _city.text = '${mosque['city'] ?? ''}';
      _state.text = '${mosque['addressState'] ?? ''}';
      _country = normalizeIsoCountryCode('${mosque['addressCountry'] ?? ''}');
      final timezone = '${mosque['timezone'] ?? ''}'.trim();
      _timezone = timezone.isEmpty ? null : timezone;
      _phone.text = '${mosque['phone'] ?? ''}';
      _email.text = '${mosque['email'] ?? ''}';
      if (mounted) setState(() => _editing = true);
    } on Failure catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _reactivate() async {
    try {
      await getIt<MutationClient>().post(
        '/api/v1/mosques/${widget.mosqueId}/reactivate',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).mosqueReactivated)),
      );
    } on Failure catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _saveMosque() async {
    if (_name.text.trim().isEmpty ||
        _city.text.trim().isEmpty ||
        _state.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).fieldRequired)),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await getIt<MutationClient>().put('/api/v1/mosques/${widget.mosqueId}', {
        'name': _name.text.trim(),
        'city': _city.text.trim(),
        'addressState': _state.text.trim(),
        if (_country != null && _country!.isNotEmpty)
          'addressCountry': _country,
        if (_timezone != null && _timezone!.isNotEmpty) 'timezone': _timezone,
        if (_phone.text.trim().isNotEmpty) 'phone': _phone.text.trim(),
        if (_email.text.trim().isNotEmpty) 'email': _email.text.trim(),
      });
      if (!mounted) return;
      setState(() {
        _editing = false;
        _saving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).mosqueSaved)),
      );
    } on Failure catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final role = context.select<AuthSessionCubit, String>(
      (c) => c.state.mapOrNull(authenticated: (s) => s.session.role) ?? '',
    );
    if (normalizeRole(role) != 'SUPER_ADMIN' &&
        normalizeRole(role) != 'MOSQUE_ADMIN') {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DarbGroup(
          title: l10n.sectionActions,
          children: [
            DarbTile(
              leading: const DarbIconBadge(icon: Icons.edit_outlined),
              title: l10n.editMosque,
              onTap: _startEdit,
              chevron: true,
            ),
            DarbTile(
              leading: const DarbIconBadge(icon: Icons.vpn_key_outlined),
              title: l10n.showInviteCodes,
              onTap: _loadCodes,
              chevron: true,
            ),
            DarbTile(
              leading: const DarbIconBadge(icon: Icons.autorenew),
              title: l10n.rotateInviteCodes,
              onTap: _rotate,
              chevron: true,
            ),
            if (normalizeRole(role) == 'SUPER_ADMIN')
              DarbTile(
                leading: const DarbIconBadge(icon: Icons.restart_alt),
                title: l10n.reactivateMosque,
                onTap: _reactivate,
                chevron: true,
              ),
          ],
        ),
        if (_editing) ...[
          const SizedBox(height: DarbSpace.lg),
          DarbSectionHeader(title: l10n.editMosque),
          const SizedBox(height: DarbSpace.sm),
          LanternField(controller: _name, label: l10n.fieldMosqueName),
          const SizedBox(height: DarbSpace.sm),
          LanternField(controller: _city, label: l10n.fieldCity),
          const SizedBox(height: DarbSpace.sm),
          LanternField(controller: _state, label: l10n.fieldState),
          const SizedBox(height: DarbSpace.sm),
          IsoCountryDropdown(
            label: l10n.fieldCountry,
            value: _country,
            onChanged: (value) => setState(() => _country = value),
          ),
          const SizedBox(height: DarbSpace.sm),
          CanonicalTimeZoneDropdown(
            label: l10n.fieldTimezoneOptional,
            value: _timezone,
            onChanged: (value) => setState(() => _timezone = value),
          ),
          const SizedBox(height: DarbSpace.lg),
          DarbSectionHeader(title: l10n.sectionOptional),
          const SizedBox(height: DarbSpace.sm),
          LanternField(
            controller: _phone,
            label: l10n.fieldPhoneOptional,
            requiredField: false,
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: DarbSpace.sm),
          LanternField(
            controller: _email,
            label: l10n.emailLabel,
            requiredField: false,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: DarbSpace.md),
          LanternSubmitButton(
            label: l10n.saveChanges,
            busy: _saving,
            onPressed: _saveMosque,
          ),
        ],
        if (_codes != null) ...[
          const SizedBox(height: DarbSpace.md),
          InviteCodesCard(codes: _codes),
        ],
      ],
    );
  }
}
