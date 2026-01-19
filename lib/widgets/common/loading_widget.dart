import 'package:flutter/material.dart';

/// Loading Widget
/// 
/// Widget hiển thị loading indicator tái sử dụng với nhiều tùy chọn:
/// - Message tùy chỉnh
/// - Kích thước indicator
/// - Màu sắc
/// - Fullscreen mode
/// - Compact mode (cho inline loading)
class LoadingWidget extends StatelessWidget {
  /// Message hiển thị dưới indicator
  final String? message;

  /// Kích thước indicator (mặc định: null - dùng default)
  final double? size;

  /// Màu sắc indicator (mặc định: null - dùng theme color)
  final Color? color;

  /// Hiển thị fullscreen với backdrop (mặc định: false)
  final bool fullscreen;

  /// Compact mode - hiển thị nhỏ gọn hơn (mặc định: false)
  final bool compact;

  /// Padding xung quanh widget (mặc định: null - dùng default)
  final EdgeInsets? padding;

  const LoadingWidget({
    super.key,
    this.message,
    this.size,
    this.color,
    this.fullscreen = false,
    this.compact = false,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final indicator = compact
        ? SizedBox(
            width: size ?? 16,
            height: size ?? 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: color != null
                  ? AlwaysStoppedAnimation<Color>(color!)
                  : null,
            ),
          )
        : CircularProgressIndicator(
            strokeWidth: 3,
            valueColor: color != null
                ? AlwaysStoppedAnimation<Color>(color!)
                : null,
          );

    final content = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        indicator,
        if (message != null && !compact) ...[
          const SizedBox(height: 16),
          Text(
            message!,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withValues(
                        alpha: 0.7,
                      ),
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );

    if (fullscreen) {
      return Container(
        color: Colors.black.withValues(alpha: 0.3),
        child: Center(
          child: Card(
            child: Padding(
              padding: padding ?? const EdgeInsets.all(24),
              child: content,
            ),
          ),
        ),
      );
    }

    return Center(
      child: Padding(
        padding: padding ?? EdgeInsets.zero,
        child: content,
      ),
    );
  }
}
