import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../app/nav/role_nav.dart';
import '../../../app/theme/app_theme_tokens.dart';
import '../../../core/error/failure.dart';
import '../../../core/network/mutation_client.dart';
import '../../../core/ui/darb_mark.dart';
import '../../../core/ui/entity_picker_field.dart';
import '../../../core/ui/lantern_form.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/session/auth_session_cubit.dart';
import '../../auth/presentation/session/auth_session_state.dart';
import '../../lookups/domain/entities/lookup_option.dart';
import '../../lookups/domain/repositories/lookup_repository.dart';

class CircleThreadPage extends StatefulWidget {
  const CircleThreadPage({required this.circleId, super.key});

  final String circleId;

  @override
  State<CircleThreadPage> createState() => _CircleThreadPageState();
}

class _CircleThreadPageState extends State<CircleThreadPage> {
  final _content = TextEditingController();
  List<Map<String, dynamic>> _messages = const [];
  List<LookupOption> _receivers = const [];
  String? _receiverId;
  String? _error;
  bool _loading = true;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _content.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final session = context.read<AuthSessionCubit>().state.mapOrNull(
            authenticated: (s) => s.session,
          );
      final me = session?.userId;
      final role = session?.role;
      List<Map<String, dynamic>> messages;
      try {
        messages = await getIt<MutationClient>().getListAll(
          '/api/v1/messages/circle/${widget.circleId}',
        );
      } on Failure {
        final mine = await getIt<MutationClient>().getListAll(
          '/api/v1/messages/mine',
        );
        messages = mine
            .where((message) => message['circleId']?.toString() == widget.circleId)
            .toList(growable: false);
      }
      for (final message in messages) {
        final id = message['id']?.toString();
        final receiverId = message['receiverId']?.toString();
        final status = '${message['status'] ?? ''}'.toUpperCase();
        if (id != null &&
            receiverId == me &&
            status != 'READ') {
          try {
            await getIt<MutationClient>().put('/api/v1/messages/$id/read');
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    e is Failure
                        ? e.message
                        : AppLocalizations.of(context).couldNotMarkRead,
                  ),
                ),
              );
            }
          }
        }
      }
      final receivers = <String, LookupOption>{};
      try {
        final circle = await getIt<MutationClient>()
            .getMap('/api/v1/circles/${widget.circleId}');
        final mosqueId = circle['mosqueId']?.toString();
        final teacherId = circle['teacherId']?.toString();
        if (teacherId != null && teacherId.isNotEmpty) {
          final teachers =
              await getIt<LookupRepository>().teachers(mosqueId: mosqueId);
          for (final teacher in teachers) {
            if (teacher.id == teacherId) {
              final userId = teacher.extra['userId'];
              if (userId != null && userId != me) {
                receivers[userId] =
                    LookupOption(id: userId, label: teacher.label);
              }
            }
          }
        }
        if (normalizeRole(role ?? '') == 'SUPER_ADMIN' ||
            normalizeRole(role ?? '') == 'MOSQUE_ADMIN' ||
            normalizeRole(role ?? '') == 'TEACHER') {
          final enrollments = await getIt<LookupRepository>()
              .enrollments(circleId: widget.circleId, mosqueId: mosqueId);
          final students =
              await getIt<LookupRepository>().students(mosqueId: mosqueId);
          final studentsById = {
            for (final student in students) student.id: student,
          };
          for (final enrollment in enrollments) {
            final studentId = enrollment.extra['studentId'];
            final student = studentId == null ? null : studentsById[studentId];
            final userId = student?.extra['userId'];
            if (userId != null && userId != me) {
              receivers[userId] = LookupOption(
                id: userId,
                label: student?.label ?? enrollment.label,
              );
            }
          }
        }
      } on Failure {
        // Keep message participants as a fallback receiver list.
      }
      for (final message in messages) {
        for (final key in ['senderId', 'receiverId']) {
          final id = message[key]?.toString();
          if (id == null || id == me) continue;
          final nameKey = key == 'senderId' ? 'senderName' : 'receiverName';
          receivers.putIfAbsent(
            id,
            () => LookupOption(
              id: id,
              label: message[nameKey]?.toString() ?? id,
            ),
          );
        }
      }
      if (!mounted) return;
      setState(() {
        _messages = messages;
        _receivers = receivers.values.toList(growable: false);
        _receiverId ??= _receivers.isEmpty ? null : _receivers.first.id;
        _loading = false;
      });
    } on Failure catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  Future<void> _send() async {
    final receiverId = _receiverId;
    final content = _content.text.trim();
    if (receiverId == null || content.isEmpty) return;
    final senderId = context.read<AuthSessionCubit>().state.mapOrNull(
          authenticated: (s) => s.session.userId,
        );
    if (senderId == null || senderId.isEmpty) return;
    setState(() => _sending = true);
    try {
      await getIt<MutationClient>().post('/api/v1/messages', {
        'senderId': senderId,
        'receiverId': receiverId,
        'circleId': widget.circleId,
        'content': content,
      });
      _content.clear();
      await _load();
    } on Failure catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    return LanternPage(
      title: l10n.circleChatTitle,
      child: _loading
          ? const Center(child: NuqtaLoader())
          : _error != null
              ? Center(child: Text(_error!))
              : Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _messages.length,
                        itemBuilder: (context, index) {
                          final message = _messages[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: tokens.surface,
                              borderRadius: BorderRadius.circular(tokens.radius),
                              border: Border.all(color: tokens.surfaceBorder),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${message['senderName'] ?? message['senderId']}',
                                  style: TextStyle(color: tokens.muted),
                                ),
                                Text('${message['content'] ?? ''}'),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          EntityPickerField(
                            label: l10n.fieldReceiver,
                            options: _receivers,
                            value: _receiverId,
                            onChanged: (option) =>
                                setState(() => _receiverId = option?.id),
                          ),
                          const SizedBox(height: 8),
                          LanternField(
                            controller: _content,
                            label: l10n.fieldMessage,
                            maxLines: 3,
                          ),
                          const SizedBox(height: 8),
                          LanternSubmitButton(
                            label: l10n.sendMessage,
                            busy: _sending,
                            onPressed: _send,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }
}
