import 'package:flutter/material.dart';
import 'package:sistem_cuti_mobile/config/theme.dart';
import 'package:sistem_cuti_mobile/widgets/app_button.dart';

class AppDialog {
  static Future<bool?> showConfirm({
    required BuildContext context,
    required String title,
    required String message,
    String confirmText = 'Ya',
    String cancelText = 'Batal',
    bool isDanger = false,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
        content: Text(
          message,
          style: const TextStyle(color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              cancelText,
              style: const TextStyle(color: AppTheme.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              confirmText,
              style: TextStyle(
                color: isDanger
                    ? AppTheme.dangerColor
                    : AppTheme.primaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Future<void> showError({
    required BuildContext context,
    required String message,
  }) {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        icon: const Icon(
          Icons.error_outline,
          color: AppTheme.dangerColor,
          size: 48,
        ),
        title: const Text(
          'Terjadi Kesalahan',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        content: Text(message),
        actions: [
          AppButton(
            text: 'OK',
            width: 100,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  static Future<void> showSuccess({
    required BuildContext context,
    required String message,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        icon: const Icon(
          Icons.check_circle_outline,
          color: AppTheme.successColor,
          size: 48,
        ),
        title: const Text(
          'Berhasil',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        content: Text(message),
        actions: [
          AppButton(
            text: 'OK',
            width: 100,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}