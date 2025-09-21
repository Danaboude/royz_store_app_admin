import 'package:flutter/material.dart';
import '../services/delivery_service.dart';
import '../widgets/draweradmin.dart';
import '../theme/app_theme.dart';
import '../viewmodels/dashboard_viewmodel.dart'; // For trWarn function

class OrderTrackingView extends StatefulWidget {
  @override
  _OrderTrackingViewState createState() => _OrderTrackingViewState();
}

class _OrderTrackingViewState extends State<OrderTrackingView> {
  final TextEditingController _orderIdController = TextEditingController();
  Map<String, dynamic>? _trackingData;
  bool _loading = false;
  String _error = '';

  @override
  void dispose() {
    _orderIdController.dispose();
    super.dispose();
  }

  Future<void> _fetchTracking() async {
    final orderId = int.tryParse(_orderIdController.text.trim());
    if (orderId == null) {
      setState(() {
        _error = trWarn('delivery.pleaseEnterValidOrderId');
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = '';
      _trackingData = null;
    });

    try {
      final data = await DeliveryService.getOrderTracking(orderId);
      setState(() {
        _trackingData = data;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  String _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return '#fef3c7';
      case 'processing':
        return '#dbeafe';
      case 'assigned':
        return '#e9d5ff';
      case 'picked_up':
        return '#fed7aa';
      case 'in_transit':
        return '#c7d2fe';
      case 'delivered':
        return '#dcfce7';
      case 'cancelled':
        return '#fee2e2';
      case 'returned':
        return '#f3f4f6';
      default:
        return '#f3f4f6';
    }
  }

  String _getStatusTextColor(String status) {
    switch (status) {
      case 'pending':
        return '#92400e';
      case 'processing':
        return '#1e40af';
      case 'assigned':
        return '#7c3aed';
      case 'picked_up':
        return '#ea580c';
      case 'in_transit':
        return '#4338ca';
      case 'delivered':
        return '#166534';
      case 'cancelled':
        return '#991b1b';
      case 'returned':
        return '#374151';
      default:
        return '#374151';
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'pending':
        return Icons.schedule;
      case 'processing':
        return Icons.inventory;
      case 'assigned':
        return Icons.person;
      case 'picked_up':
        return Icons.local_shipping;
      case 'in_transit':
        return Icons.navigation;
      case 'delivered':
        return Icons.check_circle;
      case 'cancelled':
        return Icons.cancel;
      case 'returned':
        return Icons.undo;
      default:
        return Icons.schedule;
    }
  }

  String _formatCurrency(dynamic amount) {
    if (amount == null) return '0.00 ${trWarn('delivery.currency')}';
    final numAmount = double.tryParse(amount.toString()) ?? 0.0;
    return '${numAmount.toStringAsFixed(2)} ${trWarn('delivery.currency')}';
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return 'N/A';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return trWarn('delivery.invalidDate');
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isMobile = size.width < 600;
    final isTablet = size.width >= 600 && size.width < 1200;
    final isDesktop = size.width >= 1200;
    
    // Responsive padding and spacing
    final horizontalPadding = isMobile ? 16.0 : isTablet ? 24.0 : 32.0;
    final cardPadding = isMobile ? 16.0 : isTablet ? 20.0 : 24.0;
    final spacing = isMobile ? 12.0 : isTablet ? 16.0 : 20.0;
    
    // Responsive font sizes
    final titleFontSize = isMobile ? 20.0 : isTablet ? 22.0 : 24.0;
    final subtitleFontSize = isMobile ? 14.0 : isTablet ? 16.0 : 18.0;
    final bodyFontSize = isMobile ? 12.0 : isTablet ? 14.0 : 16.0;
    final smallFontSize = isMobile ? 10.0 : isTablet ? 12.0 : 14.0;

    return Scaffold(
      drawer: AdminDrawer(),
      appBar: AppBar(
        title: Text(
          trWarn('delivery.tracking'),
          style: TextStyle(fontSize: titleFontSize * 0.8),
        ),
        backgroundColor: AppTheme.whiteColor,
        foregroundColor: AppTheme.primaryColor,
        elevation: 1,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          if (_orderIdController.text.isNotEmpty) {
            await _fetchTracking();
          }
        },
        child: SingleChildScrollView(
          padding: EdgeInsets.all(horizontalPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search Section
              Card(
                elevation: 2,
                color: AppTheme.whiteColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: EdgeInsets.all(cardPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        trWarn('delivery.tracking'),
                        style: TextStyle(
                          fontSize: titleFontSize,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.darkColor,
                        ),
                      ),
                      SizedBox(height: spacing * 0.5),
                      Text(
                        trWarn('delivery.enterOrderIdToView'),
                        style: TextStyle(
                          color: AppTheme.darkColor.withOpacity(0.7),
                          fontSize: bodyFontSize,
                        ),
                      ),
                      SizedBox(height: spacing),
                      isMobile
                          ? Column(
                              children: [
                                TextField(
                                  controller: _orderIdController,
                                  keyboardType: TextInputType.number,
                                  decoration: InputDecoration(
                                    labelText: trWarn('delivery.orderId'),
                                    hintText: trWarn('delivery.enterOrderId'),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    prefixIcon: Icon(Icons.search, color: AppTheme.primaryColor),
                                  ),
                                  onSubmitted: (_) => _fetchTracking(),
                                ),
                                SizedBox(height: spacing),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                    onPressed: _loading ? null : _fetchTracking,
                                    icon: _loading
                                        ? SizedBox(
                                            width: 18,
                                            height: 18,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: AppTheme.whiteColor,
                                            ),
                                          )
                                        : Icon(Icons.track_changes, color: AppTheme.whiteColor),
                                    label: Text(
                                      _loading
                                          ? trWarn('delivery.loading')
                                          : trWarn('delivery.trackOrderButton'),
                                      style: TextStyle(
                                        color: AppTheme.whiteColor,
                                        fontSize: bodyFontSize,
                                      ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppTheme.primaryColor,
                                      foregroundColor: AppTheme.whiteColor,
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 20,
                                        vertical: 12,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _orderIdController,
                                    keyboardType: TextInputType.number,
                                                                      decoration: InputDecoration(
                                    labelText: trWarn('delivery.orderId'),
                                    hintText: trWarn('delivery.enterOrderId'),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      prefixIcon: Icon(Icons.search, color: AppTheme.primaryColor),
                                    ),
                                    onSubmitted: (_) => _fetchTracking(),
                                  ),
                                ),
                                SizedBox(width: spacing),
                                ElevatedButton.icon(
                                  onPressed: _loading ? null : _fetchTracking,
                                  icon: _loading
                                      ? SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: AppTheme.whiteColor,
                                          ),
                                        )
                                      : Icon(Icons.track_changes, color: AppTheme.whiteColor),
                                                                      label: Text(
                                      _loading
                                          ? trWarn('delivery.loading')
                                          : trWarn('delivery.trackOrderButton'),
                                    style: TextStyle(
                                      color: AppTheme.whiteColor,
                                      fontSize: bodyFontSize,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppTheme.primaryColor,
                                    foregroundColor: AppTheme.whiteColor,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 20,
                                      vertical: 12,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: spacing),

              // Error Display
              if (_error.isNotEmpty)
                Card(
                  color: AppTheme.errorColor.withOpacity(0.1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(cardPadding),
                    child: Row(
                      children: [
                        Icon(Icons.error_outline, color: AppTheme.errorColor),
                        SizedBox(width: spacing),
                        Expanded(
                          child: Text(
                            _error,
                            style: TextStyle(
                              color: AppTheme.errorColor,
                              fontWeight: FontWeight.w500,
                              fontSize: bodyFontSize,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // Loading Indicator
              if (_loading)
                Card(
                  color: AppTheme.whiteColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(cardPadding * 2),
                    child: Center(child: CircularProgressIndicator(color: AppTheme.primaryColor)),
                  ),
                ),

              // Tracking Data Display
              if (_trackingData != null && !_loading)
                Column(
                  children: [
                    // Order Summary Card
                    Card(
                      elevation: 3,
                      color: AppTheme.whiteColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          gradient: LinearGradient(
                            colors: [AppTheme.primaryColor, AppTheme.primaryColor.withOpacity(0.8)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(cardPadding),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              isMobile
                                  ? Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.shopping_bag,
                                              color: AppTheme.whiteColor,
                                              size: 24,
                                            ),
                                            SizedBox(width: spacing),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    'Order #${_trackingData!['order']?['order_id'] ?? ''}',
                                                    style: TextStyle(
                                                      color: AppTheme.whiteColor,
                                                      fontSize: titleFontSize,
                                                      fontWeight: FontWeight.bold,
                                                    ),
                                                  ),
                                                  Text(
                                                    'Placed on ${_formatDate(_trackingData!['order']?['placed_at'])}',
                                                    style: TextStyle(
                                                      color: AppTheme.whiteColor.withOpacity(0.8),
                                                      fontSize: smallFontSize,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: spacing),
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppTheme.whiteColor.withOpacity(0.2),
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                _getStatusIcon(
                                                  _trackingData!['order']?['status'] ?? 'pending',
                                                ),
                                                color: AppTheme.whiteColor,
                                                size: 16,
                                              ),
                                              SizedBox(width: 6),
                                              Flexible(
                                                child: Text(
                                                  (_trackingData!['order']?['status'] ?? 'pending')
                                                      .toString()
                                                      .toUpperCase()
                                                      .replaceAll('_', ' '),
                                                  style: TextStyle(
                                                    color: AppTheme.whiteColor,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: smallFontSize,
                                                  ),
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    )
                                  : Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.shopping_bag,
                                              color: AppTheme.whiteColor,
                                              size: 24,
                                            ),
                                            SizedBox(width: spacing),
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Order #${_trackingData!['order']?['order_id'] ?? ''}',
                                                  style: TextStyle(
                                                    color: AppTheme.whiteColor,
                                                    fontSize: titleFontSize,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                Text(
                                                  'Placed on ${_formatDate(_trackingData!['order']?['placed_at'])}',
                                                  style: TextStyle(
                                                    color: AppTheme.whiteColor.withOpacity(0.8),
                                                    fontSize: smallFontSize,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppTheme.whiteColor.withOpacity(0.2),
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                _getStatusIcon(
                                                  _trackingData!['order']?['status'] ?? 'pending',
                                                ),
                                                color: AppTheme.whiteColor,
                                                size: 16,
                                              ),
                                              SizedBox(width: 6),
                                              Text(
                                                (_trackingData!['order']?['status'] ?? 'pending')
                                                    .toString()
                                                    .toUpperCase()
                                                    .replaceAll('_', ' '),
                                                style: TextStyle(
                                                  color: AppTheme.whiteColor,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: smallFontSize,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                              SizedBox(height: spacing),
                              isMobile
                                  ? Column(
                                      children: [
                                        _buildSummaryItem(
                                          Icons.attach_money,
                                          trWarn('delivery.totalAmount'),
                                          _formatCurrency(_trackingData!['order']?['total'] ?? 0),
                                          AppTheme.successColor.withOpacity(0.2),
                                          bodyFontSize,
                                          smallFontSize,
                                        ),
                                        SizedBox(height: spacing * 0.5),
                                        _buildSummaryItem(
                                          Icons.shopping_cart,
                                          trWarn('delivery.items'),
                                          '${_trackingData!['summary']?['total_items'] ?? 0}',
                                          AppTheme.infoColor.withOpacity(0.2),
                                          bodyFontSize,
                                          smallFontSize,
                                        ),
                                        SizedBox(height: spacing * 0.5),
                                        _buildSummaryItem(
                                          Icons.update,
                                          trWarn('delivery.updates'),
                                          '${_trackingData!['summary']?['tracking_count'] ?? 0}',
                                          AppTheme.warningColor.withOpacity(0.2),
                                          bodyFontSize,
                                          smallFontSize,
                                        ),
                                      ],
                                    )
                                  : Row(
                                      children: [
                                        Expanded(
                                          child: _buildSummaryItem(
                                            Icons.attach_money,
                                            trWarn('delivery.totalAmount'),
                                            _formatCurrency(_trackingData!['order']?['total'] ?? 0),
                                            AppTheme.successColor.withOpacity(0.2),
                                            bodyFontSize,
                                            smallFontSize,
                                          ),
                                        ),
                                        Expanded(
                                          child: _buildSummaryItem(
                                            Icons.shopping_cart,
                                            trWarn('delivery.items'),
                                            '${_trackingData!['summary']?['total_items'] ?? 0}',
                                            AppTheme.infoColor.withOpacity(0.2),
                                            bodyFontSize,
                                            smallFontSize,
                                          ),
                                        ),
                                        Expanded(
                                          child: _buildSummaryItem(
                                            Icons.update,
                                            trWarn('delivery.updates'),
                                            '${_trackingData!['summary']?['tracking_count'] ?? 0}',
                                            AppTheme.warningColor.withOpacity(0.2),
                                            bodyFontSize,
                                            smallFontSize,
                                          ),
                                        ),
                                      ],
                                    ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: spacing),

                    // Customer and Delivery Information
                    isMobile
                        ? Column(
                            children: [
                              _buildInfoCard(
                                Icons.person,
                                trWarn('delivery.customerInformation') ?? 'Customer Information',
                                [
                                  _buildInfoRow(
                                    Icons.person,
                                    trWarn('delivery.name'),
                                    _trackingData!['customer']?['name'] ?? 'N/A',
                                    bodyFontSize,
                                    smallFontSize,
                                  ),
                                  _buildInfoRow(
                                    Icons.email,
                                    trWarn('delivery.email'),
                                    _trackingData!['customer']?['email'] ?? 'N/A',
                                    bodyFontSize,
                                    smallFontSize,
                                  ),
                                  _buildInfoRow(
                                    Icons.phone,
                                    trWarn('delivery.phone'),
                                    _trackingData!['customer']?['phone'] ?? 'N/A',
                                    bodyFontSize,
                                    smallFontSize,
                                  ),
                                ],
                                AppTheme.infoColor,
                                cardPadding,
                                subtitleFontSize,
                              ),
                              SizedBox(height: spacing),
                              _buildInfoCard(
                                Icons.location_on,
                                trWarn('delivery.deliveryInformation') ?? 'Delivery Information',
                                [
                                  _buildInfoRow(
                                    Icons.location_on,
                                    trWarn('delivery.address'),
                                    _trackingData!['delivery']?['address'] ?? 'N/A',
                                    bodyFontSize,
                                    smallFontSize,
                                  ),
                                  _buildInfoRow(
                                    Icons.phone,
                                    trWarn('delivery.phone'),
                                    _trackingData!['delivery']?['phone'] ?? 'N/A',
                                    bodyFontSize,
                                    smallFontSize,
                                  ),
                                  _buildInfoRow(
                                    Icons.navigation,
                                    trWarn('delivery.zone'),
                                    _trackingData!['delivery']?['zone'] ?? 'N/A',
                                    bodyFontSize,
                                    smallFontSize,
                                  ),
                                  _buildInfoRow(
                                    Icons.attach_money,
                                    trWarn('delivery.deliveryFee'),
                                    _formatCurrency(_trackingData!['delivery']?['delivery_fee'] ?? 0),
                                    bodyFontSize,
                                    smallFontSize,
                                  ),
                                ],
                                AppTheme.successColor,
                                cardPadding,
                                subtitleFontSize,
                              ),
                            ],
                          )
                        : Row(
                            children: [
                              Expanded(
                                child: _buildInfoCard(
                                  Icons.person,
                                  trWarn('delivery.customerInformation'),
                                  [
                                                                            _buildInfoRow(
                                          Icons.person,
                                          trWarn('delivery.name'),
                                          _trackingData!['customer']?['name'] ?? 'N/A',
                                      bodyFontSize,
                                      smallFontSize,
                                    ),
                                                                            _buildInfoRow(
                                          Icons.email,
                                          trWarn('delivery.email'),
                                          _trackingData!['customer']?['email'] ?? 'N/A',
                                      bodyFontSize,
                                      smallFontSize,
                                    ),
                                                                            _buildInfoRow(
                                          Icons.phone,
                                          trWarn('delivery.phone'),
                                          _trackingData!['customer']?['phone'] ?? 'N/A',
                                      bodyFontSize,
                                      smallFontSize,
                                    ),
                                  ],
                                  AppTheme.infoColor,
                                  cardPadding,
                                  subtitleFontSize,
                                ),
                              ),
                              SizedBox(width: spacing),
                              Expanded(
                                child: _buildInfoCard(
                                  Icons.location_on,
                                  trWarn('delivery.deliveryInformation'),
                                  [
                                    _buildInfoRow(
                                      Icons.location_on,
                                      trWarn('delivery.address'),
                                      _trackingData!['delivery']?['address'] ?? 'N/A',
                                      bodyFontSize,
                                      smallFontSize,
                                    ),
                                    _buildInfoRow(
                                      Icons.phone,
                                      trWarn('delivery.phone'),
                                      _trackingData!['delivery']?['phone'] ?? 'N/A',
                                      bodyFontSize,
                                      smallFontSize,
                                    ),
                                    _buildInfoRow(
                                      Icons.navigation,
                                      trWarn('delivery.zone'),
                                      _trackingData!['delivery']?['zone'] ?? 'N/A',
                                      bodyFontSize,
                                      smallFontSize,
                                    ),
                                    _buildInfoRow(
                                      Icons.attach_money,
                                      trWarn('delivery.deliveryFee'),
                                      _formatCurrency(_trackingData!['delivery']?['delivery_fee'] ?? 0),
                                      bodyFontSize,
                                      smallFontSize,
                                    ),
                                  ],
                                  AppTheme.successColor,
                                  cardPadding,
                                  subtitleFontSize,
                                ),
                              ),
                            ],
                          ),

                    SizedBox(height: spacing),

                    // Delivery Personnel
                    if (_trackingData!['delivery_personnel'] != null)
                      Card(
                        elevation: 2,
                        color: AppTheme.whiteColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(cardPadding),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.local_shipping,
                                    color: AppTheme.primaryColor,
                                    size: 20,
                                  ),
                                  SizedBox(width: spacing * 0.5),
                                  Text(
                                    trWarn('delivery.deliveryPersonnel') ?? 'Delivery Personnel',
                                    style: TextStyle(
                                      fontSize: subtitleFontSize,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.darkColor,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: spacing),
                              isMobile
                                  ? Column(
                                      children: [
                                        _buildInfoRow(
                                          Icons.person,
                                          trWarn('delivery.name'),
                                          _trackingData!['delivery_personnel']?['name'] ?? 'N/A',
                                          bodyFontSize,
                                          smallFontSize,
                                        ),
                                        SizedBox(height: spacing * 0.5),
                                        _buildInfoRow(
                                          Icons.phone,
                                          trWarn('delivery.phone'),
                                          _trackingData!['delivery_personnel']?['phone'] ?? 'N/A',
                                          bodyFontSize,
                                          smallFontSize,
                                        ),
                                        SizedBox(height: spacing * 0.5),
                                        _buildInfoRow(
                                          Icons.local_shipping,
                                          trWarn('delivery.vehicleType'),
                                          _trackingData!['delivery_personnel']?['vehicle_type'] ?? 'N/A',
                                          bodyFontSize,
                                          smallFontSize,
                                        ),
                                        SizedBox(height: spacing * 0.5),
                                        _buildInfoRow(
                                          Icons.navigation,
                                          trWarn('delivery.vehicleNumber'),
                                          _trackingData!['delivery_personnel']?['vehicle_number'] ?? 'N/A',
                                          bodyFontSize,
                                          smallFontSize,
                                        ),
                                      ],
                                    )
                                  : Row(
                                      children: [
                                        Expanded(
                                          child: _buildInfoRow(
                                            Icons.person,
                                            trWarn('delivery.name'),
                                            _trackingData!['delivery_personnel']?['name'] ?? 'N/A',
                                            bodyFontSize,
                                            smallFontSize,
                                          ),
                                        ),
                                        Expanded(
                                          child: _buildInfoRow(
                                            Icons.phone,
                                            trWarn('delivery.phone'),
                                            _trackingData!['delivery_personnel']?['phone'] ?? 'N/A',
                                            bodyFontSize,
                                            smallFontSize,
                                          ),
                                        ),
                                        Expanded(
                                          child: _buildInfoRow(
                                            Icons.local_shipping,
                                            trWarn('delivery.vehicleType'),
                                            _trackingData!['delivery_personnel']?['vehicle_type'] ?? 'N/A',
                                            bodyFontSize,
                                            smallFontSize,
                                          ),
                                        ),
                                        Expanded(
                                          child: _buildInfoRow(
                                            Icons.navigation,
                                            trWarn('delivery.vehicleNumber'),
                                            _trackingData!['delivery_personnel']?['vehicle_number'] ?? 'N/A',
                                            bodyFontSize,
                                            smallFontSize,
                                          ),
                                        ),
                                      ],
                                    ),
                            ],
                          ),
                        ),
                      ),

                    SizedBox(height: spacing),

                    // Order Items
                    Card(
                      elevation: 2,
                      color: AppTheme.whiteColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: EdgeInsets.all(cardPadding),
                            decoration: BoxDecoration(
                              color: AppTheme.darkColor.withOpacity(0.05),
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(12),
                                topRight: Radius.circular(12),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.shopping_bag,
                                  color: AppTheme.darkColor.withOpacity(0.7),
                                  size: 20,
                                ),
                                SizedBox(width: spacing * 0.5),
                                Text(
                                  trWarn('delivery.orderItems'),
                                  style: TextStyle(
                                    fontSize: subtitleFontSize,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.darkColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: (_trackingData!['items'] as List?)?.length ?? 0,
                            itemBuilder: (context, index) {
                              final item = _trackingData!['items'][index];
                              return ListTile(
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: cardPadding,
                                  vertical: spacing * 0.5,
                                ),
                                leading: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    width: 50,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      color: AppTheme.darkColor.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: item['product_image'] != null && item['product_image'].toString().isNotEmpty
                                        ? ClipRRect(
                                            borderRadius: BorderRadius.circular(8),
                                            child: Image.network(
                                              item['product_image'],
                                              width: 50,
                                              height: 50,
                                              fit: BoxFit.cover,
                                              errorBuilder: (context, error, stackTrace) => Container(
                                                width: 50,
                                                height: 50,
                                                color: AppTheme.darkColor.withOpacity(0.1),
                                                child: Icon(
                                                  Icons.image,
                                                  color: AppTheme.darkColor.withOpacity(0.5),
                                                ),
                                              ),
                                            ),
                                          )
                                        : Icon(
                                            Icons.image,
                                            color: AppTheme.darkColor.withOpacity(0.5),
                                          ),
                                  ),
                                ),
                                title: Text(
                                  item['product_name'] ?? trWarn('delivery.unknownProduct'),
                                  style: TextStyle(
                                    fontWeight: FontWeight.w500,
                                    color: AppTheme.darkColor,
                                    fontSize: bodyFontSize,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                subtitle: Text(
                                  '${trWarn('delivery.categoryLabel')}: ${item['category_name'] ?? 'N/A'}',
                                  style: TextStyle(
                                    color: AppTheme.darkColor.withOpacity(0.7),
                                    fontSize: smallFontSize,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                trailing: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '${trWarn('delivery.qty')}: ${item['qty'] ?? 0}',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w500,
                                        color: AppTheme.darkColor,
                                        fontSize: smallFontSize,
                                      ),
                                    ),
                                    Text(
                                      _formatCurrency(item['total_price'] ?? 0),
                                      style: TextStyle(
                                        color: AppTheme.successColor,
                                        fontWeight: FontWeight.bold,
                                        fontSize: bodyFontSize,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: spacing),

                    // Tracking Timeline
                    Card(
                      elevation: 2,
                      color: AppTheme.whiteColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(cardPadding),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.timeline,
                                  color: AppTheme.infoColor,
                                  size: 20,
                                ),
                                SizedBox(width: spacing * 0.5),
                                Text(
                                  trWarn('delivery.deliveryTimelineTitle'),
                                  style: TextStyle(
                                    fontSize: subtitleFontSize,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.darkColor,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: spacing),
                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: (_trackingData!['tracking'] as List?)?.length ?? 0,
                              itemBuilder: (context, index) {
                                final track = _trackingData!['tracking'][index];
                                final isLast = index == (_trackingData!['tracking'] as List).length - 1;

                                return Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Column(
                                      children: [
                                        Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            color: Color(
                                              int.parse(
                                                _getStatusColor(track['status'] ?? 'pending')
                                                    .replaceAll('#', '0xFF'),
                                              ),
                                            ),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Icon(
                                            _getStatusIcon(track['status'] ?? 'pending'),
                                            color: Color(
                                              int.parse(
                                                _getStatusTextColor(track['status'] ?? 'pending')
                                                    .replaceAll('#', '0xFF'),
                                              ),
                                            ),
                                            size: 20,
                                          ),
                                        ),
                                        if (!isLast)
                                          Container(
                                            width: 2,
                                            height: 40,
                                            color: AppTheme.darkColor.withOpacity(0.3),
                                            margin: EdgeInsets.symmetric(vertical: 4),
                                          ),
                                      ],
                                    ),
                                    SizedBox(width: spacing),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  (track['status'] ?? 'pending')
                                                      .toString()
                                                      .toUpperCase()
                                                      .replaceAll('_', ' '),
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: bodyFontSize,
                                                    color: AppTheme.darkColor,
                                                  ),
                                                  maxLines: 2,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                              Text(
                                                _formatDate(track['timestamp']),
                                                style: TextStyle(
                                                  color: AppTheme.darkColor.withOpacity(0.7),
                                                  fontSize: smallFontSize,
                                                ),
                                              ),
                                            ],
                                          ),
                                          if (track['notes'] != null && track['notes'].toString().isNotEmpty)
                                            Padding(
                                              padding: EdgeInsets.only(top: 4),
                                              child: Text(
                                                '${trWarn('delivery.notes')}: ${track['notes']}',
                                                style: TextStyle(
                                                  color: AppTheme.darkColor.withOpacity(0.8),
                                                  fontSize: smallFontSize,
                                                ),
                                                maxLines: 3,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          if (track['delivery_person_name'] != null)
                                            Padding(
                                              padding: EdgeInsets.only(top: 4),
                                              child: Wrap(
                                                spacing: spacing * 0.5,
                                                runSpacing: spacing * 0.25,
                                                children: [
                                                  Row(
                                                    mainAxisSize: MainAxisSize.min,
                                                    children: [
                                                      Icon(
                                                        Icons.person,
                                                        size: 14,
                                                        color: AppTheme.darkColor.withOpacity(0.7),
                                                      ),
                                                      SizedBox(width: 4),
                                                                                                              Flexible(
                                                          child: Text(
                                                            '${trWarn('delivery.deliveryPersonName')}: ${track['delivery_person_name']}',
                                                          style: TextStyle(
                                                            color: AppTheme.darkColor.withOpacity(0.7),
                                                            fontSize: smallFontSize,
                                                          ),
                                                          overflow: TextOverflow.ellipsis,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  if (track['vehicle_type'] != null)
                                                    Row(
                                                      mainAxisSize: MainAxisSize.min,
                                                      children: [
                                                        Icon(
                                                          Icons.local_shipping,
                                                          size: 14,
                                                          color: AppTheme.darkColor.withOpacity(0.7),
                                                        ),
                                                        SizedBox(width: 4),
                                                        Flexible(
                                                          child: Text(
                                                            '${track['vehicle_type']} (${track['vehicle_number'] ?? ''})',
                                                            style: TextStyle(
                                                              color: AppTheme.darkColor.withOpacity(0.7),
                                                              fontSize: smallFontSize,
                                                            ),
                                                            overflow: TextOverflow.ellipsis,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                ],
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: spacing),

                    // Payment Information
                    if (_trackingData!['payment'] != null)
                      Card(
                        elevation: 2,
                        color: AppTheme.whiteColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(cardPadding),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.payment,
                                    color: AppTheme.successColor,
                                    size: 20,
                                  ),
                                  SizedBox(width: spacing * 0.5),
                                                                  Text(
                                  trWarn('delivery.paymentInformation'),
                                    style: TextStyle(
                                      fontSize: subtitleFontSize,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.darkColor,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: spacing),
                              isMobile
                                  ? Column(
                                      children: [
                                        _buildInfoRow(
                                          Icons.payment,
                                          trWarn('delivery.method'),
                                          (_trackingData!['payment']?['method'] ?? 'N/A')
                                              .toString()
                                              .toUpperCase(),
                                          bodyFontSize,
                                          smallFontSize,
                                        ),
                                        SizedBox(height: spacing * 0.5),
                                        _buildInfoRow(
                                          Icons.attach_money,
                                          trWarn('delivery.amount'),
                                          _formatCurrency(_trackingData!['payment']?['amount'] ?? 0),
                                          bodyFontSize,
                                          smallFontSize,
                                        ),
                                        SizedBox(height: spacing * 0.5),
                                        _buildInfoRow(
                                          Icons.info,
                                          trWarn('delivery.status'),
                                          (_trackingData!['payment']?['status'] ?? 'N/A')
                                              .toString()
                                              .toUpperCase(),
                                          bodyFontSize,
                                          smallFontSize,
                                        ),
                                        if (_trackingData!['payment']?['transaction_id'] != null) ...[
                                          SizedBox(height: spacing * 0.5),
                                          _buildInfoRow(
                                            Icons.receipt,
                                            trWarn('delivery.transactionId'),
                                            _trackingData!['payment']?['transaction_id'] ?? 'N/A',
                                            bodyFontSize,
                                            smallFontSize,
                                          ),
                                        ],
                                      ],
                                    )
                                  : Row(
                                      children: [
                                        Expanded(
                                          child: _buildInfoRow(
                                            Icons.payment,
                                            trWarn('delivery.method'),
                                            (_trackingData!['payment']?['method'] ?? 'N/A')
                                                .toString()
                                                .toUpperCase(),
                                            bodyFontSize,
                                            smallFontSize,
                                          ),
                                        ),
                                        Expanded(
                                          child: _buildInfoRow(
                                            Icons.attach_money,
                                            trWarn('delivery.amount'),
                                            _formatCurrency(_trackingData!['payment']?['amount'] ?? 0),
                                            bodyFontSize,
                                            smallFontSize,
                                          ),
                                        ),
                                        Expanded(
                                          child: _buildInfoRow(
                                            Icons.info,
                                            trWarn('delivery.status'),
                                            (_trackingData!['payment']?['status'] ?? 'N/A')
                                                .toString()
                                                .toUpperCase(),
                                            bodyFontSize,
                                            smallFontSize,
                                          ),
                                        ),
                                        if (_trackingData!['payment']?['transaction_id'] != null)
                                          Expanded(
                                            child: _buildInfoRow(
                                              Icons.receipt,
                                              trWarn('delivery.transactionId'),
                                              _trackingData!['payment']?['transaction_id'] ?? 'N/A',
                                              bodyFontSize,
                                              smallFontSize,
                                            ),
                                          ),
                                      ],
                                    ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),

              // Empty State
              if (!_loading && _trackingData == null && _error.isEmpty)
                Card(
                  elevation: 2,
                  color: AppTheme.whiteColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(cardPadding * 2),
                    child: Column(
                      children: [
                        Icon(
                          Icons.shopping_bag,
                          size: 64,
                          color: AppTheme.darkColor.withOpacity(0.4),
                        ),
                        SizedBox(height: spacing),
                        Text(
                          trWarn('delivery.noTrackingInformation'),
                          style: TextStyle(
                            fontSize: subtitleFontSize,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.darkColor.withOpacity(0.7),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: spacing * 0.5),
                        Text(
                          trWarn('delivery.enterOrderIdToView'),
                          style: TextStyle(
                            color: AppTheme.darkColor.withOpacity(0.7),
                            fontSize: bodyFontSize,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryItem(
    IconData icon,
    String label,
    String value,
    Color color,
    double bodyFontSize,
    double smallFontSize,
  ) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppTheme.whiteColor, size: 20),
        ),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: AppTheme.whiteColor.withOpacity(0.8),
                  fontSize: smallFontSize,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  color: AppTheme.whiteColor,
                  fontSize: bodyFontSize,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard(
    IconData icon,
    String title,
    List<Widget> children,
    Color color,
    double cardPadding,
    double subtitleFontSize,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: subtitleFontSize,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    IconData icon,
    String label,
    String value,
    double bodyFontSize,
    double smallFontSize,
  ) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppTheme.darkColor.withOpacity(0.7)),
          SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: AppTheme.darkColor.withOpacity(0.7),
                    fontSize: smallFontSize,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: bodyFontSize,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
