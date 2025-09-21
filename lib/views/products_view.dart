import 'package:ecommerce_mobile_royz_admin/widgets/product_card.dart';
import 'package:ecommerce_mobile_royz_admin/widgets/product_dialog.dart';
import 'package:flutter/material.dart';
import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import '../viewmodels/products_cubit.dart';
import '../models/product.dart';
import 'package:file_picker/file_picker.dart';
import '../widgets/draweradmin.dart';
import 'package:shimmer/shimmer.dart';
import 'product_detail_view.dart';
import '../services/admin_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../theme/app_theme.dart';
import '../viewmodels/dashboard_viewmodel.dart'; // For trWarn function

class ProductsView extends StatelessWidget {
  const ProductsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProductsCubit()..loadProducts(),
      child: const _ProductsPage(),
    );
  }
}

class _ProductsPage extends StatefulWidget {
  const _ProductsPage();
  @override
  State<_ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<_ProductsPage> {
  final TextEditingController _searchController = TextEditingController();
  bool _isImporting = false;
  bool _isExporting = false;

  Future<void> _showImportDialog() async {
    final t = context.tr;
    FilePickerResult? result;
    String? error;
    bool success = false;
    bool isDownloading = false;
    setState(() => _isImporting = true);
    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              title: Text(t('importDialogTitle')),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Download Template Section
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.lightInfoColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppTheme.lightInfoColor.withOpacity(0.5),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.download,
                              color: AppTheme.infoColor,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              t('admin.import.downloadTemplate') ??
                                  'Download Template',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          t('admin.import.templateHint') ??
                              'Download the Excel template to see the required format',
                          style: TextStyle(
                            color: AppTheme.darkColor.withOpacity(0.6),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: isDownloading
                                ? null
                                : () async {
                                    try {
                                      setState(() => isDownloading = true);
                                      await _downloadTemplate();
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              t(
                                                    'admin.import.templateDownloaded',
                                                  ) ??
                                                  'Template downloaded successfully!',
                                            ),
                                            backgroundColor:
                                                AppTheme.successColor,
                                          ),
                                        );
                                      }
                                    } catch (e) {
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              t('admin.import.templateError') ??
                                                  'Failed to download template',
                                            ),
                                            backgroundColor:
                                                AppTheme.errorColor,
                                          ),
                                        );
                                      }
                                    } finally {
                                      setState(() => isDownloading = false);
                                    }
                                  },
                            icon: isDownloading
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppTheme.whiteColor,
                                    ),
                                  )
                                : const Icon(
                                    Icons.download,
                                    color: AppTheme.infoColor,
                                  ),
                            label: Text(
                              isDownloading
                                  ? (t('admin.import.downloading') ??
                                        'Downloading...')
                                  : (t('admin.import.downloadTemplate') ??
                                        'Download Template'),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.infoColor,
                              foregroundColor: AppTheme.whiteColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Upload File Section
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.lightSuccessColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppTheme.lightSuccessColor.withOpacity(0.5),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.upload_file,
                              color: AppTheme.successColor,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              t('admin.import.uploadFile') ?? 'Upload File',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          t('admin.import.supportedFormats') ??
                              'Supported formats: .xlsx, .xls',
                          style: TextStyle(
                            color: AppTheme.darkColor.withOpacity(0.6),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            icon: const Icon(
                              Icons.upload_file,
                              color: AppTheme.successColor,
                            ),
                            label: Text(t('importSelectFile')),
                            onPressed: () async {
                              result = await FilePicker.platform.pickFiles(
                                type: FileType.custom,
                                allowedExtensions: ['xlsx', 'xls'],
                              );
                              setState(() {});
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.successColor,
                              foregroundColor: AppTheme.whiteColor,
                            ),
                          ),
                        ),
                        if (result != null) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppTheme.lightSuccessColor.withOpacity(
                                0.2,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.check_circle,
                                  color: AppTheme.successColor,
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    result!.files.single.name,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.successColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (error != null) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppTheme.lightErrorColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: AppTheme.lightErrorColor.withOpacity(
                                  0.3,
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.error,
                                  color: AppTheme.errorColor,
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    error!,
                                    style: TextStyle(
                                      color: AppTheme.errorColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(t('common.cancel')),
                ),
                ElevatedButton(
                  onPressed: result == null
                      ? null
                      : () async {
                          try {
                            final file = result!.files.single;
                            final bytes = file.bytes;
                            if (bytes == null) throw Exception('No file data');
                            await context
                                .read<ProductsCubit>()
                                .importProductsFromExcel(bytes);
                            success = true;
                            error = null;
                          } catch (e) {
                            error = t('importError');
                            success = false;
                          }
                          setState(() {});
                          if (success) {
                            if (context.mounted) {
                              Navigator.of(context).pop();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(t('importSuccess')),
                                  backgroundColor: AppTheme.successColor,
                                ),
                              );
                            }
                          }
                        },
                  child: Text(t('import')),
                ),
              ],
            );
          },
        );
      },
    );
    setState(() => _isImporting = false);
  }

  Future<void> _downloadTemplate() async {
    try {
      final response = await AdminService.downloadExcelTemplate();
      // Save the file to downloads
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/products-template.xlsx');
      await file.writeAsBytes(response);

      // Show success message
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Template saved to: ${file.path}'),
            backgroundColor: AppTheme.successColor,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      throw Exception('Failed to download template: $e');
    }
  }

  Future<void> _handleExport() async {
    final t = context.tr;
    if (!mounted) return;

    setState(() => _isExporting = true);

    try {
      // Get the Excel file bytes from the backend
      final bytes = await context.read<ProductsCubit>().exportProductsToExcel();

      if (!mounted) return;

      if (bytes != null && bytes.isNotEmpty) {
        // Save file to device downloads folder
        final directory = await getApplicationDocumentsDirectory();
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final fileName = 'products_export_$timestamp.xlsx';
        final file = File('${directory.path}/$fileName');
        await file.writeAsBytes(bytes);

        // Show dialog asking if user wants to share the file
        if (mounted) {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: Text(t('exportSuccessful')),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t('fileSavedSuccessfully')),
                  SizedBox(height: 8),
                  Text(t('fileName') + ': $fileName'),
                  SizedBox(height: 8),
                  Text(t('shareFilePrompt')),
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
                          '${t('exportSuccess')} - ' +
                              t('fileSavedAs') +
                              ': $fileName',
                        ),
                        backgroundColor: AppTheme.successColor,
                        duration: const Duration(seconds: 3),
                      ),
                    );
                  },
                  child: Text(t('noThanks')),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    _shareFile(file, fileName);
                  },
                  child: Text(t('shareFile')),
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
        text: 'Products Export - $fileName',
        subject: 'Products Export from Admin App',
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

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    final theme = Theme.of(context);
    final isAdmin = true; // TODO: Replace with real admin check
    final bgColor = AppTheme.lightTheme.colorScheme.surface;
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text(
          t('products'),
          style: theme.textTheme.titleLarge?.copyWith(
            color: AppTheme.primaryColor,
          ),
        ),
        backgroundColor: AppTheme.whiteColor,
        elevation: 0.5,
        iconTheme: IconThemeData(color: AppTheme.primaryColor),
        actions: [
          if (isAdmin) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.successColor,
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
                    : Icon(
                        Icons.download,
                        size: 20,
                        color: AppTheme.whiteColor,
                      ),
                label: Text(t('export')),
                onPressed: _isExporting ? null : _handleExport,
              ),
            ),
          ],
        ],
      ),
      drawer: AdminDrawer(),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.primaryColor,
        onPressed: () async {
          final result = await showDialog<Map<String, dynamic>>(
            context: context,
            builder: (context) => ProductDialog(),
          );
          if (result != null) {
            context.read<ProductsCubit>().createProduct(result);
          }
        },
        child: Icon(Icons.add, color: AppTheme.whiteColor),
        tooltip: t('admin.addProduct'),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          context.read<ProductsCubit>().loadProducts();
        },
        child: BlocBuilder<ProductsCubit, ProductsState>(
          builder: (context, state) {
            if (state is ProductsLoading) {
              return ListView.builder(
                itemCount: 8,
                itemBuilder: (context, i) => Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 16,
                  ),
                  child: Shimmer.fromColors(
                    baseColor: AppTheme.darkColor.withOpacity(0.3),
                    highlightColor: AppTheme.darkColor.withOpacity(0.1),
                    child: Container(
                      height: 90,
                      decoration: BoxDecoration(
                        color: AppTheme.whiteColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              );
            } else if (state is ProductsError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      color: AppTheme.errorColor,
                      size: 48,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      t('admin.errorLoadingProducts'),
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: AppTheme.errorColor,
                      ),
                    ),
                  ],
                ),
              );
            } else if (state is ProductsLoaded) {
              final List<Product> products = state.products;
              final isWide = MediaQuery.of(context).size.width > 700;
              if (products.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.inventory_2_outlined,
                        color: AppTheme.darkColor.withOpacity(0.4),
                        size: 64,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        t('admin.noProducts'),
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: AppTheme.darkColor.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                );
              }
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final isMobile = constraints.maxWidth < 600;
                        return Column(
                          children: [
                            // Search field
                            TextField(
                              controller: _searchController,
                              onSubmitted: (value) {
                                context.read<ProductsCubit>().searchProducts(
                                  value,
                                );
                              },
                              decoration: InputDecoration(
                                prefixIcon: Icon(
                                  Icons.search,
                                  color: AppTheme.primaryColor,
                                ),
                                hintText: t('admin.searchProducts'),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 0,
                                  horizontal: 12,
                                ),
                              ),
                            ),
                            if (isMobile) const SizedBox(height: 12),
                            // Toggle button
                            SizedBox(
                              width: isMobile ? double.infinity : null,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: state.showDeleted
                                      ? AppTheme.errorColor.withOpacity(0.1)
                                      : AppTheme.successColor.withOpacity(0.1),
                                  foregroundColor: state.showDeleted
                                      ? AppTheme.errorColor
                                      : AppTheme.successColor,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: isMobile ? 16 : 12,
                                    vertical: isMobile ? 12 : 8,
                                  ),
                                ),
                                icon: Icon(
                                  state.showDeleted
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                ),
                                label: Text(
                                  state.showDeleted
                                      ? t('admin.showActiveProducts')
                                      : t('admin.showDeletedProducts'),
                                  style: TextStyle(
                                    fontSize: isMobile ? 14 : 12,
                                  ),
                                ),
                                onPressed: () {
                                  context
                                      .read<ProductsCubit>()
                                      .toggleShowDeleted();
                                },
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final screenWidth = constraints.maxWidth;
                        final crossAxisCount = screenWidth > 1200
                            ? 4
                            : screenWidth > 900
                            ? 3
                            : screenWidth > 600
                            ? 2
                            : 1;
                        final childAspectRatio = screenWidth > 900
                            ? 2.8
                            : screenWidth > 600
                            ? 2.2
                            : 1.9;
                        final padding = screenWidth < 600 ? 8.0 : 16.0;
                        final spacing = screenWidth < 600 ? 8.0 : 16.0;

                        return GridView.builder(
                          padding: EdgeInsets.all(padding),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: crossAxisCount,
                                crossAxisSpacing: spacing,
                                mainAxisSpacing: spacing,
                                childAspectRatio: childAspectRatio,
                              ),
                          itemCount: products.length,
                          itemBuilder: (context, index) {
                            final product = products[index];
                            return ProductCard(
                              product: product,
                              showDeleted: state.showDeleted,
                              onEdit: () async {
                                final result =
                                    await showDialog<Map<String, dynamic>>(
                                      context: context,
                                      builder: (context) => ProductDialog(
                                        product: {
                                          'productId': product.productId,
                                          'name': product.name,
                                          'description': product.description,
                                          'price': product.price,
                                          'stock': product.stock,
                                          'image_url': product.imageUrl,
                                          'video_url': product.imageUrl,
                                          'category_id': product.categoryId,
                                          'vendor_id': product.vendorId,
                                          'is_best_selling':
                                              product.isBestSelling,
                                          'is_new': product.isNew,
                                          'final_price': product.finalPrice,
                                        },
                                      ),
                                    );
                                if (result != null) {
                                  context.read<ProductsCubit>().updateProduct(
                                    product.productId,
                                    result,
                                  );
                                }
                              },
                              onDelete: () {
                                context.read<ProductsCubit>().deleteProduct(
                                  product.productId,
                                );
                              },
                              onRestore: () async {
                                try {
                                  // Show loading feedback
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Row(
                                        children: [
                                          SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: AppTheme.whiteColor,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Text('Restoring product...'),
                                        ],
                                      ),
                                      backgroundColor: AppTheme.infoColor,
                                      duration: const Duration(seconds: 1),
                                    ),
                                  );

                                  // Perform restore operation
                                  await context
                                      .read<ProductsCubit>()
                                      .restoreProduct(product.productId);

                                  // Show success message after a short delay to ensure state is updated
                                  await Future.delayed(
                                    const Duration(milliseconds: 500),
                                  );

                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Product "${product.name}" restored successfully!',
                                        ),
                                        backgroundColor: AppTheme.successColor,
                                        duration: const Duration(seconds: 3),
                                      ),
                                    );
                                  }
                                } catch (e) {
                                  // Show error message
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Failed to restore product: ${e.toString()}',
                                        ),
                                        backgroundColor: AppTheme.errorColor,
                                        duration: const Duration(seconds: 3),
                                      ),
                                    );
                                  }
                                }
                              },
                              onView: () {
                                Navigator.of(context).push(
                                  PageRouteBuilder(
                                    pageBuilder: (_, __, ___) =>
                                        ProductDetailView(product: product),
                                    transitionsBuilder: (_, anim, __, child) =>
                                        FadeTransition(
                                          opacity: anim,
                                          child: child,
                                        ),
                                  ),
                                );
                              },
                            );
                          },
                        );
                      },
                    ),
                  ),
                  if (state.totalPages > 1)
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
                            onPressed: state.currentPage > 1
                                ? () => context.read<ProductsCubit>().goToPage(
                                    state.currentPage - 1,
                                  )
                                : null,
                          ),
                          Text(
                            '${state.currentPage} / ${state.totalPages}',
                            style: TextStyle(color: AppTheme.darkColor),
                          ),
                          IconButton(
                            icon: Icon(
                              Icons.chevron_right,
                              color: AppTheme.primaryColor,
                            ),
                            onPressed: state.currentPage < state.totalPages
                                ? () => context.read<ProductsCubit>().goToPage(
                                    state.currentPage + 1,
                                  )
                                : null,
                          ),
                        ],
                      ),
                    ),
                ],
              );
            }
            // Show loader while loading or if state is not handled
            return Center(
              child: CircularProgressIndicator(color: AppTheme.primaryColor),
            );
          },
        ),
      ),
    );
  }
}
