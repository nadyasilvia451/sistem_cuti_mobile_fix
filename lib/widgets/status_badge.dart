import 'package:flutter/material.dart';
import 'package:sistem_cuti_mobile/config/theme.dart';

class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  Color get _backgroundColor {
    switch (status.toLowerCase()) {
      case 'approved':
        return AppTheme.successColor.withOpacity(0.1);
      case 'rejected':
        return AppTheme.dangerColor.withOpacity(0.1);
      case 'pending':
      default:
        return AppTheme.warningColor.withOpacity(0.1);
    }
  }

  Color get _textColor {
    switch (status.toLowerCase()) {
      case 'approved':
        return AppTheme.successColor;
      case 'rejected':
        return AppTheme.dangerColor;
      case 'pending':
      default:
        return AppTheme.warningColor;
    }
  }

  String get _label {
    switch (status.toLowerCase()) {
      case 'approved':
        return 'Approved';
      case 'rejected':
        return 'Rejected';
      case 'pending':
      default:
        return 'Pending';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _label,
        style: TextStyle(
          color: _textColor,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}
