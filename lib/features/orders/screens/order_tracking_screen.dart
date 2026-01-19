import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../widgets/common/app_navbar.dart';
import '../../../widgets/common/loading_widget.dart';
import '../../../widgets/common/error_widget.dart' as custom;
import '../../../models/shipment.dart';
import '../../../models/address.dart';
import '../../../services/shipping_service.dart';
import '../../../core/constants/app_constants.dart';

/// Order Tracking Screen
/// 
/// Màn hình theo dõi đơn hàng với:
/// - Timeline của hành trình vận chuyển
/// - Thông tin chi tiết shipment
/// - Tracking number và status
/// - Estimated delivery date
class OrderTrackingScreen extends StatefulWidget {
  final String trackingNumber;

  const OrderTrackingScreen({
    super.key,
    required this.trackingNumber,
  });

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  final ShippingService _shippingService = ShippingService();
  Shipment? _shipment;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadTrackingInfo();
  }

  /// Load tracking information
  Future<void> _loadTrackingInfo() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final shipment = await _shippingService.trackShipment(widget.trackingNumber);
      setState(() {
        _shipment = shipment;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Không thể tải thông tin tracking: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentRoute = ModalRoute.of(context)?.settings.name;

    return Scaffold(
      appBar: AppNavBar(currentRoute: currentRoute),
      drawer: AppDrawer(currentRoute: currentRoute),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const LoadingWidget(
        fullscreen: true,
        message: 'Đang tải thông tin tracking...',
      );
    }

    if (_errorMessage != null) {
      return custom.ErrorWidget(
        message: _errorMessage!,
        actionButton: ElevatedButton.icon(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(Icons.arrow_back),
          label: const Text('Quay lại'),
        ),
      );
    }

    if (_shipment == null) {
      return custom.ErrorWidget(
        message: 'Không tìm thấy thông tin tracking',
        actionButton: ElevatedButton.icon(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(Icons.arrow_back),
          label: const Text('Quay lại'),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadTrackingInfo,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            _buildHeader(),
            const SizedBox(height: 24),

            // Status Card
            _buildStatusCard(),
            const SizedBox(height: 24),

            // Tracking Timeline
            _buildTrackingTimeline(),
            const SizedBox(height: 24),

            // Shipment Details
            _buildShipmentDetails(),
          ],
        ),
      ),
    );
  }

  /// Build Header
  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Theo dõi đơn hàng',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
          ),
          child: Row(
            children: [
              Icon(
                Icons.qr_code,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mã vận đơn',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey[600],
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _shipment!.trackingNumber,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            fontFamily: 'monospace',
                          ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.copy),
                onPressed: () {
                  // TODO: Copy to clipboard
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Đã sao chép mã vận đơn'),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Build Status Card
  Widget _buildStatusCard() {
    final status = _shipment!.status;
    final estimatedDate = _shipment!.estimatedDeliveryDate;
    final actualDate = _shipment!.actualDeliveryDate;

    Color statusColor;
    IconData statusIcon;

    switch (status) {
      case ShipmentStatus.delivered:
        statusColor = Colors.green;
        statusIcon = Icons.check_circle;
        break;
      case ShipmentStatus.inTransit:
      case ShipmentStatus.outForDelivery:
        statusColor = Colors.blue;
        statusIcon = Icons.local_shipping;
        break;
      case ShipmentStatus.failed:
      case ShipmentStatus.returned:
        statusColor = Colors.red;
        statusIcon = Icons.error;
        break;
      case ShipmentStatus.cancelled:
        statusColor = Colors.grey;
        statusIcon = Icons.cancel;
        break;
      default:
        statusColor = Colors.orange;
        statusIcon = Icons.access_time;
    }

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
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(statusIcon, color: statusColor, size: 32),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        status.displayName,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: statusColor,
                            ),
                      ),
                      if (_shipment!.currentLocation != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          _shipment!.currentLocation!,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Colors.grey[600],
                              ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (estimatedDate != null || actualDate != null) ...[
              const Divider(height: 24),
              if (actualDate != null)
                _buildDateRow(
                  'Đã giao hàng',
                  DateFormat('dd/MM/yyyy HH:mm').format(actualDate),
                  Icons.check_circle,
                  Colors.green,
                )
              else if (estimatedDate != null)
                _buildDateRow(
                  'Dự kiến giao hàng',
                  DateFormat('dd/MM/yyyy').format(estimatedDate),
                  Icons.calendar_today,
                  Colors.blue,
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDateRow(String label, String date, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                date,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Build Tracking Timeline
  Widget _buildTrackingTimeline() {
    if (_shipment!.trackingHistory.isEmpty) {
      return Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: Text(
              'Chưa có thông tin tracking',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
          ),
        ),
      );
    }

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
            Text(
              'Hành trình vận chuyển',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            ..._buildTimelineItems(),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildTimelineItems() {
    final history = List<TrackingEvent>.from(_shipment!.trackingHistory);
    history.sort((a, b) => b.timestamp.compareTo(a.timestamp)); // Most recent first

    return List.generate(history.length, (index) {
      final event = history[index];
      final isFirst = index == 0;
      final isLast = index == history.length - 1;

      return _buildTimelineItem(event, isFirst, isLast, index < history.length - 1);
    });
  }

  Widget _buildTimelineItem(TrackingEvent event, bool isFirst, bool isLast, bool hasNext) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');
    final isActive = isFirst;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Timeline indicator
        Column(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isActive
                    ? Theme.of(context).colorScheme.primary
                    : Colors.grey[300]!,
                border: Border.all(
                  color: isActive
                      ? Theme.of(context).colorScheme.primary
                      : Colors.grey[400]!,
                  width: 2,
                ),
              ),
              child: isActive
                  ? Icon(
                      Icons.check,
                      size: 16,
                      color: Colors.white,
                    )
                  : null,
            ),
            if (hasNext)
              Container(
                width: 2,
                height: 60,
                color: Colors.grey[300],
              ),
          ],
        ),
        const SizedBox(width: 16),
        // Event details
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: hasNext ? 16 : 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.status.displayName,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                        color: isActive
                            ? Theme.of(context).colorScheme.primary
                            : Colors.grey[700],
                      ),
                ),
                if (event.location != null && event.location!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.location_on, size: 14, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          event.location!,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Colors.grey[600],
                              ),
                        ),
                      ),
                    ],
                  ),
                ],
                if (event.description != null && event.description!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    event.description!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  dateFormat.format(event.timestamp),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[500],
                        fontSize: 12,
                      ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Build Shipment Details
  Widget _buildShipmentDetails() {
    final currencyFormatter = NumberFormat.currency(
      locale: AppConstants.currencyLocale,
      symbol: AppConstants.currencySymbol,
    );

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
            Text(
              'Thông tin vận chuyển',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            _buildDetailRow('Đơn vị vận chuyển', _shipment!.provider.displayName),
            _buildDetailRow('Phí vận chuyển', currencyFormatter.format(_shipment!.fee)),
            _buildDetailRow('Trọng lượng', '${_shipment!.weight.toStringAsFixed(1)} kg'),
            if (_shipment!.dimensions != null)
              _buildDetailRow(
                'Kích thước',
                '${_shipment!.dimensions!.length} x ${_shipment!.dimensions!.width} x ${_shipment!.dimensions!.height} cm',
              ),
            const Divider(height: 24),
            Text(
              'Địa chỉ nhận hàng',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              _formatAddress(_shipment!.toAddress),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }

  String _formatAddress(Address address) {
    final parts = <String>[];
    if (address.addressLine1.isNotEmpty) parts.add(address.addressLine1);
    if (address.addressLine2 != null && address.addressLine2!.isNotEmpty) {
      parts.add(address.addressLine2!);
    }
    if (address.ward != null && address.ward!.isNotEmpty) parts.add(address.ward!);
    if (address.district != null && address.district!.isNotEmpty) {
      parts.add(address.district!);
    }
    if (address.city.isNotEmpty) parts.add(address.city);
    return parts.join(', ');
  }
}
