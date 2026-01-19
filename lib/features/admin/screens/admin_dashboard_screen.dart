import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../widgets/common/app_navbar.dart';
import '../../../widgets/common/loading_widget.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../routes/app_routes.dart';
import '../widgets/stat_card.dart';
import '../widgets/quick_actions.dart';
import '../widgets/recent_orders_widget.dart';
import '../widgets/revenue_chart_widget.dart';

/// Admin Dashboard Screen
/// 
/// Trang quản trị với các tính năng:
/// - Overview statistics (tổng đơn hàng, doanh thu, sản phẩm)
/// - Charts/Statistics
/// - Quick actions
/// - Recent orders
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  bool _isLoading = true;
  Map<String, dynamic> _statistics = {};

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  /// Load statistics (mock data cho development)
  Future<void> _loadStatistics() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // TODO: Khi có API thật, thay thế bằng API call
      // final authProvider = Provider.of<AuthProvider>(context, listen: false);
      // final apiService = Provider.of<ApiService>(context, listen: false);
      // final response = await apiService.get(
      //   '/admin/dashboard/statistics',
      //   token: authProvider.token,
      // );
      // _statistics = response['data'] ?? response;

      // Mock data
      await Future.delayed(const Duration(seconds: 1));
      _statistics = {
        'total_orders': 1250,
        'total_revenue': 125000000,
        'total_products': 450,
        'total_users': 3200,
        'pending_orders': 45,
        'today_orders': 23,
        'today_revenue': 4500000,
        'month_revenue': 125000000,
        'growth_rate': 12.5, // %
      };
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi tải thống kê: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentRoute = ModalRoute.of(context)?.settings.name;
    final authProvider = Provider.of<AuthProvider>(context);

    // Kiểm tra đăng nhập và quyền admin
    if (!authProvider.isAuthenticated || authProvider.user == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushReplacementNamed(AppRoutes.login);
      });
      return Scaffold(
        appBar: AppNavBar(currentRoute: currentRoute),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (!authProvider.user!.isAdmin) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushReplacementNamed(AppRoutes.home);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Bạn không có quyền truy cập trang quản trị'),
            backgroundColor: Colors.red,
          ),
        );
      });
      return Scaffold(
        appBar: AppNavBar(currentRoute: currentRoute),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppNavBar(currentRoute: currentRoute),
      drawer: AppDrawer(currentRoute: currentRoute),
      body: _isLoading
          ? const Center(child: LoadingWidget())
          : RefreshIndicator(
              onRefresh: _loadStatistics,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppConstants.defaultPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Bảng điều khiển',
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.refresh),
                          onPressed: _loadStatistics,
                          tooltip: 'Làm mới',
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    // Statistics Cards
                    _buildStatisticsCards(),
                    const SizedBox(height: 24),
                    // Quick Actions
                    const QuickActionsWidget(),
                    const SizedBox(height: 24),
                    // Charts and Recent Orders Row
                    LayoutBuilder(
                      builder: (context, constraints) {
                        if (constraints.maxWidth > 1000) {
                          // Desktop: Side by side
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 2,
                                child: RevenueChartWidget(
                                  statistics: _statistics,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                flex: 1,
                                child: RecentOrdersWidget(),
                              ),
                            ],
                          );
                        } else {
                          // Mobile: Stacked
                          return Column(
                            children: [
                              RevenueChartWidget(statistics: _statistics),
                              const SizedBox(height: 16),
                              RecentOrdersWidget(),
                            ],
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildStatisticsCards() {
    final currencyFormat = NumberFormat.currency(
      locale: AppConstants.currencyLocale,
      symbol: AppConstants.currencySymbol,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;
        final crossAxisCount = isMobile ? 2 : 4;
        final childAspectRatio = isMobile ? 1.5 : 1.2;

        return GridView.count(
          crossAxisCount: crossAxisCount,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: childAspectRatio,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            StatCard(
              title: 'Tổng đơn hàng',
              value: '${_statistics['total_orders'] ?? 0}',
              icon: Icons.shopping_bag,
              color: Colors.blue,
              subtitle: '${_statistics['pending_orders'] ?? 0} đang chờ',
            ),
            StatCard(
              title: 'Tổng doanh thu',
              value: currencyFormat.format(
                (_statistics['total_revenue'] ?? 0).toDouble(),
              ),
              icon: Icons.attach_money,
              color: Colors.green,
              subtitle: 'Tháng này: ${currencyFormat.format((_statistics['month_revenue'] ?? 0).toDouble())}',
            ),
            StatCard(
              title: 'Tổng sản phẩm',
              value: '${_statistics['total_products'] ?? 0}',
              icon: Icons.inventory,
              color: Colors.orange,
              subtitle: 'Đang hoạt động',
            ),
            StatCard(
              title: 'Tổng người dùng',
              value: '${_statistics['total_users'] ?? 0}',
              icon: Icons.people,
              color: Colors.purple,
              subtitle: 'Người dùng đã đăng ký',
            ),
          ],
        );
      },
    );
  }
}
