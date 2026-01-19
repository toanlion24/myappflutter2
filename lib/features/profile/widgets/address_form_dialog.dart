import 'package:flutter/material.dart';
import '../../../models/address.dart';

/// Address Form Dialog
/// 
/// Dialog để thêm hoặc sửa địa chỉ giao hàng
class AddressFormDialog extends StatefulWidget {
  final Address? address;
  final Function(Address) onSave;

  const AddressFormDialog({
    super.key,
    this.address,
    required this.onSave,
  });

  @override
  State<AddressFormDialog> createState() => _AddressFormDialogState();
}

class _AddressFormDialogState extends State<AddressFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _fullNameController;
  late TextEditingController _phoneController;
  late TextEditingController _addressLine1Controller;
  late TextEditingController _addressLine2Controller;
  late TextEditingController _cityController;
  late TextEditingController _districtController;
  late TextEditingController _wardController;
  late TextEditingController _postalCodeController;
  bool _isDefault = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final address = widget.address;
    _fullNameController = TextEditingController(text: address?.fullName ?? '');
    _phoneController = TextEditingController(text: address?.phone ?? '');
    _addressLine1Controller =
        TextEditingController(text: address?.addressLine1 ?? '');
    _addressLine2Controller =
        TextEditingController(text: address?.addressLine2 ?? '');
    _cityController = TextEditingController(text: address?.city ?? '');
    _districtController = TextEditingController(text: address?.district ?? '');
    _wardController = TextEditingController(text: address?.ward ?? '');
    _postalCodeController =
        TextEditingController(text: address?.postalCode ?? '');
    _isDefault = address?.isDefault ?? false;
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _addressLine1Controller.dispose();
    _addressLine2Controller.dispose();
    _cityController.dispose();
    _districtController.dispose();
    _wardController.dispose();
    _postalCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.address == null ? 'Thêm địa chỉ' : 'Sửa địa chỉ'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Full name
              TextFormField(
                controller: _fullNameController,
                decoration: const InputDecoration(
                  labelText: 'Tên người nhận *',
                  prefixIcon: Icon(Icons.person),
                ),
                enabled: !_isSaving,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập tên người nhận';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Phone
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: 'Số điện thoại *',
                  prefixIcon: Icon(Icons.phone),
                ),
                enabled: !_isSaving,
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập số điện thoại';
                  }
                  final phoneRegex = RegExp(r'^[0-9]{10,11}$');
                  if (!phoneRegex.hasMatch(value)) {
                    return 'Số điện thoại không hợp lệ';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Address line 1
              TextFormField(
                controller: _addressLine1Controller,
                decoration: const InputDecoration(
                  labelText: 'Địa chỉ (số nhà, tên đường) *',
                  prefixIcon: Icon(Icons.home),
                ),
                enabled: !_isSaving,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập địa chỉ';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Address line 2
              TextFormField(
                controller: _addressLine2Controller,
                decoration: const InputDecoration(
                  labelText: 'Địa chỉ dòng 2 (tùy chọn)',
                  prefixIcon: Icon(Icons.home_outlined),
                ),
                enabled: !_isSaving,
              ),
              const SizedBox(height: 16),
              // Ward
              TextFormField(
                controller: _wardController,
                decoration: const InputDecoration(
                  labelText: 'Phường/Xã',
                  prefixIcon: Icon(Icons.location_city),
                ),
                enabled: !_isSaving,
              ),
              const SizedBox(height: 16),
              // District
              TextFormField(
                controller: _districtController,
                decoration: const InputDecoration(
                  labelText: 'Quận/Huyện',
                  prefixIcon: Icon(Icons.location_city),
                ),
                enabled: !_isSaving,
              ),
              const SizedBox(height: 16),
              // City
              TextFormField(
                controller: _cityController,
                decoration: const InputDecoration(
                  labelText: 'Thành phố/Tỉnh *',
                  prefixIcon: Icon(Icons.location_city),
                ),
                enabled: !_isSaving,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập thành phố/tỉnh';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Postal code
              TextFormField(
                controller: _postalCodeController,
                decoration: const InputDecoration(
                  labelText: 'Mã bưu điện',
                  prefixIcon: Icon(Icons.markunread_mailbox),
                ),
                enabled: !_isSaving,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              // Is default checkbox
              CheckboxListTile(
                title: const Text('Đặt làm địa chỉ mặc định'),
                value: _isDefault,
                onChanged: _isSaving
                    ? null
                    : (value) {
                        setState(() {
                          _isDefault = value ?? false;
                        });
                      },
                controlAffinity: ListTileControlAffinity.leading,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
          child: const Text('Hủy'),
        ),
        ElevatedButton(
          onPressed: _isSaving ? null : _saveAddress,
          child: _isSaving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(widget.address == null ? 'Thêm' : 'Lưu'),
        ),
      ],
    );
  }

  void _saveAddress() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    // Create address object
    final address = Address(
      id: widget.address?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      userId: widget.address?.userId ?? 'user_1', // TODO: Get from auth provider
      fullName: _fullNameController.text.trim(),
      phone: _phoneController.text.trim(),
      addressLine1: _addressLine1Controller.text.trim(),
      addressLine2: _addressLine2Controller.text.trim().isEmpty
          ? null
          : _addressLine2Controller.text.trim(),
      city: _cityController.text.trim(),
      district: _districtController.text.trim().isEmpty
          ? null
          : _districtController.text.trim(),
      ward: _wardController.text.trim().isEmpty
          ? null
          : _wardController.text.trim(),
      postalCode: _postalCodeController.text.trim().isEmpty
          ? null
          : _postalCodeController.text.trim(),
      country: 'Vietnam',
      isDefault: _isDefault,
      createdAt: widget.address?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );

    widget.onSave(address);
  }
}
