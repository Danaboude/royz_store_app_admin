import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../viewmodels/banners_cubit.dart';
import '../models/banner.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../widgets/draweradmin.dart';
import 'package:easy_localization/easy_localization.dart';
import '../theme/app_theme.dart';

class BannersView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => BannersCubit()..loadBanners(),
      child: const _BannersPage(),
    );
  }
}

class _BannersPage extends StatefulWidget {
  const _BannersPage();
  @override
  State<_BannersPage> createState() => _BannersPageState();
}

class _BannersPageState extends State<_BannersPage> {
  bool _showDialog = false;
  BannerModel? _editBanner;

  void _openAdd() {
    setState(() {
      _editBanner = null;
      _showDialog = true;
    });
  }

  void _openEdit(BannerModel banner) {
    setState(() {
      _editBanner = banner;
      _showDialog = true;
    });
  }

  void _closeDialog() {
    setState(() {
      _showDialog = false;
      _editBanner = null;
    });
  }

  void _confirmDelete(BuildContext context, int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('banners.deleteBanner'.tr()),
        content: Text('banners.confirmDelete'.tr()),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text('banners.cancel'.tr())),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: Text('banners.delete'.tr())),
        ],
      ),
    );
    if (confirmed == true) {
      context.read<BannersCubit>().deleteBanner(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    return Scaffold(
      drawer: AdminDrawer(),
      appBar: AppBar(
        title: Text('banners.banners'.tr()),
        backgroundColor: AppTheme.whiteColor,
        foregroundColor: AppTheme.primaryColor,
        elevation: 1,
        actions: [
          IconButton(
            icon: Icon(Icons.add, color: AppTheme.primaryColor),
            onPressed: _openAdd,
            tooltip: 'banners.addBanner'.tr(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          context.read<BannersCubit>().loadBanners();
        },
        child: BlocBuilder<BannersCubit, BannersState>(
          builder: (context, state) {
          if (state is BannersLoading) {
            return ListView.builder(
              itemCount: 8,
              itemBuilder: (context, i) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                child: Shimmer.fromColors(
                  baseColor: AppTheme.lightTheme.colorScheme.surface,
                  highlightColor: AppTheme.lightTheme.colorScheme.surface,
                  child: Container(
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppTheme.whiteColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            );
          } else if (state is BannersError) {
            return Center(child: Text(state.message, style: TextStyle(color: AppTheme.errorColor)));
          } else if (state is BannersLoaded) {
            final banners = state.banners;
            if (banners.isEmpty) {
              return Center(child: Text('banners.noBannersFound'.tr(), style: TextStyle(color: AppTheme.darkColor)));
            }
            if (isMobile) {
              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: banners.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, i) {
                  final b = banners[i];
                  return Card(
                    elevation: 2,
                    color: AppTheme.whiteColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: CachedNetworkImage(
                        imageUrl: b.imageUrl,
                        width: 80, height: 60, fit: BoxFit.cover,
                        placeholder: (context, url) => Shimmer.fromColors(
                          baseColor: AppTheme.lightTheme.colorScheme.surface,
                          highlightColor: AppTheme.lightTheme.colorScheme.surface,
                          child: Container(
                            width: 80, height: 60,
                            decoration: BoxDecoration(
                              color: AppTheme.whiteColor,
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) => Icon(Icons.broken_image, color: AppTheme.errorColor),
                        fadeInDuration: Duration(milliseconds: 500),
                      ),
                      title: Text('${'banners.link'.tr()}: ${b.link ?? '-'}', style: TextStyle(color: AppTheme.darkColor)),
                      subtitle: Row(
                        children: [
                          Flexible(child: Text('${'banners.isActive'.tr()}: ', overflow: TextOverflow.ellipsis, style: TextStyle(color: AppTheme.darkColor))),
                          Icon(b.isActive ? Icons.check_circle : Icons.cancel, color: b.isActive ? AppTheme.successColor : AppTheme.errorColor),
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(Icons.edit, color: AppTheme.primaryColor), 
                            onPressed: () => _openEdit(b)
                          ),
                          IconButton(
                            icon: Icon(Icons.delete, color: AppTheme.errorColor), 
                            onPressed: () => _confirmDelete(context, b.id)
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            }
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: [
                  DataColumn(label: Text('banners.imageUrl'.tr(), style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('banners.link'.tr(), style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('banners.isActive'.tr(), style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('banners.actions'.tr(), style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold))),
                ],
                rows: banners.map((b) => DataRow(cells: [
                  DataCell(CachedNetworkImage(
                    imageUrl: b.imageUrl,
                    width: 80, height: 60, fit: BoxFit.cover,
                    placeholder: (context, url) => Shimmer.fromColors(
                      baseColor: AppTheme.lightTheme.colorScheme.surface,
                      highlightColor: AppTheme.lightTheme.colorScheme.surface,
                      child: Container(
                        width: 80, height: 60,
                        decoration: BoxDecoration(
                          color: AppTheme.whiteColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    errorWidget: (context, url, error) => Icon(Icons.broken_image, color: AppTheme.errorColor),
                    fadeInDuration: Duration(milliseconds: 500),
                  )),
                  DataCell(Text(b.link ?? '-', style: TextStyle(color: AppTheme.darkColor))),
                  DataCell(Icon(b.isActive ? Icons.check_circle : Icons.cancel, color: b.isActive ? AppTheme.successColor : AppTheme.errorColor)),
                  DataCell(Row(
                    children: [
                      IconButton(icon: Icon(Icons.edit, color: AppTheme.primaryColor), onPressed: () => _openEdit(b)),
                      IconButton(icon: Icon(Icons.delete, color: AppTheme.errorColor), onPressed: () => _confirmDelete(context, b.id)),
                    ],
                  )),
                ])).toList(),
              ),
            );
          }
          return const SizedBox.shrink();
        },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAdd,
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: AppTheme.whiteColor,
        child: const Icon(Icons.add),
        tooltip: 'banners.addBanner'.tr(),
      ),
      // Add/Edit Modal
      persistentFooterButtons: [
        if (_showDialog)
          BannerDialog(
            banner: _editBanner,
            onClose: _closeDialog,
            onSave: (banner) async {
              if (_editBanner == null) {
                await context.read<BannersCubit>().addBanner(banner);
              } else {
                await context.read<BannersCubit>().editBanner(banner);
              }
              _closeDialog();
            },
          ),
      ],
    );
  }
}

class BannerDialog extends StatefulWidget {
  final BannerModel? banner;
  final VoidCallback onClose;
  final Future<void> Function(BannerModel) onSave;
  const BannerDialog({this.banner, required this.onClose, required this.onSave});
  @override
  State<BannerDialog> createState() => _BannerDialogState();
}

class _BannerDialogState extends State<BannerDialog> {
  late TextEditingController _imageUrlController;
  late TextEditingController _linkController;
  late TextEditingController _orderController;
  bool _isActive = true;
  File? _pickedImage;
  bool _isUploading = false;

  // Validation states
  bool _isImageUrlValid = true;
  bool _isLinkValid = true;
  String _imageUrlError = '';
  String _linkError = '';
  
  // URL validation functions
  bool _isValidUrl(String url) {
    if (url.isEmpty) return true; // Allow empty URLs
    try {
      final uri = Uri.parse(url);
      return uri.hasScheme && (uri.scheme == 'http' || uri.scheme == 'https');
    } catch (e) {
      return false;
    }
  }
  
  bool _isValidImageUrl(String url) {
    if (url.isEmpty) return false; // Image URL is required
    if (!_isValidUrl(url)) return false;
    
    // Check if it's a valid image URL by extension
    final lowerUrl = url.toLowerCase();
    final validImageExtensions = ['.jpg', '.jpeg', '.png', '.gif', '.webp', '.bmp', '.svg'];
    return validImageExtensions.any((ext) => lowerUrl.contains(ext)) || 
           lowerUrl.contains('image') ||
           lowerUrl.contains('img');
  }
  
  void _validateImageUrl(String value) {
    setState(() {
      if (value.isEmpty) {
        _isImageUrlValid = false;
        _imageUrlError = 'Image URL is required';
      } else if (!_isValidImageUrl(value)) {
        _isImageUrlValid = false;
        _imageUrlError = 'Please enter a valid image URL (http/https with image extension)';
      } else {
        _isImageUrlValid = true;
        _imageUrlError = '';
      }
    });
  }
  
  void _validateLink(String value) {
    setState(() {
      if (value.isNotEmpty && !_isValidUrl(value)) {
        _isLinkValid = false;
        _linkError = 'Please enter a valid URL (http/https)';
      } else {
        _isLinkValid = true;
        _linkError = '';
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _imageUrlController = TextEditingController(text: widget.banner?.imageUrl ?? '');
    _linkController = TextEditingController(text: widget.banner?.link ?? '');
    _orderController = TextEditingController(text: widget.banner?.order?.toString() ?? '');
    _isActive = widget.banner?.isActive ?? true;
    
    // Add listeners for real-time validation
    _imageUrlController.addListener(() {
      _validateImageUrl(_imageUrlController.text);
    });
    _linkController.addListener(() {
      _validateLink(_linkController.text);
    });
    
    // Initial validation
    _validateImageUrl(_imageUrlController.text);
    _validateLink(_linkController.text);
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (pickedFile != null) {
      setState(() {
        _pickedImage = File(pickedFile.path);
        _isUploading = true;
      });
      final url = await context.read<BannersCubit>().uploadBannerImage(_pickedImage!);
      setState(() {
        _imageUrlController.text = url ?? '';
        _isUploading = false;
      });
    }
  }

  @override
  void dispose() {
    _imageUrlController.dispose();
    _linkController.dispose();
    _orderController.dispose();
    super.dispose();
  }
  
  void _clearValidationErrors() {
    setState(() {
      _isImageUrlValid = true;
      _isLinkValid = true;
      _imageUrlError = '';
      _linkError = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppTheme.whiteColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(widget.banner == null ? 'banners.addBanner'.tr() : 'banners.editBanner'.tr(), style: Theme.of(context).textTheme.titleLarge),
                  IconButton(
                    icon: const Icon(Icons.close), 
                    onPressed: () {
                      _clearValidationErrors();
                      widget.onClose();
                    }
                  ),
                ],
              ),
              const SizedBox(height: 18),
              GestureDetector(
                onTap: _isUploading ? null : _pickImage,
                child: _isUploading
                    ? const Center(child: CircularProgressIndicator())
                    : (_imageUrlController.text.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: CachedNetworkImage(
                              imageUrl: _imageUrlController.text,
                              width: 200,
                              height: 80,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Shimmer.fromColors(
                                baseColor: AppTheme.lightTheme.colorScheme.surface,
                                highlightColor: AppTheme.lightTheme.colorScheme.surface,
                                child: Container(
                                  width: 200,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    color: AppTheme.whiteColor,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                              errorWidget: (context, url, error) => const Icon(Icons.broken_image),
                              fadeInDuration: Duration(milliseconds: 500),
                            ),
                          )
                        : Container(
                            width: 200,
                            height: 80,
                            decoration: BoxDecoration(
                              color: AppTheme.lightTheme.colorScheme.surface,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(Icons.add_a_photo, size: 32, color: AppTheme.darkColor),
                          )),
              ),
              const SizedBox(height: 18),
              // Validation status indicator
              if (!_isImageUrlValid || !_isLinkValid)
                Container(
                  padding: EdgeInsets.all(12),
                  margin: EdgeInsets.only(bottom: 16),
                                      decoration: BoxDecoration(
                      color: AppTheme.errorColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppTheme.errorColor),
                    ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.error_outline, color: AppTheme.errorColor, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Please fix the following errors:',
                            style: TextStyle(
                              color: AppTheme.errorColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      if (!_isImageUrlValid) ...[
                        SizedBox(height: 4),
                        Text('• $_imageUrlError', style: TextStyle(color: AppTheme.errorColor, fontSize: 12)),
                      ],
                      if (!_isLinkValid) ...[
                        SizedBox(height: 4),
                        Text('• $_linkError', style: TextStyle(color: AppTheme.errorColor, fontSize: 12)),
                      ],
                    ],
                  ),
                )
              else if (_imageUrlController.text.isNotEmpty)
               SizedBox(),
              TextField(
                controller: _imageUrlController,
                decoration: InputDecoration(
                  labelText: 'banners.imageUrl'.tr(),
                  hintText: 'Enter image URL (http/https with image extension)',
                  prefixIcon: Icon(Icons.image),
                  errorText: _imageUrlError.isNotEmpty ? _imageUrlError : null,
                  errorStyle: TextStyle(color: AppTheme.errorColor, fontSize: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: _isImageUrlValid ? AppTheme.darkColor.withOpacity(0.3) : AppTheme.errorColor),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: _isImageUrlValid ? AppTheme.darkColor.withOpacity(0.3) : AppTheme.errorColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: _isImageUrlValid ? AppTheme.primaryColor : AppTheme.errorColor),
                  ),
                ),
                onChanged: (value) {
                  _validateImageUrl(value);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _linkController,
                decoration: InputDecoration(
                  labelText: 'banners.link'.tr(),
                  hintText: 'Enter banner link (optional - http/https)',
                  prefixIcon: Icon(Icons.link),
                  errorText: _linkError.isNotEmpty ? _linkError : null,
                  errorStyle: TextStyle(color: AppTheme.errorColor, fontSize: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: _isLinkValid ? AppTheme.darkColor.withOpacity(0.3) : AppTheme.errorColor),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: _isLinkValid ? AppTheme.darkColor.withOpacity(0.3) : AppTheme.errorColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: _isLinkValid ? AppTheme.primaryColor : AppTheme.errorColor),
                  ),
                ),
                onChanged: (value) {
                  _validateLink(value);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _orderController,
                decoration: InputDecoration(
                  labelText: 'banners.order'.tr(),
                  hintText: 'Enter display order (positive number)',
                  prefixIcon: Icon(Icons.sort),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: AppTheme.darkColor.withOpacity(0.3)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: AppTheme.primaryColor),
                  ),
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  // Validate order field
                  final order = int.tryParse(value);
                  if (value.isNotEmpty && (order == null || order <= 0)) {
                    // Show error in SnackBar
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Order must be a positive number'),
                        backgroundColor: AppTheme.warningColor,
                        duration: Duration(seconds: 2),
                      ),
                    );
                  }
                },
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.darkColor.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Checkbox(
                      value: _isActive,
                      onChanged: (val) => setState(() => _isActive = val ?? true),
                      activeColor: AppTheme.successColor,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'banners.isActive'.tr(),
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            'Banner will be visible on the homepage',
                            style: TextStyle(color: AppTheme.darkColor, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () {
                      _clearValidationErrors();
                      widget.onClose();
                    }, 
                    child: Text('banners.cancel'.tr())
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: (_isUploading || !_isImageUrlValid || !_isLinkValid)
                        ? null
                        : () async {
                            // Final validation before saving
                            if (!_isImageUrlValid) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(_imageUrlError),
                                  backgroundColor: AppTheme.errorColor,
                                ),
                              );
                              return;
                            }
                            
                            if (!_isLinkValid) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(_linkError),
                                  backgroundColor: AppTheme.errorColor,
                                ),
                              );
                              return;
                            }
                            
                            if (_orderController.text.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('banners.order'.tr() + ' is required'),
                                  backgroundColor: AppTheme.errorColor,
                                ),
                              );
                              return;
                            }
                            
                            final order = int.tryParse(_orderController.text);
                            if (order == null || order <= 0) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Order must be a positive number'),
                                  backgroundColor: AppTheme.errorColor,
                                ),
                              );
                              return;
                            }
                            
                            final banner = BannerModel(
                              id: widget.banner?.id ?? 0,
                              imageUrl: _imageUrlController.text.trim(),
                              link: _linkController.text.trim().isEmpty ? null : _linkController.text.trim(),
                              order: order,
                              isActive: _isActive,
                              createdAt: widget.banner?.createdAt,
                              updatedAt: widget.banner?.updatedAt,
                            );
                            await widget.onSave(banner);
                          },
                    child: Text('banners.save'.tr()),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
} 