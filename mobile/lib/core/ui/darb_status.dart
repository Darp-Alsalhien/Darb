import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme_tokens.dart';
import 'darb_metrics.dart';

/// Status colour role. Always pair with a word or icon.
enum StatusTone { neutral, success, warning, danger, info }

/// Maps a raw API status or grade to a [StatusTone].
///
/// Usage: `StatusPill(label: label, tone: toneForStatus(raw))`
StatusTone toneForStatus(String raw) {
  switch (raw.trim().toUpperCase()) {
    case 'PRESENT':
    case 'ACTIVE':
    case 'COMPLETED':
    case 'PAID':
    case 'SENT':
    case 'EXCELLENT':
    case 'VERY_GOOD':
    case 'GOOD':
      return StatusTone.success;
    case 'LATE':
    case 'PENDING':
    case 'PARTIAL':
    case 'AWAITING_GRADE':
    case 'AWAITING_TEACHER':
    case 'PAUSED':
    case 'FAIR':
      return StatusTone.warning;
    case 'ABSENT':
    case 'REJECTED':
    case 'OVERDUE':
    case 'CANCELLED':
    case 'POOR':
      return StatusTone.danger;
    case 'EXCUSED':
    case 'HOLIDAY':
    case 'IN_PROGRESS':
    case 'PLANNING':
    case 'WAIVED':
    case 'REFUNDED':
    case 'ACCEPTABLE':
      return StatusTone.info;
    case 'ENDED':
    case 'ARCHIVED':
    case 'SICK':
    case 'FAMILY':
    case 'TRAVEL':
    case 'PERSONAL':
    case 'OTHER':
    case 'BEGINNER':
    case 'INTERMEDIATE':
    case 'ADVANCED':
    case 'MEMORIZATION':
    case 'IJAZAH':
    case 'IN_PERSON':
    case 'ONLINE':
    case 'HYBRID':
    case 'CASH':
    case 'BANK_TRANSFER':
    case 'CARD':
    case 'MONTHLY':
    case 'QUARTERLY':
    case 'SEMESTER':
    case 'ANNUAL':
    case 'ONE_TIME':
    case 'FULL_ACCESS':
    case 'MANAGE_TEACHERS':
    case 'MANAGE_STUDENTS':
    case 'MANAGE_CIRCLES':
    case 'MANAGE_PAYMENTS':
    case 'VIEW_REPORTS':
    case 'ATTENDANCE_SUMMARY':
    case 'FINANCIAL':
    case 'STUDENT_PROGRESS':
    case 'TEACHER_PERFORMANCE':
    case 'ENROLLMENT':
    case 'ATTENDANCE':
    case 'RECITATION':
    case 'COMPETITION':
    case 'MILESTONE':
    case 'IN_APP':
    case 'EMAIL':
    case 'SMS':
    case 'PUSH':
      return StatusTone.neutral;
    default:
      return StatusTone.neutral;
  }
}

({Color foreground, Color background}) toneColors(
  AppThemeTokens tokens,
  StatusTone tone,
) {
  return switch (tone) {
    StatusTone.success => (foreground: tokens.success, background: tokens.successBg),
    StatusTone.warning => (foreground: tokens.warning, background: tokens.warningBg),
    StatusTone.danger => (foreground: tokens.danger, background: tokens.dangerBg),
    StatusTone.info => (foreground: tokens.info, background: tokens.infoBg),
    StatusTone.neutral => (foreground: tokens.ink, background: tokens.sunken),
  };
}

/// Compact status label. Colour never stands alone.
///
/// Usage: `StatusPill(label: l10n.statusPresent, tone: StatusTone.success)`
class StatusPill extends StatelessWidget {
  const StatusPill({
    required this.label,
    required this.tone,
    this.icon,
    super.key,
  });

  final String label;
  final StatusTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final colors = toneColors(tokens, tone);
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(10, 6, 10, 6),
        decoration: BoxDecoration(
          color: colors.background,
          borderRadius: BorderRadius.circular(DarbRadius.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14, color: colors.foreground),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: colors.foreground,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
