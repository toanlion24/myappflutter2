import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';

/// Error Widget
/// 
/// Widget hiển thị lỗi với khả năng retry.
/// Có thể tùy chỉnh:
/// - Message lỗi
/// - Icon
/// - Retry button
/// - Action button tùy chỉnh
class ErrorWidget extends StatelessWidget {
  /// Message lỗi hiển thị
  final String message;

  /// Icon hiển thị (mặc định: Icons.error_outline)
  final IconData? icon;

  /// Màu sắc icon (mặc định: Colors.red)
  final Color? iconColor;

  /// Callback khi nhấn retry button
  final VoidCallback? onRetry;

  /// Text của retry button (mặc định: 'Thử lại')
  final String? retryText;

  /// Action button tùy chỉnh (hiển thị thay vì retry button nếu có)
  final Widget? actionButton;

  /// Padding xung quanh widget
  final EdgeInsets? padding;

  /// Compact mode - hiển thị nhỏ gọn hơn (mặc định: false)
  final bool compact;

  const ErrorWidget({
    super.key,
    required this.message,
    this.icon,
    this.iconColor,
    this.onRetry,
    this.retryText,
    this.actionButton,
    this.padding,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveIcon = icon ?? Icons.error_outline;
    final effectiveIconColor = iconColor ?? Colors.red;
    final effectivePadding = padding ??
        EdgeInsets.all(compact ? AppConstants.defaultPadding : 32);

    return Center(
      child: Padding(
        padding: effectivePadding,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              effectiveIcon,
              size: compact ? 48 : 64,
              color: effectiveIconColor,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withValues(
                          alpha: 0.7,
                        ),
                  ),
              textAlign: TextAlign.center,
            ),
            if (actionButton != null) ...[
              const SizedBox(height: 24),
              actionButton!,
            ] else if (onRetry != null) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: Text(retryText ?? 'Thử lại'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Error Banner Widget
/// 
/// Widget hiển thị lỗi dạng banner (phù hợp cho inline errors)
class ErrorBannerWidget extends StatelessWidget {
  /// Message lỗi
  final String message;

  /// Callback khi nhấn dismiss
  final VoidCallback? onDismiss;

  /// Màu sắc background (mặc định: Colors.red.shade50)
  final Color? backgroundColor;

  /// Màu sắc text (mặc định: Colors.red.shade700)
  final Color? textColor;

  const ErrorBannerWidget({
    super.key,
    required this.message,
    this.onDismiss,
    this.backgroundColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveBgColor = backgroundColor ?? Colors.red.shade50;
    final effectiveTextColor = textColor ?? Colors.red.shade700;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: effectiveBgColor,
        borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
        border: Border.all(
          color: effectiveTextColor.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline,
            color: effectiveTextColor,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: effectiveTextColor,
                fontSize: 14,
              ),
            ),
          ),
          if (onDismiss != null)
            IconButton(
              icon: Icon(
                Icons.close,
                color: effectiveTextColor,
                size: 20,
              ),
              onPressed: onDismiss,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
        ],
      ),
    );
  }
}
