import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../services/admin_service.dart';
import '../services/categories_service.dart';
import '../models/category.dart';
import '../widgets/draweradmin.dart';
import '../theme/app_theme.dart';
import '../viewmodels/dashboard_viewmodel.dart'; // For trWarn

class CategoriesView extends StatefulWidget {
  @override
  State<CategoriesView> createState() => _CategoriesViewState();
}

class _CategoriesViewState extends State<CategoriesView> {
  bool _isLoading = false;
  String? _error;
  List<Category> _categories = [];
  bool _showDialog = false;
  Category? _editCategory;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    
    try {
      final data = await AdminService.getAdminCategories();
      final categories = (data).map((e) => Category.fromJson(e)).toList();
      setState(() {
        _categories = categories;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _openAdd() {
    setState(() {
      _editCategory = null;
      _showDialog = true;
    });
  }

  void _openEdit(Category category) {
    setState(() {
      _editCategory = category;
      _showDialog = true;
    });
  }

  void _closeDialog() {
    setState(() {
      _showDialog = false;
      _editCategory = null;
    });
  }

  Future<void> _confirmDelete(BuildContext context, int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(trWarn('admin.deleteCategory')),
        content: Text(trWarn('admin.confirmDelete')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false), 
            child: Text(trWarn('common.cancel'))
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true), 
            child: Text(trWarn('admin.delete'))
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _deleteCategory(id);
    }
  }

  Future<void> _deleteCategory(int id) async {
    setState(() => _isLoading = true);
    try {
      await CategoriesService.deleteCategory(id);
      await _loadCategories();
    } catch (e) {
      setState(() => _error = e.toString());
    }
    setState(() => _isLoading = false);
  }

  Future<void> _reorderCategory(List<Category> categories, int index, int direction) async {
    final newCategories = List<Category>.from(categories);
    final targetIndex = index + direction;
    if (targetIndex < 0 || targetIndex >= newCategories.length) return;
    
    final temp = newCategories[index];
    newCategories[index] = newCategories[targetIndex];
    newCategories[targetIndex] = temp;
    
    setState(() => _isLoading = true);
    try {
      await CategoriesService.reorderCategories(newCategories.map((c) => c.category_id).toList());
      await _loadCategories();
    } catch (e) {
      setState(() => _error = e.toString());
    }
    setState(() => _isLoading = false);
  }

  Future<void> _saveCategory(Map<String, dynamic> categoryData) async {
    setState(() => _isLoading = true);
    try {
      if (_editCategory == null) {
        await CategoriesService.createCategory(categoryData);
      } else {
        await CategoriesService.updateCategory(_editCategory!.category_id, categoryData);
      }
      await _loadCategories();
      _closeDialog();
    } catch (e) {
      setState(() => _error = e.toString());
    }
    setState(() => _isLoading = false);
  }



  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    
    return Stack(
      children: [
        Scaffold(
          drawer: AdminDrawer(),
          appBar: AppBar(
            title: Text(trWarn('admin.categories')),
            backgroundColor: AppTheme.whiteColor,
            foregroundColor: AppTheme.primaryColor,
            elevation: 1,           
          ),
          body: _isLoading
              ? Center(child: CircularProgressIndicator(color: AppTheme.primaryColor))
              : _error != null
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.error_outline, size: 64, color: AppTheme.errorColor),
                          SizedBox(height: 16),
                          Text(
                            _error!,
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppTheme.errorColor),
                          ),
                          SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _loadCategories,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryColor,
                              foregroundColor: AppTheme.whiteColor,
                            ),
                            child: Text('common.retry'.tr()),
                          ),
                        ],
                      ),
                    )
                  : _categories.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.category_outlined, size: 64, color: AppTheme.darkColor.withOpacity(0.5)),
                              SizedBox(height: 16),
                              Text(
                                'admin.noCategoriesFound'.tr(),
                                style: TextStyle(
                                  color: AppTheme.darkColor.withOpacity(0.7),
                                  fontSize: 16,
                                ),
                              ),
                              SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: _openAdd,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.primaryColor,
                                  foregroundColor: AppTheme.whiteColor,
                                ),
                                child: Text('admin.addCategory'.tr()),
                              ),
                            ],
                          ),
                        )
                      : isMobile
                          ? ListView.separated(
                              padding: const EdgeInsets.all(16),
                              itemCount: _categories.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 12),
                              itemBuilder: (context, i) {
                                final category = _categories[i];
                                return Card(
                                  elevation: 2,
                                  color: AppTheme.whiteColor,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: ListTile(
                                    leading: CircleAvatar(
                                      backgroundColor: AppTheme.primaryColor,
                                      child: Text(
                                        category.name_ar![0].toUpperCase(),
                                        style: TextStyle(
                                          color: AppTheme.whiteColor,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    title: Text(
                                      category.name_ar??'',
                                      style: TextStyle(
                                        color: AppTheme.darkColor,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    subtitle: Text(
                                      category.description_ar ?? '',
                                      style: TextStyle(color: AppTheme.darkColor.withOpacity(0.7)),
                                    ),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: Icon(Icons.edit, color: AppTheme.primaryColor),
                                          onPressed: () => _openEdit(category),
                                        ),
                                        IconButton(
                                          icon: Icon(Icons.delete, color: AppTheme.errorColor),
                                          onPressed: () => _confirmDelete(context, category.category_id),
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
                                     label: Text('admin.name'.tr(), style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold)),
                                   ),
                                   DataColumn(
                                     label: Text('admin.description'.tr(), style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold)),
                                   ),
                                   DataColumn(
                                     label: Text('admin.actions'.tr(), style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold)),
                                   ),
                                ],
                                                                 rows: _categories.map((category) => DataRow(cells: [
                                   DataCell(Text(category.name_en, style: TextStyle(color: AppTheme.darkColor))),
                                   DataCell(Text(category.description_en ?? '-', style: TextStyle(color: AppTheme.darkColor))),
                                   DataCell(Row(
                                     children: [
                                       IconButton(
                                         icon: Icon(Icons.edit, color: AppTheme.primaryColor),
                                         onPressed: () => _openEdit(category),
                                       ),
                                       IconButton(
                                         icon: Icon(Icons.delete, color: AppTheme.errorColor),
                                         onPressed: () => _confirmDelete(context, category.category_id),
                                       ),
                                     ],
                                   )),
                                 ])).toList(),
                              ),
                            ),
          floatingActionButton: FloatingActionButton(
            onPressed: _openAdd,
            backgroundColor: AppTheme.primaryColor,
            foregroundColor: AppTheme.whiteColor,
            child: const Icon(Icons.add),
            tooltip: trWarn('admin.addCategory'),
          ),
        ),
        if (_showDialog)
          CategoryDialog(
            category: _editCategory,
            onClose: _closeDialog,
            onSave: (category) async {
                            try {
                if (_editCategory == null) {
                  await CategoriesService.createCategory(category);
                } else {
                 int id =_editCategory!.category_id;
                                                 // Ensure no 'id' in the data map
                  final data = Map<String, dynamic>.from(category);
               //   data.remove('id');
                  await CategoriesService.updateCategory(id  , data);
                }
                await _loadCategories();
                _closeDialog();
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
      ],
    );
  }

  Widget _buildBody(dynamic t, bool isMobile) {
    if (_isLoading) {
      return Center(child: CircularProgressIndicator());
    }
    
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error, size: 64, color: Colors.red),
            SizedBox(height: 16),
            Text('Error: $_error', style: TextStyle(color: Colors.red)),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadCategories,
              child: Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_categories.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.category, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(t('admin.noCategoriesFound')),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: _openAdd,
              child: Text(t('admin.addCategory')),
            ),
          ],
        ),
      );
    }

    if (isMobile) {
      return ListView.separated(
        padding: EdgeInsets.all(16),
        itemCount: _categories.length,
        separatorBuilder: (_, __) => SizedBox(height: 12),
        itemBuilder: (context, i) {
          final c = _categories[i];
          return _buildCategoryCard(c, i, t);
        },
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: [
          DataColumn(label: Text(t('admin.nameEn'))),
          DataColumn(label: Text(t('admin.nameAr'))),
          DataColumn(label: Text(t('admin.descriptionEn'))),
          DataColumn(label: Text(t('admin.descriptionAr'))),
          DataColumn(label: Text(t('admin.actions'))),
        ],
        rows: List.generate(_categories.length, (i) {
          final c = _categories[i];
          return DataRow(cells: [
            DataCell(Text(c.name_en)),
            DataCell(Text(c.name_ar ?? '-')),
            DataCell(Text(c.description_en ?? '-')),
            DataCell(Text(c.description_ar ?? '-')),
            DataCell(Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(Icons.edit, color: Colors.blue), 
                  onPressed: () => _openEdit(c)
                ),
                IconButton(
                  icon: Icon(Icons.delete, color: Colors.red), 
                  onPressed: () => _confirmDelete(context, c.category_id)
                ),
                IconButton(
                  icon: Icon(Icons.arrow_upward, color: Colors.grey), 
                  onPressed: i > 0 ? () => _reorderCategory(_categories, i, -1) : null
                ),
                IconButton(
                  icon: Icon(Icons.arrow_downward, color: Colors.grey), 
                  onPressed: i < _categories.length - 1 ? () => _reorderCategory(_categories, i, 1) : null
                ),
              ],
            )),
          ]);
        }),
      ),
    );
  }

  Widget _buildCategoryCard(Category category, int index, dynamic t) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.blue.shade50,
              Colors.white,
            ],
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.category, color: Colors.blue.shade700),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          category.name_en,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade800,
                          ),
                        ),
                        if (category.name_ar != null && category.name_ar!.isNotEmpty)
                          Text(
                            category.name_ar!,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                              fontFamily: 'Tajawal',
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              if (category.description_en != null && category.description_en!.isNotEmpty) ...[
                SizedBox(height: 12),
                Text(
                  category.description_en!,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
              if (category.description_ar != null && category.description_ar!.isNotEmpty) ...[
                SizedBox(height: 8),
                Text(
                  category.description_ar!,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade700,
                    fontFamily: 'Tajawal',
                  ),
                ),
              ],
              SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue.shade50,
                        foregroundColor: Colors.blue.shade700,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      icon: Icon(Icons.edit, size: 18),
                      label: Text(t('admin.edit'), style: TextStyle(fontSize: 12)),
                      onPressed: () => _openEdit(category),
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade50,
                        foregroundColor: Colors.red.shade700,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      icon: Icon(Icons.delete, size: 18),
                      label: Text(t('admin.delete'), style: TextStyle(fontSize: 12)),
                      onPressed: () => _confirmDelete(context, category.category_id),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey.shade100,
                        foregroundColor: Colors.grey.shade700,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      icon: Icon(Icons.arrow_upward, size: 18),
                      label: Text('Up', style: TextStyle(fontSize: 12)),
                      onPressed: index > 0 ? () => _reorderCategory(_categories, index, -1) : null,
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey.shade100,
                        foregroundColor: Colors.grey.shade700,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      icon: Icon(Icons.arrow_downward, size: 18),
                      label: Text('Down', style: TextStyle(fontSize: 12)),
                      onPressed: index < _categories.length - 1 ? () => _reorderCategory(_categories, index, 1) : null,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}

class CategoryDialog extends StatefulWidget {
  final Category? category;
  final VoidCallback onClose;
  final Future<void> Function(Map<String, dynamic>) onSave;
  
  const CategoryDialog({
    this.category, 
    required this.onClose, 
    required this.onSave
  });
  
  @override
  State<CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<CategoryDialog> {
  late TextEditingController _nameEnController;
  late TextEditingController _nameArController;
  late TextEditingController _descEnController;
  late TextEditingController _descArController;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _nameEnController = TextEditingController(text: widget.category?.name_en ?? '');
    _nameArController = TextEditingController(text: widget.category?.name_ar ?? '');
    _descEnController = TextEditingController(text: widget.category?.description_en ?? '');
    _descArController = TextEditingController(text: widget.category?.description_ar ?? '');
  }

  @override
  void dispose() {
    _nameEnController.dispose();
    _nameArController.dispose();
    _descEnController.dispose();
    _descArController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      widget.category == null ? t('admin.addCategory') : t('admin.editCategory'), 
                      style: Theme.of(context).textTheme.titleLarge
                    ),
                    IconButton(
                      icon: Icon(Icons.close), 
                      onPressed: widget.onClose
                    ),
                  ],
                ),
                SizedBox(height: 18),
                TextFormField(
                  controller: _nameEnController,
                  decoration: InputDecoration(
                    labelText: t('admin.nameEn'),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  validator: (v) => v == null || v.isEmpty ? t('admin.nameEnRequired') : null,
                ),
                SizedBox(height: 12),
                TextFormField(
                  controller: _nameArController,
                  decoration: InputDecoration(
                    labelText: t('admin.nameAr'),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  validator: (v) => v == null || v.isEmpty ? t('admin.nameArRequired') : null,
                ),
                SizedBox(height: 12),
                TextFormField(
                  controller: _descEnController,
                  decoration: InputDecoration(
                    labelText: t('admin.descriptionEn'),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  maxLines: 3,
                ),
                SizedBox(height: 12),
                TextFormField(
                  controller: _descArController,
                  decoration: InputDecoration(
                    labelText: t('admin.descriptionAr'),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  maxLines: 3,
                ),
                SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: widget.onClose, 
                      child: Text(t('common.cancel'))
                    ),
                    SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () async {
                        if (_formKey.currentState!.validate()) {
                          final data = {
                            'name_en': _nameEnController.text,
                            'name_ar': _nameArController.text,
                            'description_en': _descEnController.text,
                            'description_ar': _descArController.text,
                          };
                          await widget.onSave(data);
                        }
                      },
                      child: Text(widget.category == null ? t('common.add') : t('common.save')),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
} 