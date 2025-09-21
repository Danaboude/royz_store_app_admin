import 'package:flutter/material.dart';
import '../services/admin_service.dart';
import '../widgets/draweradmin.dart';
import '../theme/app_theme.dart';

class VendorAnalyticsView extends StatefulWidget {
  @override
  State<VendorAnalyticsView> createState() => _VendorAnalyticsViewState();
}

class _VendorAnalyticsViewState extends State<VendorAnalyticsView> {
  bool _isLoading = false;
  String? _error;
  Map<String, dynamic>? _analytics;

  @override
  void initState() {
    super.initState();
    _loadAnalytics();
  }

  Future<void> _loadAnalytics() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    
    try {
      final analytics = await AdminService.getVendorAnalytics();
      setState(() {
        _analytics = analytics;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: AdminDrawer(),
      appBar: AppBar(
        title: Text('Vendor Analytics'),
        backgroundColor: AppTheme.whiteColor,
        foregroundColor: AppTheme.primaryColor,
        elevation: 1,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: AppTheme.primaryColor),
            onPressed: _loadAnalytics,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadAnalytics,
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return Center(child: CircularProgressIndicator(color: AppTheme.primaryColor));
    }
    
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error, size: 64, color: AppTheme.errorColor),
            SizedBox(height: 16),
            Text('Error: $_error', style: TextStyle(color: AppTheme.errorColor)),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadAnalytics,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: AppTheme.whiteColor,
              ),
              child: Text('Retry'),
            ),
          ],
        ),
      );
    }
    
    if (_analytics == null || _analytics!.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.analytics, size: 64, color: AppTheme.darkColor.withOpacity(0.4)),
            SizedBox(height: 16),
            Text('No analytics data available.', style: TextStyle(color: AppTheme.darkColor.withOpacity(0.7))),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadAnalytics,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: AppTheme.whiteColor,
              ),
              child: Text('Refresh'),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Summary Cards
          _buildSummaryCards(),
          SizedBox(height: 24),
          
          // Top Vendors
          _buildTopVendors(),
          SizedBox(height: 24),
          
          // Commission Analytics
          _buildCommissionAnalytics(),
          SizedBox(height: 24),
          
          // Performance Data
          _buildPerformanceData(),
        ],
      ),
    );
  }

  Widget _buildSummaryCards() {
    final vendors = _analytics!['vendors'] as List? ?? [];
    final topVendors = _analytics!['topVendors'] as List? ?? [];
    final commissionAnalytics = _analytics!['commissionAnalytics'] as List? ?? [];
    
    final totalVendors = vendors.length;
    final totalRevenue = vendors.fold<double>(0, (sum, v) => sum + _parseNumericValue(v['total_revenue']));
    final totalCommission = vendors.fold<double>(0, (sum, v) => sum + _parseNumericValue(v['total_commission']));
    final totalOrders = vendors.fold<int>(0, (sum, v) => sum + _parseIntValue(v['total_orders']));

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      childAspectRatio: 1.3,
      children: [
        _buildSummaryCard(
          'Total Vendors',
          totalVendors.toString(),
          Icons.people,
          AppTheme.primaryColor,
        ),
        _buildSummaryCard(
          'Total Revenue',
          'ل.س ${totalRevenue.toStringAsFixed(2)}',
          Icons.attach_money,
          AppTheme.successColor,
        ),
        _buildSummaryCard(
          'Total Commission',
          'ل.س ${totalCommission.toStringAsFixed(2)}',
          Icons.trending_up,
          AppTheme.infoColor,
        ),
        _buildSummaryCard(
          'Total Orders',
          totalOrders.toString(),
          Icons.shopping_cart,
          AppTheme.warningColor,
        ),
      ],
    );
  }

  Widget _buildTopVendors() {
    final topVendors = _analytics!['topVendors'] as List? ?? [];
    
    if (topVendors.isEmpty) {
      return Card(
        color: AppTheme.whiteColor,
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('No top vendors data available.', style: TextStyle(color: AppTheme.darkColor.withOpacity(0.7))),
        ),
      );
    }

    return Card(
      color: AppTheme.whiteColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Top Vendors',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkColor,
              ),
            ),
          ),
          ListView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: topVendors.length > 5 ? 5 : topVendors.length,
            itemBuilder: (context, index) {
              final vendor = topVendors[index];
              return ListTile(
                title: Text(vendor['vendor_name'] ?? 'Unknown Vendor', style: TextStyle(color: AppTheme.darkColor)),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Orders: ${vendor['total_orders'] ?? 0}', style: TextStyle(color: AppTheme.darkColor.withOpacity(0.8))),
                    Text('Revenue: ل.س ${_parseNumericValue(vendor['total_revenue']).toStringAsFixed(2)}', style: TextStyle(color: AppTheme.successColor, fontWeight: FontWeight.w500)),
                    Text('Avg Order Value: ل.س ${_parseNumericValue(vendor['avg_order_value']).toStringAsFixed(2)}', style: TextStyle(color: AppTheme.infoColor, fontWeight: FontWeight.w500)),
                  ],
                ),
                trailing: Icon(Icons.chevron_right, color: AppTheme.primaryColor),
                onTap: () {
                  // TODO: Navigate to vendor details
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCommissionAnalytics() {
    final commissionAnalytics = _analytics!['commissionAnalytics'] as List? ?? [];
    
    if (commissionAnalytics.isEmpty) {
      return Card(
        color: AppTheme.whiteColor,
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('No commission analytics data available.', style: TextStyle(color: AppTheme.darkColor.withOpacity(0.7))),
        ),
      );
    }

    return Card(
      color: AppTheme.whiteColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Commission by Type',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkColor,
              ),
            ),
          ),
          ListView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: commissionAnalytics.length,
            itemBuilder: (context, index) {
              final type = commissionAnalytics[index];
              return ListTile(
                title: Text(type['vendor_type'] ?? 'Unknown Type', style: TextStyle(color: AppTheme.darkColor)),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Vendor Count: ${type['vendor_count'] ?? 0}', style: TextStyle(color: AppTheme.darkColor.withOpacity(0.8))),
                    Text('Total Commission: ل.س ${_parseNumericValue(type['total_commission']).toStringAsFixed(2)}', style: TextStyle(color: AppTheme.successColor, fontWeight: FontWeight.w500)),
                    Text('Avg Commission Rate: ${type['avg_commission_rate'] ?? 0}%', style: TextStyle(color: AppTheme.infoColor, fontWeight: FontWeight.w500)),
                  ],
                ),
                trailing: Icon(Icons.chevron_right, color: AppTheme.primaryColor),
                onTap: () {
                  // TODO: Navigate to commission details
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceData() {
    final performanceData = _analytics!['performanceData'] as List? ?? [];
    
    if (performanceData.isEmpty) {
      return Card(
        color: AppTheme.whiteColor,
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('No performance data available.', style: TextStyle(color: AppTheme.darkColor.withOpacity(0.7))),
        ),
      );
    }

    return Card(
      color: AppTheme.whiteColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Performance Over Time (30 Days)',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkColor,
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: [
                DataColumn(label: Text('Date', style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Orders', style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Revenue', style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Active Vendors', style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold))),
              ],
              rows: performanceData.take(10).map((day) {
                return DataRow(
                  cells: [
                    DataCell(Text(day['date'] ?? '', style: TextStyle(color: AppTheme.darkColor))),
                    DataCell(Text('${day['orders'] ?? 0}', style: TextStyle(color: AppTheme.darkColor))),
                    DataCell(Text('ل.س ${_parseNumericValue(day['revenue']).toStringAsFixed(2)}', style: TextStyle(color: AppTheme.successColor, fontWeight: FontWeight.w500))),
                    DataCell(Text('${day['active_vendors'] ?? 0}', style: TextStyle(color: AppTheme.darkColor))),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // Helper method to parse numeric values safely
  double _parseNumericValue(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    if (value is String) {
      try {
        return double.parse(value);
      } catch (e) {
        return 0.0;
      }
    }
    return 0.0;
  }

  // Helper method to parse integer values safely
  int _parseIntValue(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toInt();
    if (value is String) {
      try {
        return int.parse(value);
      } catch (e) {
        return 0;
      }
    }
    return 0;
  }

  Widget _buildSummaryCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      color: AppTheme.whiteColor,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 25, color: color),
            SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppTheme.darkColor.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: color,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
} 