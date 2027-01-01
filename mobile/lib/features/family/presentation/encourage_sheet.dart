import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../app/theme/app_theme_tokens.dart';
import '../../../core/error/failure.dart';
import '../../../core/ui/darb_metrics.dart';
import '../../../core/ui/lantern_form.dart';
import '../../../l10n/app_localizations.dart';
import '../../journey/domain/entities/encouragement.dart';
import '../../journey/domain/repositories/journey_repository.dart';
import '../../journey/presentation/journey_labels.dart';
import 'sheet_frame.dart';

/// Sends one of the fixed messages; true once something was sent.
Future<bool> showEncourageSheet(
  BuildContext context, {
  required String childId,
  required String childName,
}) async =>
    await showFamilySheet<bool>(
      context,
      (_) => _EncourageSheet(childId: childId, childName: childName),
    ) ??
    false;

/// The server answers 400 with this text on the sixth message of a day.
bool _isDailyLimit(Failure failure) =>
    failure.message.contains('Daily encouragement limit');

class _EncourageSheet extends StatefulWidget {
  const _EncourageSheet({required this.childId, required this.childName});

  final String childId;
  final String childName;

  @override
  State<_EncourageSheet> createState() => _EncourageSheetState();
}

enum _Stage { choosing, sending, sent, limit }

class _EncourageSheetState extends State<_EncourageSheet> {
  var _stage = _Stage.choosing;
  EncouragementCode? _choice;
  var _failed = false;

  Future<void> _send() async {
    setState(() {
      _stage = _Stage.sending;
      _failed = false;
    });
    var next = _Stage.sent;
    var failed = false;
    try {
      await getIt<JourneyRepository>().sendEncouragement(
        widget.childId,
        _choice!,
      );
    } on Failure catch (failure) {
      failed = !_isDailyLimit(failure);
      next = failed ? _Stage.choosing : _Stage.limit;
    }
    if (!mounted) return;
    setState(() {
      _stage = next;
      _failed = failed;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final tokens = AppThemeTokens.of(context);
    final name = isolateName(context, widget.childName);
    Widget done(IconData icon, String title, String body) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Icon(icon, size: 48, color: tokens.goldInk),
        const SizedBox(height: DarbSpace.sm),
        Semantics(
          liveRegion: true,
          child: Text(
            title,
            style: text.headlineSmall,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: DarbSpace.xs),
        Text(body, style: text.bodyLarge, textAlign: TextAlign.center),
        const SizedBox(height: DarbSpace.lg),
        LanternSubmitButton(
          label: l10n.familyDone,
          onPressed: () => Navigator.of(context).pop(_stage == _Stage.sent),
        ),
      ],
    );

    return switch (_stage) {
      _Stage.sent => done(
        Icons.favorite,
        l10n.familySentTitle(name),
        l10n.familySentBody(encouragementText(l10n, _choice!)),
      ),
      _Stage.limit => done(
        Icons.nights_stay_outlined,
        l10n.familyLimitTitle,
        l10n.familyLimitBody,
      ),
      _ => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(l10n.familySheetTitle(name), style: text.titleLarge),
          ),
          const SizedBox(height: DarbSpace.sm),
          for (final code in EncouragementCode.values)
            Padding(
              padding: const EdgeInsets.only(bottom: DarbSpace.xs),
              child: _Choice(
                label: encouragementText(l10n, code),
                selected: _choice == code,
                onTap: _stage == _Stage.sending
                    ? null
                    : () => setState(() => _choice = code),
              ),
            ),
          if (_failed)
            Semantics(
              liveRegion: true,
              child: Text(
                l10n.familySendFailed,
                style: text.bodyMedium?.copyWith(color: tokens.danger),
              ),
            ),
          const SizedBox(height: DarbSpace.sm),
          LanternSubmitButton(
            label: l10n.familySend,
            busy: _stage == _Stage.sending,
            onPressed: _choice == null || _stage == _Stage.sending
                ? null
                : _send,
          ),
        ],
      ),
    };
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final radius = BorderRadius.circular(DarbRadius.control);
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: selected ? tokens.sunken : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: selected ? tokens.lantern : tokens.sunken,
            width: 2,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.all(DarbSpace.sm),
            child: Row(
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: selected ? tokens.lantern : tokens.muted,
                ),
                const SizedBox(width: DarbSpace.sm),
                Expanded(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
