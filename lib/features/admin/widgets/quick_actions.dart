import 'package:flutter/material.dart';
import '../../../core/constants/app_constants.dart';
import '../../../routes/app_routes.dart';

/// Quick Actions Widget
/// 
/// Widget hiển thị các quick actions cho admin
class QuickActionsWidget extends StatelessWidget {
  const QuickActionsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Thao tác nhanh',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _buildActionButton(
                  context,
                  icon: Icons.add,
                  label: 'Thêm sản phẩm',
                  color: Colors.blue,
                  onTap: () {
                    Navigator.of(context).pushNamed(AppRoutes.adminProducts);
                    // TODO: Navigate to add product form
                  },
                ),
                _buildActionButton(
                  context,
                  icon: Icons.inventory,
                  label: 'Quản lý sản phẩm',
                  color: Colors.orange,
                  onTap: () {
                    Navigator.of(context).pushNamed(AppRoutes.adminProducts);
                  },
                ),
                _buildActionButton(
                  context,
                  icon: Icons.shopping_bag,
                  label: 'Quản lý đơn hàng',
                  color: Colors.green,
                  onTap: () {
                    Navigator.of(context).pushNamed(AppRoutes.adminOrders);
                  },
                ),
                _buildActionButton(
                  context,
                  icon: Icons.people,
                  label: 'Quản lý người dùng',
                  color: Colors.purple,
                  onTap: () {
                    Navigator.of(context).pushNamed(AppRoutes.adminUsers);
                  },
                ),
                _buildActionButton(
                  context,
                  icon: Icons.analytics,
                  label: 'Báo cáo',
                  color: Colors.teal,
                  onTap: () {
                    // TODO: Navigate to reports
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Tính năng đang được phát triển'),
                      ),
                    );
                  },
                ),
                _buildActionButton(
                  context,
                  icon: Icons.settings,
                  label: 'Cài đặt',
                  color: Colors.grey,
                  onTap: () {
                    // TODO: Navigate to settings
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Tính năng đang được phát triển'),
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
          border: Border.all(
            color: color.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
