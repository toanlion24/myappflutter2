import 'package:flutter/material.dart';
import '../../models/product_variant.dart';

/// Variant Selector Widget
/// 
/// Widget để chọn màu sắc và size của sản phẩm
/// Hiển thị stock của từng variant và disable variants hết hàng
class VariantSelector extends StatefulWidget {
  final List<ProductVariant> variants;
  final List<String> variantAttributes; // ['color', 'size']
  final ProductVariant? selectedVariant;
  final Function(ProductVariant) onVariantSelected;
  final bool showStock;

  const VariantSelector({
    super.key,
    required this.variants,
    required this.variantAttributes,
    this.selectedVariant,
    required this.onVariantSelected,
    this.showStock = true,
  });

  @override
  State<VariantSelector> createState() => _VariantSelectorState();
}

class _VariantSelectorState extends State<VariantSelector> {
  ProductVariant? _selectedVariant;
  Map<String, String> _selectedAttributes = {};

  @override
  void initState() {
    super.initState();
    _selectedVariant = widget.selectedVariant;
    if (_selectedVariant != null) {
      _selectedAttributes = Map<String, String>.from(_selectedVariant!.attributes);
    }
  }

  @override
  void didUpdateWidget(VariantSelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedVariant != oldWidget.selectedVariant) {
      _selectedVariant = widget.selectedVariant;
      if (_selectedVariant != null) {
        _selectedAttributes = Map<String, String>.from(_selectedVariant!.attributes);
      }
    }
  }

  void _selectAttribute(String attributeKey, String attributeValue) {
    setState(() {
      _selectedAttributes[attributeKey] = attributeValue;
      
      // Tìm variant phù hợp với các attributes đã chọn
      _selectedVariant = widget.variants.firstWhere(
        (v) {
          if (v.attributes.length != _selectedAttributes.length) return false;
          for (final entry in _selectedAttributes.entries) {
            if (v.attributes[entry.key] != entry.value) return false;
          }
          return true;
        },
        orElse: () => widget.variants.first,
      );
    });

    widget.onVariantSelected(_selectedVariant!);
  }

  /// Lấy danh sách giá trị có sẵn cho một attribute
  List<String> _getAvailableValues(String attributeKey) {
    final values = <String>{};
    for (final variant in widget.variants) {
      if (variant.attributes.containsKey(attributeKey)) {
        values.add(variant.attributes[attributeKey]!);
      }
    }
    return values.toList();
  }

  /// Kiểm tra xem một giá trị attribute có sẵn không (có variant còn hàng)
  bool _isValueAvailable(String attributeKey, String attributeValue) {
    // Kiểm tra các attributes đã chọn khác
    final testAttributes = Map<String, String>.from(_selectedAttributes);
    testAttributes[attributeKey] = attributeValue;

    // Tìm variant phù hợp
    final matchingVariant = widget.variants.firstWhere(
      (v) {
        if (v.attributes.length != testAttributes.length) return false;
        for (final entry in testAttributes.entries) {
          if (v.attributes[entry.key] != entry.value) return false;
        }
        return true;
      },
      orElse: () => widget.variants.first,
    );

    return matchingVariant.isInStock;
  }

  /// Lấy variant hiện tại dựa trên selected attributes
  ProductVariant? _getCurrentVariant() {
    if (_selectedAttributes.isEmpty) return null;

    try {
      return widget.variants.firstWhere(
        (v) {
          if (v.attributes.length != _selectedAttributes.length) return false;
          for (final entry in _selectedAttributes.entries) {
            if (v.attributes[entry.key] != entry.value) return false;
          }
          return true;
        },
      );
    } catch (e) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.variants.isEmpty) {
      return const SizedBox.shrink();
    }

    final currentVariant = _getCurrentVariant();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Hiển thị từng attribute
        ...widget.variantAttributes.map((attributeKey) {
          final availableValues = _getAvailableValues(attributeKey);
          final selectedValue = _selectedAttributes[attributeKey];

          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _formatAttributeName(attributeKey),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: availableValues.map((value) {
                    final isSelected = selectedValue == value;
                    final isAvailable = _isValueAvailable(attributeKey, value);

                    return _buildAttributeChip(
                      context,
                      value: value,
                      isSelected: isSelected,
                      isAvailable: isAvailable,
                      onTap: () => _selectAttribute(attributeKey, value),
                    );
                  }).toList(),
                ),
              ],
            ),
          );
        }),

        // Hiển thị thông tin variant đã chọn
        if (currentVariant != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'SKU: ${currentVariant.sku}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      if (widget.showStock) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Còn lại: ${currentVariant.availableStock} sản phẩm',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: currentVariant.isInStock
                                    ? Colors.green
                                    : Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ],
                    ],
                  ),
                ),
                Text(
                  '${_formatPrice(currentVariant.currentPrice)}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildAttributeChip(
    BuildContext context, {
    required String value,
    required bool isSelected,
    required bool isAvailable,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: isAvailable ? onTap : null,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? Theme.of(context).colorScheme.primary
              : (isAvailable ? Colors.white : Colors.grey[300]),
          border: Border.all(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : Colors.grey[400]!,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          value,
          style: TextStyle(
            color: isSelected
                ? Colors.white
                : (isAvailable ? Colors.black87 : Colors.grey[600]),
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  String _formatAttributeName(String key) {
    // Format: 'color' -> 'Màu sắc', 'size' -> 'Kích thước'
    switch (key.toLowerCase()) {
      case 'color':
        return 'Màu sắc';
      case 'size':
        return 'Kích thước';
      default:
        return key[0].toUpperCase() + key.substring(1);
    }
  }

  String _formatPrice(double price) {
    // Format price với dấu phẩy ngăn cách hàng nghìn
    return '${price.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        )} đ';
  }
}
