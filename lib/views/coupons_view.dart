import 'package:flutter/material.dart';
import '../models/coupon.dart';
import '../theme/app_theme.dart';
import '../widgets/draweradmin.dart';
import '../viewmodels/dashboard_viewmodel.dart'; // For trWarn
import '../services/admin_service.dart'; // Add this import

class CouponsView extends StatefulWidget {
  @override
  State<CouponsView> createState() => _CouponsViewState();
}

class _CouponsViewState extends State<CouponsView> {
  bool _showDialog = false;
  Coupon? _editCoupon;
  bool _showDeleteDialog = false;
  Coupon? _deleteCoupon;
  List<Coupon> _coupons = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadCoupons();
  }

  Future<void> _loadCoupons() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    
    try {
            // Test if backend is accessible
      try {
        final response = await AdminService.getAdminCoupons();
        final List<Coupon> coupons = response
            .map((json) => Coupon.fromJson(json))
            .toList();
        
        setState(() {
          _coupons = coupons;
          _loading = false;
        });
                      } catch (apiError) {
                // Try to provide more specific error messages
        if (apiError.toString().contains('SocketException')) {
          setState(() {
            _error = 'Cannot connect to server. Please check your internet connection.';
            _loading = false;
          });
        } else if (apiError.toString().contains('401')) {
          setState(() {
            _error = 'Authentication required. Please log in again.';
            _loading = false;
          });
        } else {
          setState(() {
            _error = 'Failed to load coupons: $apiError';
            _loading = false;
          });
        }
      }
    } catch (e) {
            setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _openAdd() {
    setState(() {
      _editCoupon = null;
      _showDialog = true;
    });
  }

  void _openEdit(Coupon coupon) {
    setState(() {
      _editCoupon = coupon;
      _showDialog = true;
    });
  }

  void _closeDialog() {
    setState(() {
      _showDialog = false;
      _editCoupon = null;
    });
  }

  void _confirmDelete(Coupon coupon) {
    setState(() {
      _deleteCoupon = coupon;
      _showDeleteDialog = true;
    });
  }

  void _closeDeleteDialog() {
    setState(() {
      _showDeleteDialog = false;
      _deleteCoupon = null;
    });
  }

  String _getLocalizedText(String key) {
    // Simple fallback text mapping
    final Map<String, String> translations = {
      'couponsPromotions': 'Coupons & Promotions',
      'admin.noCouponsFound': 'No coupons found',
      'common.save': 'Save',
      'common.cancel': 'Cancel',
      'common.confirm': 'Confirm',
      'discountPercentage': 'Discount Percentage',
      'discountAmount': 'Discount Amount',
      'minOrderAmount': 'Min Order Amount',
      'maxUses': 'Max Uses',
      'usedCount': 'Used Count',
      'expireAt': 'Expire At',
      'createdAt': 'Created At',
      'isActive': 'Active',
      'code': 'Code',
      'admin.actions': 'Actions',
      'admin.addCoupon': 'Add Coupon',
      'admin.editCategory': 'Edit Coupon',
      'admin.deleteCategory': 'Delete Coupon',
      'admin.confirmDelete': 'Are you sure you want to delete this coupon?',
    };
    return translations[key] ?? key;
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.lightTheme;
    final isMobile = MediaQuery.of(context).size.width < 600;
    return Scaffold(
      drawer: AdminDrawer(),
      appBar: AppBar(
        title: Text(trWarn('couponsPromotions')),
        backgroundColor: AppTheme.whiteColor,
        foregroundColor: AppTheme.primaryColor,
        elevation: 1,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          _loadCoupons();
        },
        child: _loading
            ? ListView.builder(
                itemCount: 8,
                itemBuilder: (context, i) => Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 16,
                  ),
                  child: Container(
                    height: 70,
                    decoration: BoxDecoration(
                      color: AppTheme.lightTheme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              )
            : _error != null
                ? Center(
                    child: Text(
                      _error!,
                      style: TextStyle(color: AppTheme.errorColor),
                    ),
                  )
                : _coupons.isEmpty
                    ? Center(
                        child: Text(
                          trWarn('admin.noCouponsFound'),
                          style: TextStyle(color: AppTheme.darkColor),
                        ),
                      )
                    : isMobile
                        ? ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: _coupons.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 12),
                            itemBuilder: (context, i) {
                              final c = _coupons[i];
                              return Card(
                                elevation: 2,
                                color: AppTheme.whiteColor,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              c.code,
                                              style: TextStyle(
                                                color: AppTheme.primaryColor,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16,
                                              ),
                                            ),
                                          ),
                                          Row(
                                            children: [
                                              IconButton(
                                                icon: Icon(
                                                  Icons.edit,
                                                  color: AppTheme.primaryColor,
                                                ),
                                                onPressed: () => _openEdit(c),
                                                tooltip: _getLocalizedText('common.save'),
                                              ),
                                              IconButton(
                                                icon: Icon(
                                                  Icons.delete,
                                                  color: AppTheme.errorColor,
                                                ),
                                                onPressed: () => _confirmDelete(c),
                                                tooltip: _getLocalizedText('common.cancel'),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${_getLocalizedText('discountPercentage')}: ${c.discountPercentage ?? '-'}',
                                      ),
                                      Text(
                                        '${_getLocalizedText('discountAmount')}: ${c.discountAmount ?? '-'}',
                                      ),
                                      Text(
                                        '${_getLocalizedText('minOrderAmount')}: ${c.minOrderAmount ?? '-'}',
                                      ),
                                      Text('${_getLocalizedText('maxUses')}: ${c.maxUses ?? '-'}'),
                                      Text('${_getLocalizedText('usedCount')}: ${c.usedCount ?? '-'}'),
                                      Text('${_getLocalizedText('expireAt')}: ${c.expireAt ?? '-'}'),
                                      Text('${_getLocalizedText('createdAt')}: ${c.createdAt ?? '-'}'),
                                      Row(
                                        children: [
                                          Text('${_getLocalizedText('isActive')}: '),
                                          Icon(
                                            c.isActive
                                                ? Icons.check_circle
                                                : Icons.cancel,
                                            color: c.isActive
                                                ? AppTheme.successColor
                                                : AppTheme.errorColor,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          )
                        : SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: DataTable(
                              columns: [
                                DataColumn(
                                  label: Text(
                                    _getLocalizedText('code'),
                                    style: TextStyle(
                                      color: AppTheme.primaryColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                DataColumn(
                                  label: Text(
                                    _getLocalizedText('discountPercentage'),
                                    style: TextStyle(
                                      color: AppTheme.primaryColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                DataColumn(
                                  label: Text(
                                    _getLocalizedText('discountAmount'),
                                    style: TextStyle(
                                      color: AppTheme.primaryColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                DataColumn(
                                  label: Text(
                                    _getLocalizedText('minOrderAmount'),
                                    style: TextStyle(
                                      color: AppTheme.primaryColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                DataColumn(
                                  label: Text(
                                    _getLocalizedText('maxUses'),
                                    style: TextStyle(
                                      color: AppTheme.primaryColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                DataColumn(
                                  label: Text(
                                    _getLocalizedText('usedCount'),
                                    style: TextStyle(
                                      color: AppTheme.primaryColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                DataColumn(
                                  label: Text(
                                    _getLocalizedText('expireAt'),
                                    style: TextStyle(
                                      color: AppTheme.primaryColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                DataColumn(
                                  label: Text(
                                    _getLocalizedText('isActive'),
                                    style: TextStyle(
                                      color: AppTheme.primaryColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                DataColumn(
                                  label: Text(
                                    _getLocalizedText('createdAt'),
                                    style: TextStyle(
                                      color: AppTheme.primaryColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                DataColumn(
                                  label: Text(
                                    _getLocalizedText('admin.actions'),
                                    style: TextStyle(
                                      color: AppTheme.primaryColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                              rows: _coupons
                                  .map(
                                    (c) => DataRow(
                                      cells: [
                                        DataCell(
                                          Text(
                                            c.code,
                                            style: TextStyle(color: AppTheme.darkColor),
                                          ),
                                        ),
                                        DataCell(
                                          Text(
                                            c.discountPercentage?.toString() ?? '-',
                                            style: TextStyle(color: AppTheme.darkColor),
                                          ),
                                        ),
                                        DataCell(
                                          Text(
                                            c.discountAmount?.toString() ?? '-',
                                            style: TextStyle(color: AppTheme.darkColor),
                                          ),
                                        ),
                                        DataCell(
                                          Text(
                                            c.minOrderAmount?.toString() ?? '-',
                                            style: TextStyle(color: AppTheme.darkColor),
                                          ),
                                        ),
                                        DataCell(
                                          Text(
                                            c.maxUses?.toString() ?? '-',
                                            style: TextStyle(color: AppTheme.darkColor),
                                          ),
                                        ),
                                        DataCell(
                                          Text(
                                            c.usedCount?.toString() ?? '-',
                                            style: TextStyle(color: AppTheme.darkColor),
                                          ),
                                        ),
                                        DataCell(
                                          Text(
                                            c.expireAt ?? '-',
                                            style: TextStyle(color: AppTheme.darkColor),
                                          ),
                                        ),
                                        DataCell(
                                          Icon(
                                            c.isActive ? Icons.check_circle : Icons.cancel,
                                            color: c.isActive
                                                ? AppTheme.successColor
                                                : AppTheme.errorColor,
                                          ),
                                        ),
                                        DataCell(
                                          Text(
                                            c.createdAt ?? '-',
                                            style: TextStyle(color: AppTheme.darkColor),
                                          ),
                                        ),
                                        DataCell(
                                          Row(
                                            children: [
                                              IconButton(
                                                icon: Icon(
                                                  Icons.edit,
                                                  color: AppTheme.primaryColor,
                                                ),
                                                onPressed: () => _openEdit(c),
                                                tooltip: _getLocalizedText('common.save'),
                                              ),
                                              IconButton(
                                                icon: Icon(
                                                  Icons.delete,
                                                  color: AppTheme.errorColor,
                                                ),
                                                onPressed: () => _confirmDelete(c),
                                                tooltip: _getLocalizedText('common.cancel'),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                  .toList(),
                            ),
                          ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAdd,
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: AppTheme.whiteColor,
        child: const Icon(Icons.add),
        tooltip: _getLocalizedText('admin.addCoupon'),
      ),
      persistentFooterButtons: [
        if (_showDialog)
          CouponDialog(
            coupon: _editCoupon,
            onClose: _closeDialog,
            onSave: (coupon) async {
              try {
                if (_editCoupon == null) {
                  // Add coupon logic here
                  await AdminService.createCoupon(coupon);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Coupon created successfully'),
                      backgroundColor: AppTheme.successColor,
                    ),
                  );
                } else {
                  // Edit coupon logic here
                  await AdminService.updateCoupon(_editCoupon!.couponId, coupon);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Coupon updated successfully'),
                      backgroundColor: AppTheme.successColor,
                    ),
                  );
                }
                _closeDialog();
                _loadCoupons(); // Refresh the list
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(e.toString()),
                    backgroundColor: AppTheme.errorColor,
                  ),
                );
              }
            },
          ),
        if (_showDeleteDialog && _deleteCoupon != null)
          AlertDialog(
            title: Text(_getLocalizedText('admin.deleteCategory')),
            content: Text(_getLocalizedText('admin.confirmDelete')),
            actions: [
              TextButton(
                onPressed: _closeDeleteDialog,
                child: Text(_getLocalizedText('common.cancel')),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (_deleteCoupon != null) {
                    try {
                      await AdminService.deleteCoupon(_deleteCoupon!.couponId);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Coupon deleted successfully'),
                          backgroundColor: AppTheme.successColor,
                        ),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(e.toString()),
                          backgroundColor: AppTheme.errorColor,
                        ),
                      );
                    }
                  }
                  _closeDeleteDialog();
                  _loadCoupons(); // Refresh the list
                },
                child: Text(_getLocalizedText('common.confirm')),
              ),
            ],
          ),
      ],
    );
  }
}

class CouponDialog extends StatefulWidget {
  final Coupon? coupon;
  final VoidCallback onClose;
  final Future<void> Function(Map<String, dynamic>) onSave;
  const CouponDialog({
    this.coupon,
    required this.onClose,
    required this.onSave,
  });

  @override
  State<CouponDialog> createState() => _CouponDialogState();
}

class _CouponDialogState extends State<CouponDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _codeController;
  late TextEditingController _discountPercentageController;
  late TextEditingController _minOrderAmountController;
  late TextEditingController _maxUsesController;
  late TextEditingController _expireAtController;
  bool _isActive = true;

  String _getLocalizedText(String key) {
    // Simple fallback text mapping
    final Map<String, String> translations = {
      'admin.addCoupon': 'Add Coupon',
      'admin.editCategory': 'Edit Coupon',
      'code': 'Code',
      'discountPercentage': 'Discount Percentage',
      'minOrderAmount': 'Min Order Amount',
      'maxUses': 'Max Uses',
      'expireAt': 'Expire At',
      'isActive': 'Active',
      'common.save': 'Save',
      'common.cancel': 'Cancel',
    };
    return translations[key] ?? key;
  }

  @override
  void initState() {
    super.initState();
    final c = widget.coupon;
    _codeController = TextEditingController(text: c?.code ?? '');
    _discountPercentageController = TextEditingController(
      text: c?.discountPercentage?.toString() ?? '',
    );
    _minOrderAmountController = TextEditingController(
      text: c?.minOrderAmount?.toString() ?? '',
    );
    _maxUsesController = TextEditingController(
      text: c?.maxUses?.toString() ?? '',
    );
    _expireAtController = TextEditingController(text: c?.expireAt ?? '');
    _isActive = c?.isActive ?? true;
  }

  @override
  void dispose() {
    _codeController.dispose();
    _discountPercentageController.dispose();
    _minOrderAmountController.dispose();
    _maxUsesController.dispose();
    _expireAtController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.coupon == null
            ? _getLocalizedText('admin.addCoupon')
            : _getLocalizedText('admin.editCategory'),
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _codeController,
                decoration: InputDecoration(
                  labelText: _getLocalizedText('code'),
                  hintText: 'Enter coupon code',
                  prefixIcon: Icon(Icons.confirmation_number),
                ),
                validator: (v) => v == null || v.isEmpty
                    ? _getLocalizedText('code') + ' ' + _getLocalizedText('common.save')
                    : null,
                textCapitalization: TextCapitalization.characters,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _discountPercentageController,
                decoration: InputDecoration(
                  labelText: _getLocalizedText('discountPercentage'),
                  hintText: 'Enter discount percentage',
                  prefixIcon: Icon(Icons.percent),
                  suffixText: '%',
                ),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.isEmpty)
                    return _getLocalizedText('discountPercentage') + ' ' + _getLocalizedText('common.save');
                  final percentage = double.tryParse(v);
                  if (percentage == null ||
                      percentage <= 0 ||
                      percentage > 100) {
                    return _getLocalizedText('discountPercentage') +
                        ' must be between 1 and 100';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),
              TextFormField(
                controller: _minOrderAmountController,
                decoration: InputDecoration(
                  labelText: _getLocalizedText('minOrderAmount'),
                  hintText: 'Enter minimum order amount',
                  prefixIcon: Icon(Icons.attach_money),
                  suffixText: 'ل.س',
                ),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.isEmpty)
                    return _getLocalizedText('minOrderAmount') + ' ' + _getLocalizedText('common.save');
                  final amount = double.tryParse(v);
                  if (amount == null || amount < 0) {
                    return _getLocalizedText('minOrderAmount') + ' must be a valid amount';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _maxUsesController,
                decoration: InputDecoration(
                  labelText: _getLocalizedText('maxUses'),
                  hintText: 'Enter maximum uses',
                  prefixIcon: Icon(Icons.people),
                ),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.isEmpty)
                    return _getLocalizedText('maxUses') + ' ' + _getLocalizedText('common.save');
                  final uses = int.tryParse(v);
                  if (uses == null || uses <= 0) {
                    return _getLocalizedText('maxUses') + ' must be a positive number';
                  }
                  return null;
                },
              ),
              InkWell(
                onTap: () async {
                  final DateTime? pickedDate = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (pickedDate != null) {
                    final TimeOfDay? pickedTime = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.now(),
                    );
                    if (pickedTime != null) {
                      final DateTime combinedDateTime = DateTime(
                        pickedDate.year,
                        pickedDate.month,
                        pickedDate.day,
                        pickedTime.hour,
                        pickedTime.minute,
                      );
                      setState(() {
                        _expireAtController.text = combinedDateTime
                            .toIso8601String();
                      });
                    }
                  }
                },
                child: TextFormField(
                  controller: _expireAtController,
                  decoration: InputDecoration(
                    labelText: _getLocalizedText('expireAt'),
                    suffixIcon: Icon(Icons.calendar_today),
                    hintText: 'YYYY-MM-DD HH:MM',
                  ),
                  enabled: false,
                  validator: (v) => v == null || v.isEmpty
                      ? _getLocalizedText('expireAt') + ' ' + _getLocalizedText('common.save')
                      : null,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Row(
                  children: [
                    Checkbox(
                      value: _isActive,
                      onChanged: (v) => setState(() => _isActive = v ?? true),
                      activeColor: Colors.green,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _getLocalizedText('isActive'),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            'Coupon will be available for use',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: widget.onClose,
          child: Text(_getLocalizedText('common.cancel')),
        ),
        ElevatedButton(
          onPressed: () async {
            if (_formKey.currentState?.validate() ?? false) {
              final data = {
                'code': _codeController.text.trim(),
                'discount_percentage': double.tryParse(
                  _discountPercentageController.text,
                ),
                'min_order_amount': double.tryParse(
                  _minOrderAmountController.text,
                ),
                'max_uses': int.tryParse(_maxUsesController.text),
                'expire_at': _expireAtController.text.trim(),
                'is_active': _isActive ? 1 : 0,
              };
              await widget.onSave(data);
            }
          },
          child: Text(_getLocalizedText('common.save')),
        ),
      ],
    );
  }
}
