import 'package:flutter/material.dart';
import '../../../widgets/common/empty_state_widget.dart';
import '../../../core/constants/app_constants.dart';
import '../../../models/models.dart';
import 'address_form_dialog.dart';

/// Addresses Section
/// 
/// Quản lý địa chỉ giao hàng:
/// - Danh sách địa chỉ
/// - Thêm địa chỉ mới
/// - Sửa địa chỉ
/// - Xóa địa chỉ
/// - Đặt địa chỉ mặc định
class AddressesSection extends StatefulWidget {
  final User user;

  const AddressesSection({
    super.key,
    required this.user,
  });

  @override
  State<AddressesSection> createState() => _AddressesSectionState();
}

class _AddressesSectionState extends State<AddressesSection> {
  List<Address> _addresses = [];

  @override
  void initState() {
    super.initState();
    _loadAddresses();
  }

  void _loadAddresses() {
    setState(() {
      _addresses = widget.user.addresses ?? [];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Header với button thêm địa chỉ
        Padding(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Địa chỉ giao hàng',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              ElevatedButton.icon(
                onPressed: () => _showAddAddressDialog(),
                icon: const Icon(Icons.add),
                label: const Text('Thêm địa chỉ'),
              ),
            ],
          ),
        ),
        // Danh sách địa chỉ
        Expanded(
          child: _addresses.isEmpty
              ? const EmptyStateWidget(
                  icon: Icons.location_on_outlined,
                  message: 'Chưa có địa chỉ',
                  subtitle: 'Thêm địa chỉ giao hàng để mua sắm dễ dàng hơn',
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.defaultPadding,
                  ),
                  itemCount: _addresses.length,
                  itemBuilder: (context, index) {
                    final address = _addresses[index];
                    return _buildAddressCard(address);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildAddressCard(Address address) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header với tên và default badge
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Text(
                        address.fullName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      if (address.isDefault) ...[
                        const SizedBox(width: 8),
                        Chip(
                          label: const Text(
                            'Mặc định',
                            style: TextStyle(fontSize: 12),
                          ),
                          backgroundColor: Colors.green.withValues(alpha: 0.1),
                          labelStyle: const TextStyle(color: Colors.green),
                          padding: EdgeInsets.zero,
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                        ),
                      ],
                    ],
                  ),
                ),
                // Actions menu
                PopupMenuButton(
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      child: const Row(
                        children: [
                          Icon(Icons.edit, size: 20),
                          SizedBox(width: 8),
                          Text('Sửa'),
                        ],
                      ),
                      onTap: () {
                        Future.delayed(
                          const Duration(milliseconds: 100),
                          () => _showEditAddressDialog(address),
                        );
                      },
                    ),
                    if (!address.isDefault)
                      PopupMenuItem(
                        child: const Row(
                          children: [
                            Icon(Icons.star, size: 20),
                            SizedBox(width: 8),
                            Text('Đặt làm mặc định'),
                          ],
                        ),
                        onTap: () {
                          Future.delayed(
                            const Duration(milliseconds: 100),
                            () => _setDefaultAddress(address),
                          );
                        },
                      ),
                    PopupMenuItem(
                      child: const Row(
                        children: [
                          Icon(Icons.delete, size: 20, color: Colors.red),
                          SizedBox(width: 8),
                          Text(
                            'Xóa',
                            style: TextStyle(color: Colors.red),
                          ),
                        ],
                      ),
                      onTap: () {
                        Future.delayed(
                          const Duration(milliseconds: 100),
                          () => _deleteAddress(address),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Phone
            Row(
              children: [
                const Icon(Icons.phone, size: 16),
                const SizedBox(width: 8),
                Text(address.phone),
              ],
            ),
            const SizedBox(height: 8),
            // Address
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.location_on, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(address.fullAddress),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showAddAddressDialog() {
    showDialog(
      context: context,
      builder: (context) => AddressFormDialog(
        onSave: (address) {
          // TODO: Call API to save address
          setState(() {
            _addresses.add(address);
          });
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Thêm địa chỉ thành công'),
              backgroundColor: Colors.green,
            ),
          );
        },
      ),
    );
  }

  void _showEditAddressDialog(Address address) {
    showDialog(
      context: context,
      builder: (context) => AddressFormDialog(
        address: address,
        onSave: (updatedAddress) {
          // TODO: Call API to update address
          setState(() {
            final index = _addresses.indexWhere((a) => a.id == address.id);
            if (index != -1) {
              _addresses[index] = updatedAddress;
            }
          });
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Cập nhật địa chỉ thành công'),
              backgroundColor: Colors.green,
            ),
          );
        },
      ),
    );
  }

  void _setDefaultAddress(Address address) {
    // TODO: Call API to set default address
    setState(() {
      _addresses = _addresses.map((a) {
        return a.copyWith(isDefault: a.id == address.id);
      }).toList();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Đã đặt làm địa chỉ mặc định'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _deleteAddress(Address address) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa địa chỉ'),
        content: const Text('Bạn có chắc chắn muốn xóa địa chỉ này?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              // TODO: Call API to delete address
              setState(() {
                _addresses.removeWhere((a) => a.id == address.id);
              });
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Xóa địa chỉ thành công'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }
}
