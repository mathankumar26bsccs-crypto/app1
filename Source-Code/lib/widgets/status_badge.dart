import 'package:material_ui/material_ui.dart';

import '../models/enums.dart';
import '../theme/app_theme.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.status,
    this.label,
    this.compact = false,
  });

  final CheckStatus status;
  final String? label;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final (color, icon) = switch (status) {
      CheckStatus.pass => (AppTheme.safeGreen, Icons.check_circle_outline),
      CheckStatus.caution => (AppTheme.warningAmber, Icons.info_outline),
      CheckStatus.fail => (AppTheme.dangerRed, Icons.warning_amber_rounded),
      CheckStatus.insufficientData => (
        AppTheme.neutralSlate,
        Icons.help_outline,
      ),
    };

    return Semantics(
      label: label ?? status.label,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 10,
          vertical: compact ? 4 : 6,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: compact ? 14 : 16, color: color),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label ?? status.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: compact ? 11.5 : 12.5,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SeverityBadge extends StatelessWidget {
  const SeverityBadge({super.key, required this.severity});

  final ConcernSeverity severity;

  @override
  Widget build(BuildContext context) {
    final (color, icon) = switch (severity) {
      ConcernSeverity.high => (AppTheme.dangerRed, Icons.error_outline),
      ConcernSeverity.medium => (
        AppTheme.warningAmber,
        Icons.warning_amber_outlined,
      ),
      ConcernSeverity.low => (AppTheme.infoBlue, Icons.info_outline),
      ConcernSeverity.info => (AppTheme.neutralSlate, Icons.notes_outlined),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            severity.label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
