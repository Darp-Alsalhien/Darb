import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../app/nav/role_nav.dart';
import '../../../app/theme/app_theme_tokens.dart';
import '../../../core/error/failure.dart';
import '../../../core/network/mutation_client.dart';
import '../../../core/ui/darb_feedback.dart';
import '../../../core/ui/darb_mark.dart';
import '../../../core/ui/darb_metrics.dart';
import '../../../core/ui/entity_picker_field.dart';
import '../../../core/ui/lantern_form.dart';
import '../../../core/ui/reading_edge_text.dart';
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
  final _scroll = ScrollController();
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
    _scroll.dispose();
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
            .where(
              (message) => message['circleId']?.toString() == widget.circleId,
            )
            .toList(growable: false);
      }
      for (final message in messages) {
        final id = message['id']?.toString();
        final receiverId = message['receiverId']?.toString();
        final status = '${message['status'] ?? ''}'.toUpperCase();
        if (id != null && receiverId == me && status != 'READ') {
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
        final circle = await getIt<MutationClient>().getMap(
          '/api/v1/circles/${widget.circleId}',
        );
        final mosqueId = circle['mosqueId']?.toString();
        final teacherId = circle['teacherId']?.toString();
        if (teacherId != null && teacherId.isNotEmpty) {
          final teachers = await getIt<LookupRepository>().teachers(
            mosqueId: mosqueId,
          );
          for (final teacher in teachers) {
            if (teacher.id == teacherId) {
              final userId = teacher.extra['userId'];
              if (userId != null && userId != me) {
                receivers[userId] = LookupOption(
                  id: userId,
                  label: teacher.label,
                );
              }
            }
          }
        }
        if (normalizeRole(role ?? '') == 'SUPER_ADMIN' ||
            normalizeRole(role ?? '') == 'MOSQUE_ADMIN' ||
            normalizeRole(role ?? '') == 'TEACHER') {
          final enrollments = await getIt<LookupRepository>().enrollments(
            circleId: widget.circleId,
            mosqueId: mosqueId,
          );
          final students = await getIt<LookupRepository>().students(
            mosqueId: mosqueId,
          );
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
            () =>
                LookupOption(id: id, label: message[nameKey]?.toString() ?? id),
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
      _scrollToNewest();
    } on Failure catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  void _scrollToNewest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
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
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    final me = context.select<AuthSessionCubit, String?>(
      (c) => c.state.mapOrNull(authenticated: (s) => s.session.userId),
    );
    final ordered = _orderedMessages();
    return LanternPage(
      title: l10n.circleChatTitle,
      child: _loading
          ? Center(child: NuqtaLoader(semanticsLabel: l10n.loadingLabel))
          : _error != null
          ? DarbMessagePane(
              icon: Icons.error_outline,
              title: l10n.loadFailed,
              body: _error,
              actionLabel: l10n.retry,
              onAction: _load,
            )
          : Column(
              children: [
                Expanded(
                  child: _messages.isEmpty
                      ? DarbMessagePane(
                          icon: Icons.chat_bubble_outline,
                          title: l10n.chatEmpty,
                          body: l10n.chatEmptyHint,
                        )
                      : ListView.builder(
                          controller: _scroll,
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            DarbSpace.pageGutter,
                            DarbSpace.md,
                            DarbSpace.pageGutter,
                            DarbSpace.md,
                          ),
                          itemCount: ordered.length,
                          itemBuilder: (context, index) {
                            final message = ordered[index];
                            final previous = index == 0
                                ? null
                                : ordered[index - 1];
                            return _ChatBubble(
                              message: message,
                              previous: previous,
                              me: me,
                            );
                          },
                        ),
                ),
                Material(
                  color: tokens.surface,
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        DarbSpace.pageGutter,
                        DarbSpace.sm,
                        DarbSpace.pageGutter,
                        DarbSpace.sm,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _ReceiverRow(
                            receivers: _receivers,
                            receiverId: _receiverId,
                            onChanged: (id) => setState(() => _receiverId = id),
                          ),
                          const SizedBox(height: DarbSpace.xs),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _content,
                                  minLines: 1,
                                  maxLines: 4,
                                  textInputAction: TextInputAction.newline,
                                  decoration: InputDecoration(
                                    hintText: l10n.chatComposerHint,
                                    hintMaxLines: 1,
                                    filled: true,
                                    fillColor: tokens.sunken,
                                    contentPadding:
                                        const EdgeInsetsDirectional.fromSTEB(
                                          DarbSpace.md,
                                          DarbSpace.sm,
                                          DarbSpace.md,
                                          DarbSpace.sm,
                                        ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        DarbRadius.card,
                                      ),
                                      borderSide: BorderSide.none,
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        DarbRadius.card,
                                      ),
                                      borderSide: BorderSide.none,
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        DarbRadius.card,
                                      ),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: DarbSpace.xs),
                              SizedBox(
                                width: 48,
                                height: 48,
                                child: IconButton.filled(
                                  tooltip: l10n.sendMessage,
                                  onPressed: (_sending || _receiverId == null)
                                      ? null
                                      : _send,
                                  style: IconButton.styleFrom(
                                    backgroundColor: tokens.lantern,
                                    foregroundColor: tokens.onLantern,
                                    disabledBackgroundColor: tokens.sunken,
                                  ),
                                  icon: _sending
                                      ? NuqtaLoader(
                                          size: 6,
                                          color: tokens.onLantern,
                                          semanticsLabel: l10n.loadingLabel,
                                        )
                                      : const Icon(Icons.send_rounded),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  List<Map<String, dynamic>> _orderedMessages() {
    final copy = [..._messages];
    copy.sort((a, b) {
      final da = DateTime.tryParse('${a['createdAt'] ?? a['sentAt'] ?? ''}');
      final db = DateTime.tryParse('${b['createdAt'] ?? b['sentAt'] ?? ''}');
      if (da == null || db == null) return 0;
      return da.compareTo(db);
    });
    return copy;
  }
}

class _ReceiverRow extends StatelessWidget {
  const _ReceiverRow({
    required this.receivers,
    required this.receiverId,
    required this.onChanged,
  });

  final List<LookupOption> receivers;
  final String? receiverId;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    if (receivers.isEmpty) {
      return Text(
        l10n.chatChooseReceiver,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: tokens.muted),
      );
    }
    if (receivers.length == 1) {
      final style = Theme.of(context).textTheme.bodySmall
          ?.copyWith(color: tokens.muted);
      final label = receivers.first.label;
      final email = label.contains('@') && !label.contains(' ');
      return Row(
        children: [
          Text('${l10n.fieldReceiver}:', style: style),
          const SizedBox(width: DarbSpace.xs),
          Expanded(
            child: email
                ? ReadingEdgeText(
                    label,
                    maxLines: 4,
                    forceLtr: true,
                    style: style,
                  )
                : Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: style,
                  ),
          ),
        ],
      );
    }
    return EntityPickerField(
      label: l10n.fieldReceiver,
      options: receivers,
      value: receiverId,
      onChanged: (option) => onChanged(option?.id),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({
    required this.message,
    required this.previous,
    required this.me,
  });

  final Map<String, dynamic> message;
  final Map<String, dynamic>? previous;
  final String? me;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    final senderId = message['senderId']?.toString();
    final mine = me != null && senderId == me;
    final content = '${message['content'] ?? ''}';
    final created = DateTime.tryParse(
      '${message['createdAt'] ?? message['sentAt'] ?? ''}',
    );
    final previousCreated = DateTime.tryParse(
      '${previous?['createdAt'] ?? previous?['sentAt'] ?? ''}',
    );
    final showDay =
        created != null &&
        (previousCreated == null || !_sameDay(created, previousCreated));
    final previousSender = previous?['senderId']?.toString();
    final showName =
        !mine && (previous == null || previousSender != senderId || showDay);
    final name = mine
        ? l10n.chatYou
        : '${message['senderName'] ?? message['senderId'] ?? ''}';
    final time = created == null
        ? null
        : '${created.toLocal().hour.toString().padLeft(2, '0')}:${created.toLocal().minute.toString().padLeft(2, '0')}';
    final textDirection = _directionFor(content, Directionality.of(context));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showDay)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: DarbSpace.sm),
            child: Text(
              _dayLabel(context, created),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: tokens.muted),
            ),
          ),
        Align(
          alignment: mine
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * 0.78,
            ),
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                bottom: DarbSpace.xs,
                start: mine ? DarbSpace.xl : 0,
                end: mine ? 0 : DarbSpace.xl,
              ),
              child: Column(
                crossAxisAlignment: mine
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  if (showName)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: DarbSpace.xs,
                        bottom: DarbSpace.xxs,
                      ),
                      child: Text(
                        name,
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(color: tokens.muted),
                      ),
                    ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: mine ? tokens.lantern : tokens.surface,
                      borderRadius: BorderRadiusDirectional.only(
                        topStart: const Radius.circular(18),
                        topEnd: const Radius.circular(18),
                        bottomStart: Radius.circular(mine ? 18 : 6),
                        bottomEnd: Radius.circular(mine ? 6 : 18),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        DarbSpace.sm,
                        DarbSpace.xs,
                        DarbSpace.sm,
                        DarbSpace.xs,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Directionality(
                            textDirection: textDirection,
                            child: Text(
                              content,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: mine ? tokens.onLantern : tokens.ink,
                                  ),
                            ),
                          ),
                          if (time != null) ...[
                            const SizedBox(height: 2),
                            SizedBox(
                              width: double.infinity,
                              child: Align(
                                alignment: AlignmentDirectional.centerEnd,
                                child: Text(
                                  time,
                                  textDirection: TextDirection.ltr,
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: mine
                                            ? tokens.onLantern.withValues(
                                                alpha: 0.72,
                                              )
                                            : tokens.muted,
                                      ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

bool _sameDay(DateTime a, DateTime b) {
  final la = a.toLocal();
  final lb = b.toLocal();
  return la.year == lb.year && la.month == lb.month && la.day == lb.day;
}

String _dayLabel(BuildContext context, DateTime value) {
  final l10n = AppLocalizations.of(context);
  final local = value.toLocal();
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(local.year, local.month, local.day);
  if (day == today) return l10n.chatToday;
  if (day == today.subtract(const Duration(days: 1))) {
    return l10n.chatYesterday;
  }
  return DateFormat.yMMMd(Localizations.localeOf(context).toString())
      .format(local);
}

TextDirection _directionFor(String text, TextDirection fallback) {
  for (final rune in text.runes) {
    if (_isRtlRune(rune)) return TextDirection.rtl;
    if (_isLtrRune(rune)) return TextDirection.ltr;
  }
  return fallback;
}

bool _isRtlRune(int rune) =>
    (rune >= 0x0590 && rune <= 0x08FF) ||
    (rune >= 0xFB1D && rune <= 0xFDFF) ||
    (rune >= 0xFE70 && rune <= 0xFEFF);

bool _isLtrRune(int rune) =>
    (rune >= 0x0041 && rune <= 0x005A) ||
    (rune >= 0x0061 && rune <= 0x007A) ||
    (rune >= 0x00C0 && rune <= 0x024F);
