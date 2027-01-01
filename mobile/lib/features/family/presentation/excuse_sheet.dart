import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../app/theme/app_theme_tokens.dart';
import '../../../core/error/failure.dart';
import '../../../core/ui/darb_metrics.dart';
import '../../../core/ui/lantern_form.dart';
import '../../../l10n/app_localizations.dart';
import '../../attendance/domain/entities/excuse_input.dart';
import '../../attendance/domain/repositories/attendance_repository.dart';
import '../../attendance/presentation/attendance_labels.dart';
import '../../journey/presentation/journey_labels.dart';
import '../domain/family_models.dart';
import 'sheet_frame.dart';

const _reasons = ['SICK', 'FAMILY', 'TRAVEL', 'PERSONAL', 'OTHER'];

/// The same single field as the web: why [record] was missed. True once sent.
Future<bool> showExcuseSheet(
  BuildContext context, {
  required String childName,
  required AttendanceEntry record,
}) async {
  final sent =
      await showFamilySheet<bool>(
        context,
        (_) => _ExcuseSheet(childName: childName, record: record),
      ) ??
      false;
  if (sent && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).submitExcuseSuccess)),
    );
  }
  return sent;
}

class _ExcuseSheet extends StatefulWidget {
  const _ExcuseSheet({required this.childName, required this.record});

  final String childName;
  final AttendanceEntry record;

  @override
  State<_ExcuseSheet> createState() => _ExcuseSheetState();
}

class _ExcuseSheetState extends State<_ExcuseSheet> {
  var _reason = _reasons.first;
  var _sending = false;
  var _failed = false;

  Future<void> _send() async {
    setState(() {
      _sending = true;
      _failed = false;
    });
    try {
      await getIt<AttendanceRepository>().submitExcuse(
        widget.record.id,
        ExcuseInput(absenceReason: _reason),
      );
      if (mounted) Navigator.of(context).pop(true);
    } on Failure {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final tokens = AppThemeTokens.of(context);
    final record = widget.record;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(l10n.familyExcuseTitle, style: text.titleLarge),
        ),
        const SizedBox(height: DarbSpace.xxs),
        Text(
          [
            isolateName(context, widget.childName),
            shortDate(context, record.date),
            if (record.circleName.isNotEmpty)
              isolateName(context, record.circleName),
          ].join(' · '),
          style: text.bodyMedium?.copyWith(color: tokens.muted),
        ),
        const SizedBox(height: DarbSpace.xxs),
        Text(
          l10n.familyExcuseStreakNote,
          style: text.bodyMedium?.copyWith(color: tokens.muted),
        ),
        const SizedBox(height: DarbSpace.md),
        Text(l10n.fieldAbsenceReason, style: text.titleSmall),
        const SizedBox(height: DarbSpace.xs),
        Wrap(
          spacing: DarbSpace.xs,
          runSpacing: DarbSpace.xs,
          children: [
            for (final reason in _reasons)
              ChoiceChip(
                label: Text(absenceReasonLabel(l10n, reason)),
                selected: _reason == reason,
                onSelected: _sending
                    ? null
                    : (_) => setState(() => _reason = reason),
              ),
          ],
        ),
        if (_failed) ...[
          const SizedBox(height: DarbSpace.sm),
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.familyExcuseFailed,
              style: text.bodyMedium?.copyWith(color: tokens.danger),
            ),
          ),
        ],
        const SizedBox(height: DarbSpace.lg),
        LanternSubmitButton(
          label: l10n.submitExcuseSubmit,
          busy: _sending,
          onPressed: _sending ? null : _send,
        ),
      ],
    );
  }
}
