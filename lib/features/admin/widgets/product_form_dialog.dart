import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../models/models.dart';
import '../../../features/products/providers/product_provider.dart';
import 'image_upload_widget.dart';

/// Product Form Dialog
/// 
/// Dialog để thêm hoặc sửa sản phẩm với form đầy đủ
class ProductFormDialog extends StatefulWidget {
  final Product? product;
  final Function(Product) onSave;

  const ProductFormDialog({
    super.key,
    this.product,
    required this.onSave,
  });

  @override
  State<ProductFormDialog> createState() => _ProductFormDialogState();
}

class _ProductFormDialogState extends State<ProductFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _priceController;
  late TextEditingController _salePriceController;
  late TextEditingController _stockController;
  late TextEditingController _slugController;
  
  String? _selectedCategoryId;
  bool _isFeatured = false;
  bool _isActive = true;
  List<String> _imageUrls = [];
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    _nameController = TextEditingController(text: product?.name ?? '');
    _descriptionController = TextEditingController(text: product?.description ?? '');
    _priceController = TextEditingController(text: product?.price.toString() ?? '');
    _salePriceController = TextEditingController(
      text: product?.salePrice?.toString() ?? '',
    );
    _stockController = TextEditingController(text: product?.stock.toString() ?? '0');
    _slugController = TextEditingController(text: product?.slug ?? '');
    _selectedCategoryId = product?.categoryId;
    _isFeatured = product?.isFeatured ?? false;
    _isActive = product?.isActive ?? true;
    _imageUrls = List.from(product?.imageUrls ?? []);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _salePriceController.dispose();
    _stockController.dispose();
    _slugController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        constraints: const BoxConstraints(maxWidth: 800),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(AppConstants.defaultPadding),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(AppConstants.defaultBorderRadius),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      widget.product == null ? 'Thêm sản phẩm' : 'Sửa sản phẩm',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
              // Form content
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppConstants.defaultPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Product images
                      ImageUploadWidget(
                        imageUrls: _imageUrls,
                        onImagesChanged: (urls) {
                          setState(() {
                            _imageUrls = urls;
                          });
                        },
                      ),
                      const SizedBox(height: 16),
                      // Name
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Tên sản phẩm *',
                          prefixIcon: Icon(Icons.shopping_bag),
                        ),
                        enabled: !_isSaving,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Vui lòng nhập tên sản phẩm';
                          }
                          if (value.length < AppConstants.minNameLength) {
                            return 'Tên phải có ít nhất ${AppConstants.minNameLength} ký tự';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      // Description
                      TextFormField(
                        controller: _descriptionController,
                        decoration: const InputDecoration(
                          labelText: 'Mô tả *',
                          prefixIcon: Icon(Icons.description),
                        ),
                        enabled: !_isSaving,
                        maxLines: 4,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Vui lòng nhập mô tả';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      // Category
                      Consumer<ProductProvider>(
                        builder: (context, productProvider, child) {
                          final categories = productProvider.categories;
                          return DropdownButtonFormField<String?>(
                            value: _selectedCategoryId,
                            decoration: const InputDecoration(
                              labelText: 'Danh mục',
                              prefixIcon: Icon(Icons.category),
                            ),
                            items: [
                              const DropdownMenuItem<String?>(
                                value: null,
                                child: Text('Chọn danh mục'),
                              ),
                              ...categories.map((category) => DropdownMenuItem(
                                    value: category.id,
                                    child: Text(category.name),
                                  )),
                            ],
                            onChanged: _isSaving
                                ? null
                                : (value) {
                                    setState(() {
                                      _selectedCategoryId = value;
                                    });
                                  },
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      // Price and Sale Price Row
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _priceController,
                              decoration: const InputDecoration(
                                labelText: 'Giá gốc *',
                                prefixIcon: Icon(Icons.attach_money),
                              ),
                              enabled: !_isSaving,
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Vui lòng nhập giá';
                                }
                                final price = double.tryParse(value);
                                if (price == null || price < 0) {
                                  return 'Giá không hợp lệ';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextFormField(
                              controller: _salePriceController,
                              decoration: const InputDecoration(
                                labelText: 'Giá khuyến mãi',
                                prefixIcon: Icon(Icons.local_offer),
                              ),
                              enabled: !_isSaving,
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value != null && value.isNotEmpty) {
                                  final salePrice = double.tryParse(value);
                                  final price = double.tryParse(_priceController.text);
                                  if (salePrice == null || salePrice < 0) {
                                    return 'Giá không hợp lệ';
                                  }
                                  if (price != null && salePrice >= price) {
                                    return 'Giá khuyến mãi phải nhỏ hơn giá gốc';
                                  }
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Stock
                      TextFormField(
                        controller: _stockController,
                        decoration: const InputDecoration(
                          labelText: 'Số lượng tồn kho *',
                          prefixIcon: Icon(Icons.inventory),
                        ),
                        enabled: !_isSaving,
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Vui lòng nhập số lượng';
                          }
                          final stock = int.tryParse(value);
                          if (stock == null || stock < 0) {
                            return 'Số lượng không hợp lệ';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      // Slug
                      TextFormField(
                        controller: _slugController,
                        decoration: const InputDecoration(
                          labelText: 'Slug (URL-friendly)',
                          prefixIcon: Icon(Icons.link),
                          hintText: 'san-pham-abc',
                        ),
                        enabled: !_isSaving,
                      ),
                      const SizedBox(height: 16),
                      // Checkboxes
                      CheckboxListTile(
                        title: const Text('Sản phẩm nổi bật'),
                        value: _isFeatured,
                        onChanged: _isSaving
                            ? null
                            : (value) {
                                setState(() {
                                  _isFeatured = value ?? false;
                                });
                              },
                        controlAffinity: ListTileControlAffinity.leading,
                      ),
                      CheckboxListTile(
                        title: const Text('Đang hoạt động'),
                        value: _isActive,
                        onChanged: _isSaving
                            ? null
                            : (value) {
                                setState(() {
                                  _isActive = value ?? true;
                                });
                              },
                        controlAffinity: ListTileControlAffinity.leading,
                      ),
                    ],
                  ),
                ),
              ),
              // Actions
              Container(
                padding: const EdgeInsets.all(AppConstants.defaultPadding),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceVariant,
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(AppConstants.defaultBorderRadius),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
                      child: const Text('Hủy'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _isSaving ? null : _saveProduct,
                      child: _isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(widget.product == null ? 'Thêm' : 'Lưu'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _saveProduct() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    // Create product object
    final product = Product(
      id: widget.product?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      price: double.parse(_priceController.text),
      salePrice: _salePriceController.text.trim().isEmpty
          ? null
          : double.tryParse(_salePriceController.text.trim()),
      stock: int.parse(_stockController.text),
      categoryId: _selectedCategoryId,
      slug: _slugController.text.trim().isEmpty
          ? null
          : _slugController.text.trim(),
      imageUrls: _imageUrls,
      isFeatured: _isFeatured,
      isActive: _isActive,
      createdAt: widget.product?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );

    // TODO: Call API to save product
    // Simulate API call
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        widget.onSave(product);
      }
    });
  }
}
