import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import 'app_svg.dart';

class StatusPill extends StatelessWidget {
  final String status;
  final bool isLarge;

  const StatusPill({
    super.key,
    required this.status,
    this.isLarge = false,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    AppSvgIcon svgIcon;

    switch (status.toUpperCase()) {
      case 'PASSED':
      case 'ACTIVE':
      case 'RESOLVED':
        bg = AppTheme.statusPassed.withValues(alpha: 0.12);
        fg = AppTheme.statusPassed;
        svgIcon = AppSvgIcon.checkCircle;
        break;
      case 'PENDING':
      case 'IN_REVIEW':
        bg = AppTheme.statusPending.withValues(alpha: 0.12);
        fg = AppTheme.statusPending;
        svgIcon = AppSvgIcon.clock;
        break;
      case 'FLAGGED':
      case 'SUSPENDED':
      case 'REJECTED':
      case 'OVERDUE':
        bg = AppTheme.statusFlagged.withValues(alpha: 0.12);
        fg = AppTheme.statusFlagged;
        svgIcon = AppSvgIcon.alertTriangle;
        break;
      default:
        bg = Colors.grey.withValues(alpha: 0.12);
        fg = Colors.grey.shade700;
        svgIcon = AppSvgIcon.info;
        break;
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isLarge ? 12 : 8,
        vertical: isLarge ? 6 : 3,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: fg.withValues(alpha: 0.28), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppSvg(svgIcon, size: isLarge ? 15 : 12, color: fg),
          const SizedBox(width: 5),
          Text(
            status.toUpperCase(),
            style: TextStyle(
              color: fg,
              fontSize: isLarge ? 11.5 : 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}
