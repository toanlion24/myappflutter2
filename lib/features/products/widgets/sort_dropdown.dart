import 'package:flutter/material.dart';

/// Sort Dropdown Widget
/// 
/// Widget dropdown để chọn cách sắp xếp sản phẩm.
/// Options:
/// - latest: Mới nhất
/// - price_asc: Giá tăng dần
/// - price_desc: Giá giảm dần
/// - name: Tên A-Z
class SortDropdown extends StatelessWidget {
  /// Sort option hiện tại
  final String currentSort;

  /// Callback khi thay đổi sort option
  final ValueChanged<String> onSortChanged;

  /// Compact mode (mặc định: false)
  final bool compact;

  const SortDropdown({
    super.key,
    required this.currentSort,
    required this.onSortChanged,
    this.compact = false,
  });

  /// Sort options
  static const Map<String, String> sortOptions = {
    'latest': 'Mới nhất',
    'price_asc': 'Giá tăng dần',
    'price_desc': 'Giá giảm dần',
    'name': 'Tên A-Z',
  };

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return PopupMenuButton<String>(
        tooltip: 'Sắp xếp',
        onSelected: onSortChanged,
        itemBuilder: (context) {
          return sortOptions.entries.map((entry) {
            return PopupMenuItem(
              value: entry.key,
              child: Row(
                children: [
                  if (currentSort == entry.key)
                    const Icon(Icons.check, size: 20, color: Colors.blue)
                  else
                    const SizedBox(width: 20),
                  const SizedBox(width: 8),
                  Text(entry.value),
                ],
              ),
            );
          }).toList();
        },
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.sort),
            const SizedBox(width: 4),
            Text(
              sortOptions[currentSort] ?? 'Sắp xếp',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      );
    }

    return DropdownButton<String>(
      value: currentSort,
      icon: const Icon(Icons.arrow_drop_down),
      underline: Container(
        height: 2,
        color: Theme.of(context).colorScheme.primary,
      ),
      onChanged: (String? newValue) {
        if (newValue != null) {
          onSortChanged(newValue);
        }
      },
      items: sortOptions.entries.map((entry) {
        return DropdownMenuItem<String>(
          value: entry.key,
          child: Text(entry.value),
        );
      }).toList(),
    );
  }
}
