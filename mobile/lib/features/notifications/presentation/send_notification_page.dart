import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../core/error/failure.dart';
import '../../../core/network/mutation_client.dart';
import '../../../core/ui/darb_list.dart';
import '../../../core/ui/darb_metrics.dart';
import '../../../core/ui/form_guards.dart';
import '../../../core/ui/lantern_form.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/session/auth_session_cubit.dart';
import '../../auth/presentation/session/auth_session_state.dart';
import '../../lookups/domain/entities/lookup_option.dart';
import '../../lookups/domain/repositories/lookup_repository.dart';
import '../../people/presentation/user_search_block.dart';

class SendNotificationPage extends StatefulWidget {
  const SendNotificationPage({super.key});

  @override
  State<SendNotificationPage> createState() => _SendNotificationPageState();
}

class _SendNotificationPageState extends State<SendNotificationPage> {
  final _query = TextEditingController();
  final _title = TextEditingController();
  final _body = TextEditingController();
  List<LookupOption> _users = const [];
  List<LookupOption> _mosques = const [];
  String? _recipientId;
  String? _mosqueId;
  bool _saving = false;
  bool _searched = false;

  @override
  void initState() {
    super.initState();
    _loadMosques();
  }

  Future<void> _loadMosques() async {
    try {
      final mosques = await loadMosqueOptions();
      if (!mounted) return;
      setState(() {
        _mosques = mosques;
        _mosqueId = currentMosqueId(context) ??
            (mosques.isEmpty ? null : mosques.first.id);
      });
    } on Failure catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  void dispose() {
    _query.dispose();
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    if (_query.text.trim().isEmpty) {
      showRequiredSnack(context);
      return;
    }
    try {
      final users = await getIt<LookupRepository>().searchUsers(_query.text.trim());
      if (!mounted) return;
      setState(() {
        _users = users;
        _recipientId = users.isEmpty ? null : users.first.id;
        _searched = true;
      });
    } on Failure catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _send() async {
    final recipientId = _recipientId;
    final mosqueId = _mosqueId ?? currentMosqueId(context);
    final senderUserId = context.read<AuthSessionCubit>().state.mapOrNull(
          authenticated: (s) => s.session.userId,
        );
    if (recipientId == null ||
        mosqueId == null ||
        senderUserId == null ||
        _title.text.trim().isEmpty ||
        _body.text.trim().isEmpty) {
      showRequiredSnack(context);
      return;
    }
    setState(() => _saving = true);
    try {
      await getIt<MutationClient>().post('/api/v1/notifications', {
        'mosqueId': mosqueId,
        'recipientUserId': recipientId,
        'senderUserId': senderUserId,
        'title': _title.text.trim(),
        'body': _body.text.trim(),
        'channel': 'IN_APP',
        'status': 'SENT',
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
      title: l10n.sendNotificationTitle,
      bottomBar: LanternSubmitButton(
        label: l10n.sendMessage,
        busy: _saving,
        onPressed: _send,
      ),
      child: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(
          DarbSpace.pageGutter,
          DarbSpace.md,
          DarbSpace.pageGutter,
          DarbSpace.lg,
        ),
        children: [
          DarbSectionHeader(title: l10n.sectionWho),
          MosqueScopePicker(
            options: _mosques,
            value: _mosqueId,
            onChanged: (o) => setState(() => _mosqueId = o?.id),
          ),
          const SizedBox(height: DarbSpace.sm),
          UserSearchBlock(
            query: _query,
            users: _users,
            selectedId: _recipientId,
            searched: _searched,
            onSearch: _search,
            onSelected: (user) => setState(() => _recipientId = user.id),
          ),
          const SizedBox(height: DarbSpace.lg),
          DarbSectionHeader(title: l10n.sectionMessage),
          LanternField(controller: _title, label: l10n.notificationTitleLabel),
          const SizedBox(height: DarbSpace.md),
          LanternField(
            controller: _body,
            label: l10n.notificationBodyLabel,
            maxLines: 6,
          ),
        ],
      ),
    );
  }
}
