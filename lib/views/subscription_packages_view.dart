import 'package:ecommerce_mobile_royz_admin/services/subscription_packages_service.dart';
import 'package:flutter/material.dart';
import '../services/admin_service.dart';
import '../models/subscription_package.dart';
import '../theme/app_theme.dart';
import '../widgets/draweradmin.dart';
import 'package:easy_localization/easy_localization.dart';
import '../viewmodels/dashboard_viewmodel.dart'; // For trWarn function

class SubscriptionPackagesView extends StatefulWidget {
  @override
  State<SubscriptionPackagesView> createState() => _SubscriptionPackagesViewState();
}

class _SubscriptionPackagesViewState extends State<SubscriptionPackagesView> {
  SubscriptionPackage? _editPackage;
  bool _showDialog = false;
  bool _isEdit = false;
  int? _deleteId;

  void _openAdd() {
    setState(() {
      _editPackage = null;
      _isEdit = false;
      _showDialog = true;
    });
  }

  void _openEdit(SubscriptionPackage pkg) {
    setState(() {
      _editPackage = pkg;
      _isEdit = true;
      _showDialog = true;
    });
  }

  void _closeDialog() {
    setState(() {
      _showDialog = false;
      _editPackage = null;
      _isEdit = false;
    });
  }

  void _confirmDelete(int id) {
    setState(() {
      _deleteId = id;
    });
  }

  void _closeDelete() {
    setState(() {
      _deleteId = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    final theme = AppTheme.lightTheme;
    final isMobile = MediaQuery.of(context).size.width < 600;
    
    return Stack(
      children: [
        Scaffold(
          drawer: AdminDrawer(),
          appBar: AppBar(
            title: Text(t('admin.subscriptionPackages')),
            backgroundColor: AppTheme.whiteColor,
            foregroundColor: AppTheme.primaryColor,
            elevation: 1,
          ),
          body: RefreshIndicator(
            onRefresh: () async {
              setState(() {});
            },
            child: FutureBuilder<List<SubscriptionPackage>>(
              future: SubscriptionPackagesService.getSubscriptionPackages(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator(color: AppTheme.primaryColor));
                } else if (snapshot.hasError) {
                  return Center(child: Text(snapshot.error.toString(), style: TextStyle(color: AppTheme.errorColor)));
                } else if (!snapshot.hasData || snapshot.data == null) {
                  return Center(child: Text(t('admin.noDataAvailable'), style: TextStyle(color: AppTheme.darkColor.withOpacity(0.7))));
                }
                
                final packages = snapshot.data!;
                
                if (packages.isEmpty) {
                  return Center(child: Text(t('admin.noSubscriptionPackagesFound'), style: TextStyle(color: AppTheme.darkColor.withOpacity(0.7))));
                }
              if (isMobile) {
                return Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: packages.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, i) {
                    final p = packages[i];
                    return Card(
                      elevation: 2,
                      color: AppTheme.whiteColor,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        title: Text(p.nameEn, style: theme.textTheme.titleLarge?.copyWith(color: AppTheme.darkColor)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${t('admin.arabic')}: ${p.nameAr}', style: TextStyle(color: AppTheme.darkColor.withOpacity(0.8))),
                            Text('${t('admin.price')}: \$${p.price}', style: TextStyle(color: AppTheme.successColor, fontWeight: FontWeight.w500)),
                            Text('${t('admin.duration')}: ${p.durationMonths} ${t('admin.months')}', style: TextStyle(color: AppTheme.darkColor.withOpacity(0.8))),
                            Text('${t('admin.commission')}: ${p.commissionRate}%', style: TextStyle(color: AppTheme.infoColor, fontWeight: FontWeight.w500)),
                            Text('${t('admin.maxProducts')}: ${p.maxProducts}', style: TextStyle(color: AppTheme.darkColor.withOpacity(0.8))),
                            Text('${t('admin.status')}: ${p.isActive ? t('admin.active') : t('admin.inactive')}', 
                              style: TextStyle(
                                color: p.isActive ? AppTheme.successColor : AppTheme.errorColor,
                                fontWeight: FontWeight.w500
                              )),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(Icons.edit, color: AppTheme.primaryColor),
                              onPressed: () => _openEdit(p),
                            ),
                            IconButton(
                              icon: Icon(Icons.delete, color: AppTheme.errorColor),
                              onPressed: () => _confirmDelete(p.packageId),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            }
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: [
                    DataColumn(label: Text(t('admin.nameEn'), style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold))),
                    DataColumn(label: Text(t('admin.nameAr'), style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold))),
                    DataColumn(label: Text(t('admin.price'), style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold))),
                    DataColumn(label: Text(t('admin.duration'), style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold))),
                    DataColumn(label: Text(t('admin.commission'), style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold))),
                    DataColumn(label: Text(t('admin.maxProducts'), style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold))),
                    DataColumn(label: Text(t('admin.status'), style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold))),
                    DataColumn(label: Text(t('admin.actions'), style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold))),
                  ],
                  rows: List.generate(packages.length, (i) {
                    final p = packages[i];
                    return DataRow(cells: [
                      DataCell(Text(p.nameEn, style: TextStyle(color: AppTheme.darkColor))),
                      DataCell(Text(p.nameAr, style: TextStyle(color: AppTheme.darkColor))),
                      DataCell(Text('\$${p.price}', style: TextStyle(color: AppTheme.successColor, fontWeight: FontWeight.w500))),
                      DataCell(Text('${p.durationMonths} months', style: TextStyle(color: AppTheme.darkColor))),
                      DataCell(Text('${p.commissionRate}%', style: TextStyle(color: AppTheme.infoColor, fontWeight: FontWeight.w500))),
                      DataCell(Text(p.maxProducts.toString() ?? t('admin.unlimited'), style: TextStyle(color: AppTheme.darkColor))),
                      DataCell(Text(
                        p.isActive ? t('admin.active') : t('admin.inactive'),
                        style: TextStyle(
                          color: p.isActive ? AppTheme.successColor : AppTheme.errorColor,
                          fontWeight: FontWeight.w500
                        ),
                      )),
                      DataCell(Row(
                        children: [
                          IconButton(
                            icon: Icon(Icons.edit, color: AppTheme.primaryColor),
                            onPressed: () => _openEdit(p),
                          ),
                          IconButton(
                            icon: Icon(Icons.delete, color: AppTheme.errorColor),
                            onPressed: () => _confirmDelete(p.packageId),
                          ),
                        ],
                      )),
                    ]);
                  }),
                ),
              );
            },
            ),
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: _openAdd,
            backgroundColor: AppTheme.primaryColor,
            foregroundColor: AppTheme.whiteColor,
            child: Icon(Icons.add, color: AppTheme.whiteColor),
            tooltip: t('admin.addSubscriptionPackage'),
          ),
        ),
        if (_showDialog)
          SubscriptionPackageDialog(
            pkg: _editPackage,
            isEdit: _isEdit,
            onClose: _closeDialog,
            onSave: (data) async {
              if (_isEdit && _editPackage != null) {
                await SubscriptionPackagesService.updateSubscriptionPackage(_editPackage!.packageId, data);
              } else {
                await SubscriptionPackagesService.createSubscriptionPackage(data);
              }
              _closeDialog();
              setState(() {});
            },
          ),
        if (_deleteId != null)
          AlertDialog(
            title: Text(t('banners.confirmDelete'), style: TextStyle(color: AppTheme.darkColor)),
            content: Text(t('admin.delete'), style: TextStyle(color: AppTheme.darkColor)),
            backgroundColor: AppTheme.whiteColor,
            actions: [
              TextButton(
                onPressed: _closeDelete,
                style: TextButton.styleFrom(foregroundColor: AppTheme.primaryColor),
                child: Text(t('admin.cancel')),
              ),
              ElevatedButton(
                onPressed: () async {
                  await AdminService.deleteSubscriptionPackage(_deleteId!);
                  _closeDelete();
                  setState(() {});
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.errorColor,
                  foregroundColor: AppTheme.whiteColor,
                ),
                child: Text(t('admin.delete')),
              ),
            ],
          ),
      ],
    );
  }
}

class SubscriptionPackageDialog extends StatefulWidget {
  final SubscriptionPackage? pkg;
  final bool isEdit;
  final VoidCallback onClose;
  final Future<void> Function(Map<String, dynamic>) onSave;
  const SubscriptionPackageDialog({this.pkg, required this.isEdit, required this.onClose, required this.onSave});

  @override
  State<SubscriptionPackageDialog> createState() => _SubscriptionPackageDialogState();
}

class _SubscriptionPackageDialogState extends State<SubscriptionPackageDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameEnController;
  late TextEditingController _nameArController;
  late TextEditingController _descriptionEnController;
  late TextEditingController _descriptionArController;
  late TextEditingController _priceController;
  late TextEditingController _durationController;
  late TextEditingController _commissionController;
  late TextEditingController _maxProductsController;
  late TextEditingController _featuresEnController;
  late TextEditingController _featuresArController;
  bool _isActive = true;
  bool _isPopular = false;
  int _vendorTypeId = 1;

  // Helper method to convert features list to string
  String _featuresListToString(dynamic features) {
    if (features == null) return '';
    if (features is String) return features;
    if (features is List) {
      return features.map((f) => f.toString()).join('\n');
    }
    return '';
  }

  // Helper method to convert string to features list
  List<String> _stringToFeaturesList(String text) {
    if (text.trim().isEmpty) return [];
    return text.split('\n').where((f) => f.trim().isNotEmpty).map((f) => f.trim()).toList();
  }

  @override
  void initState() {
    super.initState();
    final p = widget.pkg;
    _nameEnController = TextEditingController(text: p?.nameEn ?? '');
    _nameArController = TextEditingController(text: p?.nameAr ?? '');
    _descriptionEnController = TextEditingController(text: p?.descriptionEn ?? '');
    _descriptionArController = TextEditingController(text: p?.descriptionAr ?? '');
    _priceController = TextEditingController(text: p?.price.toString() ?? '');
    _durationController = TextEditingController(text: p?.durationMonths.toString() ?? '');
    _commissionController = TextEditingController(text: p?.commissionRate.toString() ?? '');
    _maxProductsController = TextEditingController(text: p?.maxProducts.toString() ?? '');
    _featuresEnController = TextEditingController(text: _featuresListToString(p?.featuresEn));
    _featuresArController = TextEditingController(text: _featuresListToString(p?.featuresAr));
    _isActive = p?.isActive ?? true;
    _isPopular = p?.isPopular ?? false;
    _vendorTypeId = p?.vendorTypeId ?? 1;
  }

  @override
  void dispose() {
    _nameEnController.dispose();
    _nameArController.dispose();
    _descriptionEnController.dispose();
    _descriptionArController.dispose();
    _priceController.dispose();
    _durationController.dispose();
    _commissionController.dispose();
    _maxProductsController.dispose();
    _featuresEnController.dispose();
    _featuresArController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.8,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(8),
                  topRight: Radius.circular(8),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.isEdit ? t('admin.editSubscriptionPackage') : t('admin.addSubscriptionPackage'),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: widget.onClose,
                  ),
                ],
              ),
            ),
            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Vendor Type
                      Text(t('admin.vendorType'), style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<int>(
                        value: _vendorTypeId,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        items: [
                          DropdownMenuItem(value: 1, child: Text(t('admin.seller'))),
                          DropdownMenuItem(value: 2, child: Text(t('admin.vendor'))),
                          DropdownMenuItem(value: 3, child: Text(t('admin.supplier'))),
                        ],
                        onChanged: (value) => setState(() => _vendorTypeId = value!),
                      ),
                      const SizedBox(height: 16),
                      
                      // Name fields
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(t('admin.nameEn'), style: TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _nameEnController,
                                  decoration: InputDecoration(
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  ),
                                  validator: (v) => v?.isEmpty == true ? t('admin.required') : null,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(t('admin.nameAr'), style: TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _nameArController,
                                  decoration: InputDecoration(
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  ),
                                  validator: (v) => v?.isEmpty == true ? t('admin.required') : null,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      
                      // Description fields
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(t('admin.descriptionEn'), style: TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _descriptionEnController,
                                  maxLines: 3,
                                  decoration: InputDecoration(
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(t('admin.descriptionAr'), style: TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _descriptionArController,
                                  maxLines: 3,
                                  decoration: InputDecoration(
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      
                      // Price and Duration
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(t('admin.price'), style: TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _priceController,
                                  keyboardType: TextInputType.number,
                                  decoration: InputDecoration(
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  ),
                                  validator: (v) => v?.isEmpty == true ? t('admin.required') : null,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(t('admin.durationMonths'), style: TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _durationController,
                                  keyboardType: TextInputType.number,
                                  decoration: InputDecoration(
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  ),
                                  validator: (v) => v?.isEmpty == true ? t('admin.required') : null,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      
                      // Commission and Max Products
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(t('admin.commissionRate'), style: TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _commissionController,
                                  keyboardType: TextInputType.number,
                                  decoration: InputDecoration(
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(t('admin.maxProducts'), style: TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _maxProductsController,
                                  keyboardType: TextInputType.number,
                                  decoration: InputDecoration(
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      
                      // Features fields
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(t('admin.featuresEn'), style: TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _featuresEnController,
                                  maxLines: 4,
                                  decoration: InputDecoration(
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    hintText: t('admin.enterFeaturesOnePerLine'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(t('admin.featuresAr'), style: TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _featuresArController,
                                  maxLines: 4,
                                  decoration: InputDecoration(
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    hintText: t('admin.enterFeaturesOnePerLine'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      
                      // Checkboxes
                      Row(
                        children: [
                          Expanded(
                            child: CheckboxListTile(
                              title: Text(t('admin.active')),
                              value: _isActive,
                              onChanged: (value) => setState(() => _isActive = value!),
                              controlAffinity: ListTileControlAffinity.leading,
                            ),
                          ),
                          Expanded(
                            child: CheckboxListTile(
                              title: Text(t('admin.popular')),
                              value: _isPopular,
                              onChanged: (value) => setState(() => _isPopular = value!),
                              controlAffinity: ListTileControlAffinity.leading,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: widget.onClose,
                    child: Text(t('admin.cancel')),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        final data = {
                          'vendor_type_id': _vendorTypeId,
                          'name_en': _nameEnController.text,
                          'name_ar': _nameArController.text,
                          'description_en': _descriptionEnController.text,
                          'description_ar': _descriptionArController.text,
                          'price': double.tryParse(_priceController.text) ?? 0,
                          'duration_months': int.tryParse(_durationController.text) ?? 1,
                          'commission_rate': double.tryParse(_commissionController.text) ?? 0,
                          'max_products': int.tryParse(_maxProductsController.text),
                          'features_en': _stringToFeaturesList(_featuresEnController.text),
                          'features_ar': _stringToFeaturesList(_featuresArController.text),
                          'is_active': _isActive ? 1 : 0,
                          'is_popular': _isPopular ? 1 : 0,
                        };
                        await widget.onSave(data);
                      }
                    },
                    child: Text(widget.isEdit ? t('admin.saveChanges') : t('admin.addPackage')),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
} 