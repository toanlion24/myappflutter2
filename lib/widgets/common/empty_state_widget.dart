import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';

/// Empty State Widget
/// 
/// Widget hiển thị empty state khi không có dữ liệu.
/// Có thể tùy chỉnh:
/// - Icon và message
/// - Action button
/// - Kích thước và màu sắc
class EmptyStateWidget extends StatelessWidget {
  /// Icon hiển thị (mặc định: Icons.inbox_outlined)
  final IconData icon;

  /// Message hiển thị
  final String message;

  /// Subtitle/description (tùy chọn)
  final String? subtitle;

  /// Action button (tùy chọn)
  final Widget? actionButton;

  /// Text và callback cho action button đơn giản
  final String? actionText;
  final VoidCallback? onAction;

  /// Màu sắc icon (mặc định: null - dùng theme color với opacity)
  final Color? iconColor;

  /// Kích thước icon (mặc định: 64)
  final double iconSize;

  /// Padding xung quanh widget
  final EdgeInsets? padding;

  /// Compact mode - hiển thị nhỏ gọn hơn (mặc định: false)
  final bool compact;

  const EmptyStateWidget({
    super.key,
    this.icon = Icons.inbox_outlined,
    required this.message,
    this.subtitle,
    this.actionButton,
    this.actionText,
    this.onAction,
    this.iconColor,
    this.iconSize = 64,
    this.padding,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final effectivePadding = padding ??
        EdgeInsets.all(compact ? AppConstants.defaultPadding : 48);
    final effectiveIconColor = iconColor ??
        Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4);

    return Center(
      child: Padding(
        padding: effectivePadding,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: compact ? iconSize * 0.75 : iconSize,
              color: effectiveIconColor,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withValues(
                          alpha: 0.7,
                        ),
                    fontWeight: FontWeight.w500,
                  ),
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(
                subtitle!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withValues(
                            alpha: 0.5,
                          ),
                    ),
                textAlign: TextAlign.center,
              ),
            ],
            if (actionButton != null) ...[
              const SizedBox(height: 24),
              actionButton!,
            ] else if (actionText != null && onAction != null) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.add),
                label: Text(actionText!),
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

/// Empty State Widget với các preset phổ biến
extension EmptyStatePresets on EmptyStateWidget {
  /// Empty state cho danh sách sản phẩm trống
  static Widget products({
    VoidCallback? onAction,
    EdgeInsets? padding,
  }) {
    return EmptyStateWidget(
      icon: Icons.store_outlined,
      message: 'Chưa có sản phẩm nào',
      subtitle: 'Hãy quay lại sau để xem các sản phẩm mới',
      actionText: onAction != null ? 'Xem sản phẩm' : null,
      onAction: onAction,
      padding: padding,
    );
  }

  /// Empty state cho giỏ hàng trống
  static Widget cart({
    VoidCallback? onAction,
    EdgeInsets? padding,
  }) {
    return EmptyStateWidget(
      icon: Icons.shopping_cart_outlined,
      message: 'Giỏ hàng của bạn đang trống',
      subtitle: 'Hãy thêm sản phẩm vào giỏ hàng để tiếp tục mua sắm',
      actionText: onAction != null ? 'Mua sắm ngay' : null,
      onAction: onAction,
      padding: padding,
    );
  }

  /// Empty state cho danh sách đơn hàng trống
  static Widget orders({
    VoidCallback? onAction,
    EdgeInsets? padding,
  }) {
    return EmptyStateWidget(
      icon: Icons.receipt_long_outlined,
      message: 'Chưa có đơn hàng nào',
      subtitle: 'Các đơn hàng của bạn sẽ hiển thị ở đây',
      actionText: onAction != null ? 'Mua sắm ngay' : null,
      onAction: onAction,
      padding: padding,
    );
  }

  /// Empty state cho kết quả tìm kiếm trống
  static Widget search({
    String? query,
    VoidCallback? onAction,
    EdgeInsets? padding,
  }) {
    return EmptyStateWidget(
      icon: Icons.search_off,
      message: query != null
          ? 'Không tìm thấy kết quả cho "$query"'
          : 'Không tìm thấy kết quả',
      subtitle: 'Hãy thử tìm kiếm với từ khóa khác',
      actionText: onAction != null ? 'Xem tất cả sản phẩm' : null,
      onAction: onAction,
      padding: padding,
    );
  }

  /// Empty state cho danh sách yêu thích trống
  static Widget favorites({
    VoidCallback? onAction,
    EdgeInsets? padding,
  }) {
    return EmptyStateWidget(
      icon: Icons.favorite_border,
      message: 'Chưa có sản phẩm yêu thích',
      subtitle: 'Hãy thêm sản phẩm vào danh sách yêu thích',
      actionText: onAction != null ? 'Khám phá sản phẩm' : null,
      onAction: onAction,
      padding: padding,
    );
  }
}
