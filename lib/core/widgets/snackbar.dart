import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

enum SnackBarType {
  success,
  error,
  warning,
  info,
}

class ModernSnackBar {
  static void show(
    BuildContext context, {
    required String message,
    required SnackBarType type,
    IconData? icon,
    String? actionLabel,
    VoidCallback? onActionPressed,
    Duration duration = const Duration(seconds: 4),
  }) {
    // Determine colors and icon based on type
    Color backgroundColor;
    Color iconColor;
    IconData displayIcon;
    
    switch (type) {
      case SnackBarType.success:
        backgroundColor = AppColors.success;
        iconColor = Colors.white;
        displayIcon = icon ?? Icons.check_circle;
        break;
      case SnackBarType.error:
        backgroundColor = AppColors.error;
        iconColor = Colors.white;
        displayIcon = icon ?? Icons.error;
        break;
      case SnackBarType.warning:
        backgroundColor = AppColors.warning;
        iconColor = AppColors.textPrimary;
        displayIcon = icon ?? Icons.warning_amber;
        break;
      case SnackBarType.info:
        backgroundColor = AppColors.accent;
        iconColor = Colors.white;
        displayIcon = icon ?? Icons.info;
        break;
    }
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                displayIcon,
                color: iconColor,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  color: type == SnackBarType.warning 
                      ? AppColors.textPrimary 
                      : Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        duration: duration,
        elevation: 4,
        action: actionLabel != null && onActionPressed != null
            ? SnackBarAction(
                label: actionLabel,
                textColor: type == SnackBarType.warning 
                    ? AppColors.textPrimary 
                    : Colors.white,
                onPressed: onActionPressed,
              )
            : null,
      ),
    );
  }
}
