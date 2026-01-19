import 'package:flutter/material.dart';
import '../../../core/constants/app_constants.dart';

/// Promotion Input Widget
/// 
/// Widget để nhập mã khuyến mãi/voucher
/// Hiển thị danh sách promotions đã áp dụng và discount amount
class PromotionInput extends StatefulWidget {
  final Function(String) onApplyPromotion;
  final Function(String) onRemovePromotion;
  final Function(String) onApplyVoucher;
  final Function() onRemoveVoucher;
  final List<String> appliedPromotions;
  final String? appliedVoucher;
  final double discountAmount;
  final double shippingDiscount;
  final bool isLoading;

  const PromotionInput({
    super.key,
    required this.onApplyPromotion,
    required this.onRemovePromotion,
    required this.onApplyVoucher,
    required this.onRemoveVoucher,
    this.appliedPromotions = const [],
    this.appliedVoucher,
    this.discountAmount = 0,
    this.shippingDiscount = 0,
    this.isLoading = false,
  });

  @override
  State<PromotionInput> createState() => _PromotionInputState();
}

class _PromotionInputState extends State<PromotionInput> {
  final _promotionController = TextEditingController();
  final _voucherController = TextEditingController();
  final _promotionFocusNode = FocusNode();
  final _voucherFocusNode = FocusNode();

  @override
  void dispose() {
    _promotionController.dispose();
    _voucherController.dispose();
    _promotionFocusNode.dispose();
    _voucherFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.local_offer,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Mã khuyến mãi',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Promotion Code Input
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _promotionController,
                    focusNode: _promotionFocusNode,
                    decoration: InputDecoration(
                      hintText: 'Nhập mã khuyến mãi',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      prefixIcon: const Icon(Icons.tag),
                    ),
                    textCapitalization: TextCapitalization.characters,
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: widget.isLoading
                      ? null
                      : () {
                          final code = _promotionController.text.trim();
                          if (code.isNotEmpty) {
                            widget.onApplyPromotion(code);
                            _promotionController.clear();
                            _promotionFocusNode.unfocus();
                          }
                        },
                  child: const Text('Áp dụng'),
                ),
              ],
            ),

            // Voucher Code Input
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _voucherController,
                    focusNode: _voucherFocusNode,
                    decoration: InputDecoration(
                      hintText: 'Nhập mã voucher',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      prefixIcon: const Icon(Icons.card_giftcard),
                    ),
                    textCapitalization: TextCapitalization.characters,
                    enabled: widget.appliedVoucher == null,
                  ),
                ),
                const SizedBox(width: 8),
                if (widget.appliedVoucher == null)
                  ElevatedButton(
                    onPressed: widget.isLoading
                        ? null
                        : () {
                            final code = _voucherController.text.trim();
                            if (code.isNotEmpty) {
                              widget.onApplyVoucher(code);
                              _voucherController.clear();
                              _voucherFocusNode.unfocus();
                            }
                          },
                    child: const Text('Áp dụng'),
                  )
                else
                  IconButton(
                    onPressed: () {
                      widget.onRemoveVoucher();
                      _voucherController.clear();
                    },
                    icon: const Icon(Icons.close),
                    color: Colors.red,
                  ),
              ],
            ),

            // Applied Promotions List
            if (widget.appliedPromotions.isNotEmpty || widget.appliedVoucher != null) ...[
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 8),
              if (widget.appliedPromotions.isNotEmpty) ...[
                Text(
                  'Mã khuyến mãi đã áp dụng:',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: widget.appliedPromotions.map((code) {
                    return Chip(
                      label: Text(code),
                      onDeleted: () => widget.onRemovePromotion(code),
                      deleteIcon: const Icon(Icons.close, size: 18),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 8),
              ],
              if (widget.appliedVoucher != null) ...[
                Text(
                  'Voucher đã áp dụng:',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Chip(
                  label: Text(widget.appliedVoucher!),
                  onDeleted: () => widget.onRemoveVoucher(),
                  deleteIcon: const Icon(Icons.close, size: 18),
                ),
                const SizedBox(height: 8),
              ],
              if (widget.discountAmount > 0 || widget.shippingDiscount > 0) ...[
                const Divider(),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Giảm giá:',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    Text(
                      '-${_formatPrice(widget.discountAmount)}',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
                if (widget.shippingDiscount > 0) ...[
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Miễn phí vận chuyển',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.green,
                            ),
                      ),
                      Icon(Icons.check_circle, color: Colors.green, size: 16),
                    ],
                  ),
                ],
              ],
            ],
          ],
        ),
      ),
    );
  }

  String _formatPrice(double price) {
    return '${price.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        )} đ';
  }
}
