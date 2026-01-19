import 'package:flutter/material.dart';
import '../../../models/category.dart';
import '../../../core/constants/app_constants.dart';

/// Filter Sidebar Widget
/// 
/// Widget sidebar để filter sản phẩm theo:
/// - Danh mục
/// - Khoảng giá
/// - Rating
/// 
/// Responsive: Drawer trên mobile, Sidebar trên desktop
class FilterSidebar extends StatelessWidget {
  /// Danh sách danh mục
  final List<Category> categories;

  /// Category đang được chọn
  final String? selectedCategoryId;

  /// Callback khi chọn category
  final ValueChanged<String?> onCategoryChanged;

  /// Giá tối thiểu
  final double? minPrice;

  /// Giá tối đa
  final double? maxPrice;

  /// Callback khi thay đổi giá
  final ValueChanged<RangeValues>? onPriceChanged;

  /// Rating tối thiểu
  final double? minRating;

  /// Callback khi thay đổi rating
  final ValueChanged<double?>? onRatingChanged;

  /// Callback khi reset filters
  final VoidCallback? onReset;

  const FilterSidebar({
    super.key,
    required this.categories,
    this.selectedCategoryId,
    required this.onCategoryChanged,
    this.minPrice,
    this.maxPrice,
    this.onPriceChanged,
    this.minRating,
    this.onRatingChanged,
    this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Bộ lọc',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              if (onReset != null)
                TextButton(
                  onPressed: onReset,
                  child: const Text('Đặt lại'),
                ),
            ],
          ),
          const Divider(),
          const SizedBox(height: 16),

          // Category Filter
          _buildCategoryFilter(context),

          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 24),

          // Price Filter
          _buildPriceFilter(context),

          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 24),

          // Rating Filter
          _buildRatingFilter(context),
        ],
      ),
    );
  }

  /// Build Category Filter
  Widget _buildCategoryFilter(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Danh mục',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        ...categories.map((category) {
          // ignore: deprecated_member_use
          return RadioListTile<String>(
            title: Text(category.name),
            subtitle: category.productCount != null
                ? Text('${category.productCount} sản phẩm')
                : null,
            value: category.id,
            // ignore: deprecated_member_use
            groupValue: selectedCategoryId,
            // ignore: deprecated_member_use
            onChanged: (value) {
              onCategoryChanged(value);
            },
            dense: true,
          );
        }),
        // ignore: deprecated_member_use
        RadioListTile<String?>(
          title: const Text('Tất cả'),
          value: null,
          // ignore: deprecated_member_use
          groupValue: selectedCategoryId,
          // ignore: deprecated_member_use
          onChanged: (value) {
            onCategoryChanged(null);
          },
          dense: true,
        ),
      ],
    );
  }

  /// Build Price Filter
  Widget _buildPriceFilter(BuildContext context) {
    final effectiveMinPrice = minPrice ?? 0.0;
    final effectiveMaxPrice = maxPrice ?? 10000000.0; // 10 triệu

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Khoảng giá',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        if (onPriceChanged != null)
          RangeSlider(
            values: RangeValues(effectiveMinPrice, effectiveMaxPrice),
            min: 0,
            max: 10000000,
            divisions: 100,
            labels: RangeLabels(
              '${AppConstants.currencySymbol}${effectiveMinPrice.toStringAsFixed(0)}',
              '${AppConstants.currencySymbol}${effectiveMaxPrice.toStringAsFixed(0)}',
            ),
            onChanged: onPriceChanged,
          )
        else
          Text(
            'Từ ${AppConstants.currencySymbol}${effectiveMinPrice.toStringAsFixed(0)} đến ${AppConstants.currencySymbol}${effectiveMaxPrice.toStringAsFixed(0)}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        if (onPriceChanged != null)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${AppConstants.currencySymbol}${effectiveMinPrice.toStringAsFixed(0)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Text(
                '${AppConstants.currencySymbol}${effectiveMaxPrice.toStringAsFixed(0)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
      ],
    );
  }

  /// Build Rating Filter
  Widget _buildRatingFilter(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Đánh giá',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        if (onRatingChanged != null) ...[
          ...List.generate(5, (index) {
            final rating = 5 - index;
            // ignore: deprecated_member_use
            return RadioListTile<double>(
              title: Row(
                children: [
                  ...List.generate(5, (starIndex) {
                    return Icon(
                      starIndex < rating ? Icons.star : Icons.star_border,
                      size: 20,
                      color: Colors.amber,
                    );
                  }),
                  const SizedBox(width: 8),
                  Text('Từ $rating sao trở lên'),
                ],
              ),
              value: rating.toDouble(),
              // ignore: deprecated_member_use
              groupValue: minRating,
              // ignore: deprecated_member_use
              onChanged: (value) {
                onRatingChanged?.call(value);
              },
              dense: true,
            );
          }),
          // ignore: deprecated_member_use
          RadioListTile<double?>(
            title: const Text('Tất cả'),
            value: null,
            // ignore: deprecated_member_use
            groupValue: minRating,
            // ignore: deprecated_member_use
            onChanged: (value) {
              onRatingChanged?.call(null);
            },
            dense: true,
          ),
        ] else if (minRating != null)
          Text(
            'Từ ${minRating!.toStringAsFixed(1)} sao trở lên',
            style: Theme.of(context).textTheme.bodyMedium,
          )
        else
          const Text('Tất cả'),
      ],
    );
  }
}
