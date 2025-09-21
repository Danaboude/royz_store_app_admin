import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import '../viewmodels/orders_cubit.dart';
import '../models/order.dart';
import '../widgets/draweradmin.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../services/admin_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';
import '../theme/app_theme.dart';
import '../viewmodels/dashboard_viewmodel.dart'; // For trWarn function

class OrdersView extends StatelessWidget {
  const OrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OrdersCubit()..loadOrders(),
      child: const _OrdersPage(),
    );
  }
}

class _OrdersPage extends StatefulWidget {
  const _OrdersPage();
  @override
  State<_OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<_OrdersPage> {
  final TextEditingController _searchController = TextEditingController();
  int _currentPage = 1;
  int _totalPages = 1;
  int _total = 0;
  String _searchTerm = '';
  List<Order> _orders = [];
  bool _isLoading = false;
  String? _error;
  bool _isExporting = false;
  Order? _selectedOrder;
  Map<String, dynamic>? _orderDetails;
  bool _showOrderModal = false;
  bool _isLoadingDetails = false;
  bool _showStatusModal = false;
  bool _isSavingStatus = false;
  bool _showEditModal = false;
  bool _isSavingEdit = false;
  Order? _editingOrder;
  Map<String, dynamic>? _editFormData;
  List<Map<String, dynamic>>? _deliveryZones;
  bool _isLoadingZones = false;

  @override
  void initState() {
    super.initState();
    _fetchOrders();
  }

  Future<void> _fetchOrders() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final data = await AdminService.getAdminOrders(
        page: _currentPage,
        limit: 20,
        search: _searchTerm,
      );

      final ordersData = data['orders'] ?? data['data'];
      List<Order> orders = [];

      if (ordersData != null && ordersData is List) {
        orders = ordersData.map((e) => Order.fromJson(e)).toList();
      }

      setState(() {
        _orders = orders;
        _total = data['total'] ?? orders.length;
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
      _searchTerm = _searchController.text.trim();
    });
    _fetchOrders();
  }

  void _onClearSearch() {
    setState(() {
      _searchController.clear();
      _searchTerm = '';
      _currentPage = 1;
    });
    _fetchOrders();
  }

  void _onPageChange(int page) {
    setState(() {
      _currentPage = page;
    });
    _fetchOrders();
  }

  Future<void> _handleExport() async {
    final t = context.tr;
    if (!mounted) return;

    setState(() => _isExporting = true);

    try {
      // Get the Excel file bytes from the backend
      final bytes = await AdminService.exportOrdersToExcel();

      if (!mounted) return;

      if (bytes.isNotEmpty) {
        // Save file to device downloads folder
        final directory = await getApplicationDocumentsDirectory();
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final fileName = 'orders_export_$timestamp.xlsx';
        final file = File('${directory.path}/$fileName');
        await file.writeAsBytes(bytes);

        // Show dialog asking if user wants to share the file
        if (mounted) {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: Text('Export Successful'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('File saved successfully!'),
                  SizedBox(height: 8),
                  Text('File name: $fileName'),
                  SizedBox(height: 8),
                  Text('Would you like to share this file via other apps?'),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    // Show success message
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '${t('exportSuccess')} - File saved as: $fileName',
                        ),
                        backgroundColor: AppTheme.successColor,
                        duration: const Duration(seconds: 3),
                      ),
                    );
                  },
                  child: Text('No, thanks'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    _shareFile(file, fileName);
                  },
                  child: Text('Share File'),
                ),
              ],
            ),
          );
        }
      } else {
        // Export failed - show error message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(t('exportError')),
            backgroundColor: AppTheme.errorColor,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      // Show error message for any exception
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${t('exportError')}: ${e.toString()}'),
          backgroundColor: AppTheme.errorColor,
          duration: const Duration(seconds: 3),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  Future<void> _shareFile(File file, String fileName) async {
    try {
      // Share the file using share_plus
      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Orders Export - $fileName',
        subject: 'Orders Export from Admin App',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to share file: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Future<void> _openOrderDetails(Order order) async {
    setState(() {
      _selectedOrder = order;
      _showOrderModal = true;
      _isLoadingDetails = true;
      _orderDetails = null;
    });
    try {
      final details = await AdminService.getAdminOrderById(order.orderId);
      setState(() {
        _orderDetails = details;
        _isLoadingDetails = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingDetails = false;
      });
    }
  }

  void _closeOrderDetails() {
    setState(() {
      _showOrderModal = false;
      _selectedOrder = null;
      _orderDetails = null;
    });
  }

  void _openStatusModal(Order order) {
    setState(() {
      _selectedOrder = order;
      _showStatusModal = true;
    });
  }

  void _closeStatusModal() {
    setState(() {
      _showStatusModal = false;
      _selectedOrder = null;
    });
  }

  void _openEditModal(Order order) async {
    setState(() {
      _editingOrder = order;
      _showEditModal = true;
      _isLoadingZones = true;
      _editFormData = {
        'customer_name': order.customerName,
        'customer_phone': order.customerPhone ?? '',
        'delivery_address': order.deliveryAddress ?? '',
        'address_id': order.addressId,
        'delivery_zone_id': order.deliveryZoneId ?? 1,
        'notes': order.deliveryNotes ?? '',
      };
    });

    try {
      final zones = await AdminService.getDeliveryZones();
      setState(() {
        _deliveryZones = zones;
        _isLoadingZones = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingZones = false;
      });
    }
  }

  void _closeEditModal() {
    setState(() {
      _showEditModal = false;
      _editingOrder = null;
      _editFormData = null;
      _deliveryZones = null;
    });
  }

  Future<void> _saveEditChanges() async {
    if (_editingOrder == null || _editFormData == null) return;

    setState(() {
      _isSavingEdit = true;
    });

    try {
      await AdminService.updateOrderDetails(
        _editingOrder!.orderId,
        _editFormData!,
      );
      _closeEditModal();
      await _fetchOrders();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Order updated successfully'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update order: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      setState(() {
        _isSavingEdit = false;
      });
    }
  }

  void _updateEditFormData(String key, dynamic value) {
    setState(() {
      _editFormData?[key] = value;
    });
  }

  Future<void> _saveStatus(String newStatus) async {
    if (_selectedOrder == null) return;
    setState(() {
      _isSavingStatus = true;
    });
    try {
      await AdminService.updateOrderStatus(_selectedOrder!.orderId, newStatus);
      _closeStatusModal();
      await _fetchOrders();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update status: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
    setState(() {
      _isSavingStatus = false;
    });
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.yellow[100]!;
      case 'processing':
        return Colors.blue[100]!;
      case 'shipped':
        return Colors.purple[100]!;
      case 'delivered':
        return Colors.green[100]!;
      case 'cancelled':
        return Colors.red[100]!;
      default:
        return Colors.grey[100]!;
    }
  }

  Color _getStatusTextColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.yellow[800]!;
      case 'processing':
        return Colors.blue[800]!;
      case 'shipped':
        return Colors.purple[800]!;
      case 'delivered':
        return Colors.green[800]!;
      case 'cancelled':
        return Colors.red[800]!;
      default:
        return Colors.grey[800]!;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    final theme = Theme.of(context);
    final isMobile = MediaQuery.of(context).size.width < 600;

    final total = _orders.length;
    final pending = _orders
        .where((o) => o.status.toLowerCase() == 'pending')
        .length;
    final delivered = _orders
        .where((o) => o.status.toLowerCase() == 'delivered')
        .length;
    final revenue = _orders.fold<double>(0, (sum, o) => sum + (o.total ?? 0));

    return Scaffold(
      drawer: AdminDrawer(),
      appBar: AppBar(
        title: Text(t('admin.orders')),
        backgroundColor: AppTheme.whiteColor,
        foregroundColor: AppTheme.primaryColor,
        elevation: 1,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.infoColor,
                foregroundColor: AppTheme.whiteColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
              ),
              icon: _isExporting
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppTheme.whiteColor,
                      ),
                    )
                  : Icon(Icons.download, size: 20, color: AppTheme.whiteColor),
              label: Text(t('export')),
              onPressed: _isExporting ? null : _handleExport,
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              // Summary Stats
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 8,
                ),
                child: GridView.count(
                  crossAxisCount: isMobile ? 2 : 4,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 2.5,
                  children: [
                    _StatCard(
                      label: t('admin.totalOrders'),
                      value: '$total',
                      color: AppTheme.infoColor,
                    ),
                    _StatCard(
                      label: t('admin.pendingOrders'),
                      value: '$pending',
                      color: AppTheme.warningColor,
                    ),
                    _StatCard(
                      label: t('admin.deliveredOrders'),
                      value: '$delivered',
                      color: AppTheme.successColor,
                    ),
                    _StatCard(
                      label: t('admin.totalRevenue'),
                      value: '\u0644.\u0633 ${revenue.toStringAsFixed(2)}',
                      color: AppTheme.primaryColor,
                    ),
                  ],
                ),
              ),
              // Search Bar
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onSubmitted: (_) => _onSearch(),
                        decoration: InputDecoration(
                          prefixIcon: Icon(
                            Icons.search,
                            color: AppTheme.primaryColor,
                          ),
                          hintText: t('admin.searchOrders'),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 0,
                            horizontal: 12,
                          ),
                          suffixIcon: _searchTerm.isNotEmpty
                              ? IconButton(
                                  icon: Icon(
                                    Icons.clear,
                                    color: AppTheme.darkColor.withOpacity(0.7),
                                  ),
                                  onPressed: _onClearSearch,
                                )
                              : null,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.infoColor,
                        foregroundColor: AppTheme.whiteColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                      ),
                      icon: Icon(
                        Icons.search,
                        size: 20,
                        color: AppTheme.whiteColor,
                      ),
                      label: Text(t('common.search')),
                      onPressed: _onSearch,
                    ),
                  ],
                ),
              ),
              // Orders List
              if (_isLoading)
                Expanded(
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ),
              if (_error != null)
                Expanded(
                  child: Center(
                    child: Text(
                      _error!,
                      style: TextStyle(color: AppTheme.errorColor),
                    ),
                  ),
                ),
              if (!_isLoading && _error == null)
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      _fetchOrders();
                    },
                    child: _orders.isEmpty
                        ? Center(
                            child: Text(
                              t('admin.noOrdersFound'),
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: AppTheme.darkColor.withOpacity(0.7),
                              ),
                            ),
                          )
                        : ListView.builder(
                            itemCount: _orders.length,
                            itemBuilder: (context, index) {
                              final order = _orders[index];
                              return Card(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 4,
                                ),
                                color: AppTheme.whiteColor,
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      // Header with Order ID and Status
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            '#${order.orderId}',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                              color: AppTheme.darkColor,
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: _getStatusColor(
                                                order.status,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Text(
                                              order.status,
                                              style: TextStyle(
                                                color: _getStatusTextColor(
                                                  order.status,
                                                ),
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),

                                      // Customer Information
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.person,
                                            size: 16,
                                            color: AppTheme.darkColor
                                                .withOpacity(0.7),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  order.customerName,
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.w500,
                                                    color: AppTheme.darkColor,
                                                  ),
                                                ),
                                                Text(
                                                  'ID: ${order.customerId}',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: AppTheme.darkColor
                                                        .withOpacity(0.7),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),

                                      // Total Amount
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.attach_money,
                                            size: 16,
                                            color: AppTheme.successColor,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            'ل.س ${order.total.toStringAsFixed(2)}',
                                            style: TextStyle(
                                              color: AppTheme.successColor,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),

                                      // Date
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.calendar_today,
                                            size: 16,
                                            color: AppTheme.darkColor
                                                .withOpacity(0.7),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            order.placedAt,
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: AppTheme.darkColor
                                                  .withOpacity(0.7),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),

                                      // Actions
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          TextButton.icon(
                                            onPressed: () =>
                                                _openOrderDetails(order),
                                            icon: Icon(
                                              Icons.visibility,
                                              size: 16,
                                              color: AppTheme.infoColor,
                                            ),
                                            label: Text(
                                              t('admin.viewDetails'),
                                              style: TextStyle(
                                                color: AppTheme.infoColor,
                                              ),
                                            ),
                                            style: TextButton.styleFrom(
                                              foregroundColor:
                                                  AppTheme.infoColor,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          TextButton.icon(
                                            onPressed: () =>
                                                _openEditModal(order),
                                            icon: Icon(
                                              Icons.edit_note,
                                              size: 16,
                                              color: AppTheme.primaryColor,
                                            ),
                                            label: Text(
                                              t('admin.editOrder'),
                                              style: TextStyle(
                                                color: AppTheme.primaryColor,
                                              ),
                                            ),
                                            style: TextButton.styleFrom(
                                              foregroundColor:
                                                  AppTheme.primaryColor,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                        ],
                                      ),
                                      const SizedBox(width: 8),

                                      TextButton.icon(
                                        onPressed: () =>
                                            _openStatusModal(order),
                                        icon: Icon(
                                          Icons.update,
                                          size: 16,
                                          color: AppTheme.warningColor,
                                        ),
                                        label: Text(
                                          t('admin.updateStatus'),
                                          style: TextStyle(
                                            color: AppTheme.warningColor,
                                          ),
                                        ),
                                        style: TextButton.styleFrom(
                                          foregroundColor:
                                              AppTheme.warningColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ),

              // Pagination
              if (_totalPages > 1)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.chevron_left,
                          color: AppTheme.primaryColor,
                        ),
                        onPressed: _currentPage > 1
                            ? () => _onPageChange(_currentPage - 1)
                            : null,
                      ),
                      Text(
                        '$_currentPage / $_totalPages',
                        style: TextStyle(color: AppTheme.darkColor),
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.chevron_right,
                          color: AppTheme.primaryColor,
                        ),
                        onPressed: _currentPage < _totalPages
                            ? () => _onPageChange(_currentPage + 1)
                            : null,
                      ),
                    ],
                  ),
                ),
            ],
          ),
          // Modals
          if (_showOrderModal && _selectedOrder != null)
            _OrderDetailsModal(
              order: _selectedOrder!,
              onClose: _closeOrderDetails,
            ),
          if (_showStatusModal && _selectedOrder != null)
            _UpdateStatusModal(
              order: _selectedOrder!,
              onClose: _closeStatusModal,
              onUpdate: _saveStatus,
              isLoading: _isSavingStatus,
            ),
          if (_showEditModal && _editingOrder != null)
            _EditOrderModal(
              order: _editingOrder!,
              formData: _editFormData!,
              zones: _deliveryZones,
              isLoadingZones: _isLoadingZones,
              isSaving: _isSavingEdit,
              onClose: _closeEditModal,
              onSave: _saveEditChanges,
              onUpdateFormData: _updateEditFormData,
            ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
  });
  @override
  Widget build(BuildContext context) {
    return Card(
      color: color.withOpacity(0.7),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 4),
            Flexible(
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderDetailsModal extends StatelessWidget {
  final Order order;
  final VoidCallback onClose;
  const _OrderDetailsModal({required this.order, required this.onClose});

  Future<void> _printInvoice(BuildContext context) async {
    final t = context.tr;
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        build: (pw.Context context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              '${t('admin.orderDetails')} #${order.orderId}',
              style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 8),
            pw.Text('${t('admin.customer')}: ${order.customerName}'),
            pw.Text('${t('admin.total')}: ${order.total}'),
            pw.Text('${t('admin.date')}: ${order.placedAt}'),
            pw.Text('${t('admin.paymentMethod')}: ${order.paymentMethod}'),
            pw.Text('${t('admin.deliveryStatus')}: ${order.deliveryStatus}'),
            pw.SizedBox(height: 16),
            if (order.items.isNotEmpty) ...[
              pw.Text(
                t('admin.orderItems'),
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Table(
                border: pw.TableBorder.all(),
                children: [
                  pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(4),
                        child: pw.Text(
                          t('admin.productName'),
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(4),
                        child: pw.Text(
                          t('admin.vendor'),
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(4),
                        child: pw.Text(
                          t('admin.quantity'),
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(4),
                        child: pw.Text(
                          t('admin.price'),
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(4),
                        child: pw.Text(
                          t('admin.status'),
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  ...order.items.map(
                    (item) => pw.TableRow(
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(4),
                          child: pw.Text(item.productName),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(4),
                          child: pw.Text(
                            '${item.vendorName} (ID: ${item.vendorId})',
                          ),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(4),
                          child: pw.Text(item.quantity.toString()),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(4),
                          child: pw.Text('${item.productPrice}'),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(4),
                          child: pw.Text(
                            item.deliveryStatus ?? t('admin.status'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    final theme = Theme.of(context);
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Container(
        width: isMobile ? double.infinity : 600,
        height: MediaQuery.of(context).size.height * 0.8,
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.1),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(18),
                  topRight: Radius.circular(18),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${t('admin.orderDetails')} #${order.orderId}',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.darkColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          order.placedAt,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppTheme.darkColor.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(icon: const Icon(Icons.close), onPressed: onClose),
                ],
              ),
            ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Customer Information Section
                    _buildSection(
                      context,
                      title: t('admin.customer'),
                      icon: Icons.person,
                      children: [
                        _buildInfoRow(t('auth.name'), order.customerName),
                        _buildInfoRow(
                          t('admin.customerId'),
                          order.customerId.toString(),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Order Summary Section
                    _buildSection(
                      context,
                      title: t('admin.orderSummary'),
                      icon: Icons.shopping_cart,
                      children: [
                        _buildInfoRow(
                          t('admin.totalAmount'),
                          'ل.س ${order.total.toStringAsFixed(2)}',
                          isAmount: true,
                        ),
                        _buildInfoRow(
                          t('admin.paymentMethod'),
                          order.paymentMethod,
                        ),
                        _buildInfoRow(
                          t('admin.paymentStatus'),
                          order.paymentStatus,
                        ),
                        _buildInfoRow(t('admin.orderStatus'), order.status),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Delivery Information Section
                    if (order.deliveryAddress != null ||
                        order.deliveryStatus != null)
                      _buildSection(
                        context,
                        title: t('admin.deliveryInformation'),
                        icon: Icons.local_shipping,
                        children: [
                          if (order.deliveryAddress != null)
                            _buildInfoRow(
                              t('admin.deliveryAddress'),
                              order.deliveryAddress!,
                            ),
                          if (order.deliveryStatus != null)
                            _buildInfoRow(
                              t('admin.deliveryStatus'),
                              order.deliveryStatus!,
                            ),
                          if (order.deliveryProgress != null) ...[
                            _buildInfoRow(
                              t('admin.deliveryProgress'),
                              '${order.deliveryProgress}%',
                            ),
                            const SizedBox(height: 8),
                            LinearProgressIndicator(
                              value: order.deliveryProgress! / 100,
                              backgroundColor: Colors.grey[300],
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppTheme.primaryColor,
                              ),
                            ),
                          ],
                        ],
                      ),

                    const SizedBox(height: 20),

                    // Order Items Section
                    if (order.items.isNotEmpty) ...[
                      _buildSection(
                        context,
                        title: t('admin.orderItems'),
                        icon: Icons.inventory,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey[300]!),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              children: [
                                // Table Header
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryColor.withOpacity(
                                      0.1,
                                    ),
                                    borderRadius: const BorderRadius.only(
                                      topLeft: Radius.circular(8),
                                      topRight: Radius.circular(8),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        flex: 2,
                                        child: Text(
                                          t('admin.productName'),
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        flex: 2,
                                        child: Text(
                                          t('admin.vendor'),
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        flex: 1,
                                        child: Text(
                                          t('admin.quantity'),
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        flex: 1,
                                        child: Text(
                                          t('admin.price'),
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        flex: 1,
                                        child: Text(
                                          t('admin.status'),
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                // Table Body
                                ...order.items
                                    .map(
                                      (item) => Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          border: Border(
                                            top: BorderSide(
                                              color: Colors.grey[300]!,
                                            ),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              flex: 2,
                                              child: Text(
                                                item.productName,
                                                style: TextStyle(fontSize: 12),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            Expanded(
                                              flex: 2,
                                              child: Text(
                                                '${item.vendorName} (ID: ${item.vendorId})',
                                                style: TextStyle(fontSize: 12),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            Expanded(
                                              flex: 1,
                                              child: Text(
                                                item.quantity.toString(),
                                                style: TextStyle(fontSize: 12),
                                              ),
                                            ),
                                            Expanded(
                                              flex: 1,
                                              child: Text(
                                                'ل.س ${item.productPrice.toStringAsFixed(2)}',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: AppTheme.successColor,
                                                ),
                                              ),
                                            ),
                                            Expanded(
                                              flex: 1,
                                              child: Text(
                                                item.deliveryStatus ??
                                                    t('admin.status'),
                                                style: TextStyle(fontSize: 12),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Download Invoice Button
                      Center(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.infoColor,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                          ),
                          icon: const Icon(Icons.picture_as_pdf),
                          onPressed: () => _printInvoice(context),
                          label: Text(
                            t('admin.printInvoice') ?? 'Download Invoice (PDF)',
                          ),
                        ),
                      ),
                    ],

                    if (order.items.isEmpty) ...[
                      const SizedBox(height: 20),
                      Center(
                        child: Column(
                          children: [
                            Icon(
                              Icons.inventory_2,
                              size: 48,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              t('admin.noOrderItems') ?? 'No order items found',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Footer
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(18),
                  bottomRight: Radius.circular(18),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.darkColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                    onPressed: onClose,
                    child: Text(t('admin.close')),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: AppTheme.primaryColor),
            const SizedBox(width: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppTheme.darkColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isAmount = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: AppTheme.darkColor.withOpacity(0.8),
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: TextStyle(
                fontWeight: isAmount ? FontWeight.bold : FontWeight.normal,
                color: isAmount ? AppTheme.successColor : AppTheme.darkColor,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UpdateStatusModal extends StatefulWidget {
  final Order order;
  final VoidCallback onClose;
  final Future<void> Function(String) onUpdate;
  final bool isLoading;
  const _UpdateStatusModal({
    required this.order,
    required this.onClose,
    required this.onUpdate,
    required this.isLoading,
  });
  @override
  State<_UpdateStatusModal> createState() => _UpdateStatusModalState();
}

class _UpdateStatusModalState extends State<_UpdateStatusModal> {
  late String _selectedStatus;
  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.order.status;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    final statusOptions = [
      'pending',
      'processing',
      'shipped',
      'delivered',
      'cancelled',
      'refunded',
    ];
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${t('admin.updateStatus')} - #${widget.order.orderId}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: widget.onClose,
                ),
              ],
            ),
            const SizedBox(height: 18),
            DropdownButtonFormField<String>(
              value: _selectedStatus,
              items: statusOptions
                  .map(
                    (status) => DropdownMenuItem(
                      value: status,
                      child: Text(t('admin.$status')),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedStatus = val);
              },
              decoration: InputDecoration(
                labelText: t('admin.status'),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: widget.onClose,
                  child: Text(t('admin.cancel')),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: widget.isLoading
                      ? null
                      : () async {
                          await widget.onUpdate(_selectedStatus);
                        },
                  child: widget.isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(t('admin.save')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EditOrderModal extends StatelessWidget {
  final Order order;
  final Map<String, dynamic> formData;
  final List<Map<String, dynamic>>? zones;
  final bool isLoadingZones;
  final bool isSaving;
  final VoidCallback onClose;
  final Future<void> Function() onSave;
  final Function(String, dynamic) onUpdateFormData;

  const _EditOrderModal({
    required this.order,
    required this.formData,
    this.zones,
    required this.isLoadingZones,
    required this.isSaving,
    required this.onClose,
    required this.onSave,
    required this.onUpdateFormData,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    final theme = Theme.of(context);
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Container(
        width: isMobile ? MediaQuery.of(context).size.width * 0.94 : 600,
        height: MediaQuery.of(context).size.height * 0.9,
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.1),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(18),
                  topRight: Radius.circular(18),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${t('admin.editOrderDetails')} #${order.orderId}',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.darkColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          order.placedAt,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppTheme.darkColor.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(icon: const Icon(Icons.close), onPressed: onClose),
                ],
              ),
            ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Customer Information Section
                    _buildSection(
                      context,
                      title: t('admin.customer'),
                      icon: Icons.person,
                      children: [
                        _buildTextField(
                          label: t('auth.name') ,
                          value: formData['customer_name'] ?? '',
                          onChanged: (value) =>
                              onUpdateFormData('customer_name', value),
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          label: t('admin.customerPhone') ,
                          value: formData['customer_phone'] ?? '',
                          onChanged: (value) =>
                              onUpdateFormData('customer_phone', value),
                          keyboardType: TextInputType.phone,
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Delivery Information Section
                    _buildSection(
                      context,
                      title:
                          t('admin.deliveryInformation'),
                      icon: Icons.local_shipping,
                      children: [
                        _buildTextField(
                          label: t('admin.deliveryAddress') ,
                          value: formData['delivery_address'] ?? '',
                          onChanged: (value) =>
                              onUpdateFormData('delivery_address', value),
                          maxLines: 3,
                        ),
                        const SizedBox(height: 8),
                        _buildDropdownField(
                          label: t('admin.deliveryZone'),
                          value: formData['delivery_zone_id'] ?? null,
                          zones: zones
                              ?.map((z) => z )
                              .toList(), // Ensure proper type
                          isLoading: isLoadingZones,
                          onChanged: (value) =>
                              onUpdateFormData('delivery_zone_id', value),
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          label: t('admin.orderNotes') ?? 'Notes',
                          value: formData['notes'] ?? '',
                          onChanged: (value) =>
                              onUpdateFormData('notes', value),
                          maxLines: 3,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Footer
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(18),
                  bottomRight: Radius.circular(18),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: AppTheme.darkColor,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                    onPressed: onClose,
                    child: Text(t('admin.cancel') ?? 'Cancel'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                    onPressed: isSaving ? null : onSave,
                    child: isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(t('admin.saveChanges') ?? 'Save Changes'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: AppTheme.primaryColor),
            const SizedBox(width: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppTheme.darkColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required String label,
    required String value,
    required Function(String) onChanged,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: AppTheme.darkColor.withOpacity(0.8),
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          initialValue: value,
          onChanged: onChanged,
          keyboardType: keyboardType,
          maxLines: maxLines,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
          ),
        ),
      ],
    );
  }

Widget _buildDropdownField({
  required String label,
  required int? value,
  required List<Map<String, dynamic>>? zones,
  required bool isLoading,
  required Function(int?) onChanged,
}) {
  // Safely cast and handle null/empty cases
  List<DropdownMenuItem<int>> zoneItems = [];

  if (zones != null && zones.isNotEmpty) {
    zoneItems = zones.map<DropdownMenuItem<int>>((zone) {
      return DropdownMenuItem<int>(
        
        value: zone['zone_id'] as int,
        child: Text(
          zone['name_en'] ?? 
          zone['name_ar'] ?? 
          'Zone ${zone['zone_id']}',
        ),
      );
    }).toSet().toList(); // Use toSet() to ensure uniqueness
  }

  // Check if the value is in the zoneItems
  final isValueValid = zoneItems.any((item) => item.value == value);

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.w500,
          color: AppTheme.darkColor.withOpacity(0.8),
          fontSize: 14,
        ),
      ),
      const SizedBox(height: 8),
      DropdownButtonFormField<int>(
        value: isValueValid ? value : null, // Set to null if value is invalid
        isExpanded: true,
        items: isLoading
            ? [
                DropdownMenuItem<int>(
                  value: null, 
                  child: Text('Loading...')
                )
              ]
            : (zoneItems.isNotEmpty ? zoneItems : [
                DropdownMenuItem<int>(
                  value: null,
                  child: Text('No zones available')
                )
              ]),
        onChanged: isLoading ? null : onChanged,
        decoration: InputDecoration(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
        ),
      ),
    ],
  );
}}