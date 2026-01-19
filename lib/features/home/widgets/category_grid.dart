import 'package:flutter/material.dart';
import '../../../models/category.dart';
import '../../../core/constants/app_constants.dart';
import '../../../routes/app_routes.dart';

/// Category Grid Widget
/// 
/// Widget hiển thị danh sách danh mục sản phẩm dưới dạng grid với modern design.
/// Hỗ trợ:
/// - Grid layout responsive
/// - Click để filter sản phẩm theo danh mục
/// - Icon và tên danh mục
/// - Modern card design với hover effects
class CategoryGrid extends StatelessWidget {
  /// Danh sách danh mục
  final List<Category> categories;

  /// Số cột trên desktop (mặc định: 4)
  final int desktopColumns;

  /// Số cột trên tablet (mặc định: 3)
  final int tabletColumns;

  /// Số cột trên mobile (mặc định: 2)
  final int mobileColumns;

  /// Callback khi click vào category
  final void Function(Category)? onCategoryTap;

  const CategoryGrid({
    super.key,
    required this.categories,
    this.desktopColumns = 4,
    this.tabletColumns = 3,
    this.mobileColumns = 2,
    this.onCategoryTap,
  });

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) {
      return const SizedBox.shrink();
    }

    final screenWidth = MediaQuery.of(context).size.width;
    final crossAxisCount = _getCrossAxisCount(screenWidth);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.85,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        return _CategoryCard(
          category: category,
          onTap: () {
            if (onCategoryTap != null) {
              onCategoryTap!(category);
            } else {
              _defaultCategoryTap(context, category);
            }
          },
        );
      },
    );
  }

  /// Get số cột dựa trên screen width
  int _getCrossAxisCount(double screenWidth) {
    if (screenWidth > 1200) {
      return desktopColumns;
    } else if (screenWidth > 600) {
      return tabletColumns;
    } else {
      return mobileColumns;
    }
  }

  /// Default category tap handler
  void _defaultCategoryTap(BuildContext context, Category category) {
    // Navigate to products page với filter category
    Navigator.pushNamed(
      context,
      AppRoutes.products,
      arguments: {'categoryId': category.id},
    );
  }
}

/// Category Card Widget với modern design
class _CategoryCard extends StatefulWidget {
  final Category category;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.category,
    required this.onTap,
  });

  @override
  State<_CategoryCard> createState() => _CategoryCardState();
}

class _CategoryCardState extends State<_CategoryCard>
    with SingleTickerProviderStateMixin {
  bool _isHovered = false;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) {
        setState(() => _isHovered = true);
        _animationController.forward();
      },
      onExit: (_) {
        setState(() => _isHovered = false);
        _animationController.reverse();
      },
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Card(
          elevation: _isHovered ? 8 : 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius * 1.5),
          ),
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius * 1.5),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius * 1.5),
                gradient: _isHovered
                    ? LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Theme.of(context).colorScheme.primaryContainer,
                          Theme.of(context).colorScheme.secondaryContainer,
                        ],
                      )
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Icon hoặc ảnh
                  if (widget.category.icon != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        widget.category.icon!,
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _buildDefaultIcon(context);
                        },
                      ),
                    )
                  else
                    _buildDefaultIcon(context),
                  const SizedBox(height: 16),
                  // Tên danh mục
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      widget.category.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: _isHovered
                                ? Theme.of(context).colorScheme.onPrimaryContainer
                                : null,
                          ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  // Số lượng sản phẩm (nếu có)
                  if (widget.category.productCount != null &&
                      widget.category.productCount! > 0) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _isHovered
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${widget.category.productCount} sản phẩm',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: _isHovered
                                  ? Colors.white
                                  : Theme.of(context).colorScheme.onPrimaryContainer,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Build default icon với modern design
  Widget _buildDefaultIcon(BuildContext context) {
    // Sử dụng icon mặc định dựa trên tên category
    IconData iconData = Icons.category;
    Color iconColor = Theme.of(context).colorScheme.primary;

    final nameLower = widget.category.name.toLowerCase();
    if (nameLower.contains('điện thoại') || nameLower.contains('phone')) {
      iconData = Icons.smartphone;
      iconColor = Colors.blue;
    } else if (nameLower.contains('laptop') || nameLower.contains('tablet')) {
      iconData = Icons.laptop;
      iconColor = Colors.purple;
    } else if (nameLower.contains('tai nghe') || nameLower.contains('headphone')) {
      iconData = Icons.headphones;
      iconColor = Colors.orange;
    } else if (nameLower.contains('đồng hồ') || nameLower.contains('watch')) {
      iconData = Icons.watch;
      iconColor = Colors.green;
    } else if (nameLower.contains('phụ kiện') || nameLower.contains('accessory')) {
      iconData = Icons.cable;
      iconColor = Colors.red;
    }

    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            iconColor.withValues(alpha: 0.1),
            iconColor.withValues(alpha: 0.2),
          ],
        ),
        shape: BoxShape.circle,
        border: Border.all(
          color: iconColor.withValues(alpha: 0.3),
          width: 2,
        ),
      ),
      child: Icon(
        iconData,
        size: 40,
        color: iconColor,
      ),
    );
  }
}
