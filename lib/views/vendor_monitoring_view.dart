import 'package:flutter/material.dart';
import '../services/admin_service.dart';
import '../widgets/draweradmin.dart';
import '../theme/app_theme.dart';
import '../viewmodels/dashboard_viewmodel.dart'; // For trWarn function

class VendorMonitoringView extends StatefulWidget {
  @override
  State<VendorMonitoringView> createState() => _VendorMonitoringViewState();
}

class _VendorMonitoringViewState extends State<VendorMonitoringView> {
  bool _isLoading = false;
  String? _error;
  Map<String, dynamic>? _monitoringData;
  List<dynamic> _vendors = [];
  int _currentPage = 1;
  int _totalPages = 1;
  int _total = 0;
  String _searchInput = '';
  String _searchTerm = '';

  @override
  void initState() {
    super.initState();
    _loadMonitoringData();
  }

  Future<void> _loadMonitoringData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    
    try {
      final data = await AdminService.getVendorMonitoringStats(
        page: _currentPage,
        limit: 20,
        search: _searchTerm,
      );
      
      setState(() {
        _monitoringData = data;
        _vendors = data['data'] ?? [];
        _total = data['total'] ?? 0;
        _totalPages = ((_total + 19) / 20).floor();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _onSearch() {
    setState(() {
      _currentPage = 1;
      _searchTerm = _searchInput.trim();
    });
    _loadMonitoringData();
  }

  void _onClearSearch() {
    setState(() {
      _searchInput = '';
      _searchTerm = '';
      _currentPage = 1;
    });
    _loadMonitoringData();
  }

  void _onPageChange(int page) {
    setState(() {
      _currentPage = page;
    });
    _loadMonitoringData();
  }

  @override
  Widget build(BuildContext context) {
    final t = trWarn;
    
    return Scaffold(
      drawer: AdminDrawer(),
      appBar: AppBar(
        title: Text(t('vendors.monitoring')),
        backgroundColor: AppTheme.whiteColor,
        foregroundColor: AppTheme.primaryColor,
        elevation: 1,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: AppTheme.primaryColor),
            onPressed: _loadMonitoringData,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadMonitoringData,
        child: _buildBody(t),
      ),
    );
  }

  Widget _buildBody(dynamic t) {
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
              onPressed: _loadMonitoringData,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: AppTheme.whiteColor,
              ),
              child: Text(t('vendors.retry')),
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
          // Header
          Text(
            t('vendors.monitoring'),
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppTheme.darkColor,
            ),
          ),
          SizedBox(height: 8),
          Text(
            t('vendors.monitoringDescription'),
            style: TextStyle(
              fontSize: 16,
              color: AppTheme.darkColor.withOpacity(0.7),
            ),
          ),
          SizedBox(height: 24),
          
          // Search Bar
          Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: (value) => setState(() => _searchInput = value),
                  onSubmitted: (_) => _onSearch(),
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.search, color: AppTheme.primaryColor),
                    hintText: t('vendors.searchVendorsPlaceholder'),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    contentPadding: EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                    suffixIcon: _searchInput.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.clear, color: AppTheme.darkColor.withOpacity(0.5)),
                            onPressed: _onClearSearch,
                          )
                        : null,
                  ),
                ),
              ),
              
            ],
          ),
          SizedBox(height: 24),
          
          // Vendors Table
          _buildVendorsTable(t),
          
          // Pagination
          if (_totalPages > 1) _buildPagination(t),
        ],
      ),
    );
  }

  Widget _buildVendorsTable(dynamic t) {
    return Card(
      color: AppTheme.whiteColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              t('vendors.monitoring'),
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
                DataColumn(label: Text(t('table.vendorName'), style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold))),
                DataColumn(label: Text(t('table.totalSales'), style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold))),
                DataColumn(label: Text(t('table.totalCommission'), style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold))),
                DataColumn(label: Text(t('table.netAmount'), style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold))),
                DataColumn(label: Text(t('admin.totalOrders'), style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold))),
                DataColumn(label: Text(t('admin.rating') ?? 'Rating', style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold))),
              ],
              rows: _vendors.isEmpty
                  ? [
                      DataRow(
                        cells: List.generate(6, (index) => DataCell(Text(''))),
                      ),
                    ]
                  : _vendors.map((vendor) {
                      final averageRating = vendor['average_rating'];
                      final totalReviews = vendor['total_reviews'];
                      final ratingText = averageRating != null && 
                                      averageRating is num && 
                                      !averageRating.isNaN && 
                                      totalReviews != null && 
                                      totalReviews > 0
                          ? '${averageRating.toStringAsFixed(2)} ($totalReviews)'
                          : '-';

                      // Fix data type casting issues
                      final totalSales = _parseNumericValue(vendor['total_sales']);
                      final totalCommission = _parseNumericValue(vendor['total_commission']);
                      final netAmount = _parseNumericValue(vendor['net_amount']);
                      final totalOrders = vendor['total_orders'] ?? 0;

                      return DataRow(
                        cells: [
                          DataCell(Text(vendor['vendor_name'] ?? 'Unknown Vendor', style: TextStyle(color: AppTheme.darkColor))),
                          DataCell(Text('ل.س ${totalSales.toStringAsFixed(2)}', style: TextStyle(color: AppTheme.successColor, fontWeight: FontWeight.w500))),
                          DataCell(Text('ل.س ${totalCommission.toStringAsFixed(2)}', style: TextStyle(color: AppTheme.infoColor, fontWeight: FontWeight.w500))),
                          DataCell(Text('ل.س ${netAmount.toStringAsFixed(2)}', style: TextStyle(color: AppTheme.darkColor))),
                          DataCell(Text('$totalOrders', style: TextStyle(color: AppTheme.darkColor))),
                          DataCell(Text(ratingText, style: TextStyle(color: AppTheme.darkColor))),
                        ],
                      );
                    }).toList(),
            ),
          ),
          if (_vendors.isEmpty)
            Padding(
              padding: EdgeInsets.all(16),
              child: Center(
                child: Text(
                  t('vendors.noVendors'),
                  style: TextStyle(color: AppTheme.darkColor.withOpacity(0.7)),
                ),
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

  Widget _buildPagination(dynamic t) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            icon: Icon(Icons.chevron_left, color: AppTheme.primaryColor),
            onPressed: _currentPage > 1 ? () => _onPageChange(_currentPage - 1) : null,
          ),
          Text('$_currentPage / $_totalPages', style: TextStyle(color: AppTheme.darkColor)),
          IconButton(
            icon: Icon(Icons.chevron_right, color: AppTheme.primaryColor),
            onPressed: _currentPage < _totalPages ? () => _onPageChange(_currentPage + 1) : null,
          ),
        ],
      ),
    );
  }
} 