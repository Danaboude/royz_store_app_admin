import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:ecommerce_mobile_royz_admin/services/admin_service.dart';
import 'package:ecommerce_mobile_royz_admin/services/categories_service.dart';
import 'package:ecommerce_mobile_royz_admin/models/category.dart';
import 'package:ecommerce_mobile_royz_admin/viewmodels/dashboard_viewmodel.dart';
import 'package:ecommerce_mobile_royz_admin/viewmodels/products_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shimmer/shimmer.dart';

class ProductDialog extends StatefulWidget {
  final Map<String, dynamic>? product;
  const ProductDialog({super.key, this.product});

  @override
  State<ProductDialog> createState() => _ProductDialogState();
}

class _ProductDialogState extends State<ProductDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descController;
  late TextEditingController _priceController;
  late TextEditingController _stockController;
  late TextEditingController _imageUrlController;
  late TextEditingController _videoUrlController;
  late TextEditingController _originalPriceController;
  late TextEditingController _discountPercentageController;
  late TextEditingController _discountStartDateController;
  late TextEditingController _discountEndDateController;

  File? _pickedImage;
  File? _pickedVideo;
  bool _isLoading = false;
  bool _isUploadingImage = false;
  bool _isUploadingVideo = false;
  String? _uploadedImageUrl;
  String? _uploadedVideoUrl;
  bool _showImageDeleteConfirm = false;
  bool _showVideoDeleteConfirm = false;
  List<Map<String, dynamic>> _existingMedia = [];
  bool _isLoadingMedia = false;
  List<int> _deletedMediaIds = [];

  // Special categories
  bool _isNew = false;
  bool _isBestSelling = false;
  bool _isDealOffer = false;

  // New media management
  List<Map<String, dynamic>> _newImages = [];
  List<Map<String, dynamic>> _newVideos = [];
  bool _showImageUrlInput = false;
  bool _showVideoUrlInput = false;
  String _newImageUrl = '';
  String _newVideoUrl = '';

  // Categories
  List<Category> _categories = [];
  bool _isLoadingCategories = false;
  int? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _loadInitialData();
  }

  void _initializeControllers() {
    _nameController = TextEditingController(
      text: widget.product?['name'] ?? '',
    );
    _descController = TextEditingController(
      text: widget.product?['description'] ?? '',
    );
    _priceController = TextEditingController(
      text: widget.product?['price']?.toString() ?? '',
    );
    _stockController = TextEditingController(
      text: widget.product?['stock']?.toString() ?? '',
    );
    _imageUrlController = TextEditingController(
      text: widget.product?['image_url'] ?? '',
    );
    _videoUrlController = TextEditingController(
      text: widget.product?['video_url'] ?? '',
    );
    _originalPriceController = TextEditingController(
      text: widget.product?['original_price']?.toString() ?? '',
    );
    _discountPercentageController = TextEditingController(
      text: widget.product?['discount_percentage']?.toString() ?? '',
    );
    _discountStartDateController = TextEditingController(
      text: widget.product?['discount_start_date'] ?? '',
    );
    _discountEndDateController = TextEditingController(
      text: widget.product?['discount_end_date'] ?? '',
    );

    _uploadedImageUrl = widget.product?['image_url'];
    _uploadedVideoUrl = widget.product?['video_url'];

    // Initialize special categories
    _isNew = widget.product?['is_new'] ?? false;
    _isBestSelling = widget.product?['is_best_selling'] ?? false;
    _isDealOffer = widget.product?['is_deal_offer'] ?? false;
    _selectedCategoryId = widget.product?['category_id'];
  }

  Future<void> _loadInitialData() async {
    if (widget.product != null && widget.product!['productId'] != null) {
      await _loadExistingMedia();
    }
    await _loadCategories();
  }

  Future<void> _loadExistingMedia() async {
    if (widget.product == null || widget.product!['productId'] == null) return;

    setState(() {
      _isLoadingMedia = true;
    });

    try {
      final media = await AdminService.getProductMedia(
        widget.product!['productId'],
      );
      setState(() {
        _existingMedia = media;
        _isLoadingMedia = false;
      });
    } catch (e) {
            setState(() {
        _isLoadingMedia = false;
      });
    }
  }

  Future<void> _loadCategories() async {
    setState(() {
      _isLoadingCategories = true;
    });

    try {
      final categories = await CategoriesService.getCategories();
      setState(() {
        _categories = categories;
        _isLoadingCategories = false;
      });
    } catch (e) {
            setState(() {
        _isLoadingCategories = false;
      });
    }
  }

  void _removeImage() {
    setState(() {
      _pickedImage = null;
      _uploadedImageUrl = null;
      _imageUrlController.clear();
    });
  }

  void _removeVideo() {
    setState(() {
      _pickedVideo = null;
      _uploadedVideoUrl = null;
      _videoUrlController.clear();
    });
  }

  Future<void> _removeExistingMedia(Map<String, dynamic> media) async {
    try {
      final success = await AdminService.deleteProductMedia(media['id']);
      if (success) {
        setState(() {
          _existingMedia.removeWhere((m) => m['id'] == media['id']);
          _deletedMediaIds.add(media['id']);
        });

        // If this was the main image, clear it from the form
        if (media['url'] == _uploadedImageUrl ||
            media['url'] == _imageUrlController.text) {
          setState(() {
            _uploadedImageUrl = null;
            _imageUrlController.clear();
          });
        }
      }
    } catch (e) {
          }
  }

  void _showImageDeleteDialog() {
    setState(() {
      _showImageDeleteConfirm = true;
    });
  }

  void _showVideoDeleteDialog() {
    setState(() {
      _showVideoDeleteConfirm = true;
    });
  }

  void _confirmImageDelete() {
    _removeImage();
    setState(() {
      _showImageDeleteConfirm = false;
    });
  }

  void _confirmVideoDelete() {
    _removeVideo();
    setState(() {
      _showVideoDeleteConfirm = false;
    });
  }

  void _cancelImageDelete() {
    setState(() {
      _showImageDeleteConfirm = false;
    });
  }

  void _cancelVideoDelete() {
    setState(() {
      _showVideoDeleteConfirm = false;
    });
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (pickedFile != null) {
      setState(() {
        _pickedImage = File(pickedFile.path);
        _imageUrlController.text = '';
        _isUploadingImage = true;
      });

      try {
        final url = await context.read<ProductsCubit>().uploadImage(
          _pickedImage!,
        );
        setState(() {
          _uploadedImageUrl = url;
          _isUploadingImage = false;
        });
      } catch (e) {
                setState(() {
          _isUploadingImage = false;
        });
      }
    }
  }

  Future<void> _pickVideo() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickVideo(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _pickedVideo = File(pickedFile.path);
        _videoUrlController.text = '';
        _isUploadingVideo = true;
      });

      try {
        final url = await context.read<ProductsCubit>().uploadVideo(
          _pickedVideo!,
        );
        setState(() {
          _uploadedVideoUrl = url;
          _isUploadingVideo = false;
        });
      } catch (e) {
                setState(() {
          _isUploadingVideo = false;
        });
      }
    }
  }

  void _addImageUrl() {
    if (_newImageUrl.trim().isNotEmpty) {
      setState(() {
        _newImages.add({'type': 'url', 'value': _newImageUrl.trim()});
        _newImageUrl = '';
        _showImageUrlInput = false;
      });
    }
  }

  void _addVideoUrl() {
    if (_newVideoUrl.trim().isNotEmpty) {
      setState(() {
        _newVideos.add({'type': 'url', 'value': _newVideoUrl.trim()});
        _newVideoUrl = '';
        _showVideoUrlInput = false;
      });
    }
  }

  void _removeNewImage(int index) {
    setState(() {
      _newImages.removeAt(index);
    });
  }

  void _removeNewVideo(int index) {
    setState(() {
      _newVideos.removeAt(index);
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _imageUrlController.dispose();
    _videoUrlController.dispose();
    _originalPriceController.dispose();
    _discountPercentageController.dispose();
    _discountStartDateController.dispose();
    _discountEndDateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = trWarn;
    final isEdit = widget.product != null;
    final theme = Theme.of(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      backgroundColor: Colors.transparent,
      child: Container(
        width: double.infinity,
        height: double.infinity,
        constraints: const BoxConstraints(maxWidth: 800, maxHeight: 900),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
                border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
              ),
              child: Row(
                children: [
                  Icon(Icons.edit, color: theme.primaryColor, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      isEdit ? t('admin.editProduct') : t('admin.addProduct'),
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.grey[100],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Product Information Card
                      _buildCard(
                        title: t('admin.productInformation'),
                        icon: Icons.inventory,
                        iconColor: Colors.blue,
                        children: [
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: _buildTextField(
                                  controller: _nameController,
                                  label: t('admin.productName'),
                                  isRequired: true,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return t('admin.nameRequired');
                                    }
                                    return null;
                                  },
                                ),
                              ),
                           ],
                          ), const SizedBox(height: 10),
                              _buildDropdownField(
                                label: t('category'),
                                value: _selectedCategoryId,
                                items: _categories.map((category) {
                                  return DropdownMenuItem(
                                    value: category.category_id,
                                    child: Text(category.name_ar!),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  setState(() {
                                    _selectedCategoryId = value;
                                  });
                                },
                                isLoading: _isLoadingCategories,
                              ),
                           
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: _buildTextField(
                                  controller: _priceController,
                                  label: t('admin.price'),
                                  keyboardType: TextInputType.number,
                                  isRequired: true,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return t('admin.priceRequired');
                                    }
                                    if (double.tryParse(value) == null) {
                                      return t('admin.invalidPrice');
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildTextField(
                                  controller: _stockController,
                                  label: t('admin.stock'),
                                  keyboardType: TextInputType.number,
                                  isRequired: true,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return t('admin.stockRequired');
                                    }
                                    if (int.tryParse(value) == null) {
                                      return t('admin.invalidStock');
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _buildTextField(
                            controller: _descController,
                            label: t('description'),
                            maxLines: 3,
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Special Categories Card
                      _buildCard(
                        title: t('specialCategories'),
                        icon: Icons.local_offer,
                        iconColor: Colors.orange,
                        children: [
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: _buildCheckboxTile(
                                  title: t('newProduct'),
                                  value: _isNew,
                                  onChanged: (value) {
                                    setState(() {
                                      _isNew = value ?? false;
                                    });
                                  },
                                ),
                              ),
                              Expanded(
                                child: _buildCheckboxTile(
                                  title: t('bestSelling'),
                                  value: _isBestSelling,
                                  onChanged: (value) {
                                    setState(() {
                                      _isBestSelling = value ?? false;
                                    });
                                  },
                                ),
                              ),
                              Expanded(
                                child: _buildCheckboxTile(
                                  title: t('dealOffer'),
                                  value: _isDealOffer,
                                  onChanged: (value) {
                                    setState(() {
                                      _isDealOffer = value ?? false;
                                    });
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      // Deal Offer Settings Card
                      if (_isDealOffer) ...[
                        const SizedBox(height: 20),
                        _buildCard(
                          title: t('dealOfferSettings'),
                          icon: Icons.percent,
                          iconColor: Colors.pink,
                          children: [
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildTextField(
                                    controller: _originalPriceController,
                                    label: t('originalPrice'),
                                    keyboardType: TextInputType.number,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: _buildTextField(
                                    controller: _discountPercentageController,
                                    label: t('admin.discountPercentage'),
                                    keyboardType: TextInputType.number,
                                    validator: (value) {
                                      if (value != null && value.isNotEmpty) {
                                        final percentage = double.tryParse(
                                          value,
                                        );
                                        if (percentage == null ||
                                            percentage < 0 ||
                                            percentage > 100) {
                                          return t('admin.invalidDiscount');
                                        }
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildTextField(
                                    controller: _discountStartDateController,
                                    label: t('admin.discountStartDate'),
                                    onTap: () async {
                                      final date = await showDatePicker(
                                        context: context,
                                        initialDate: DateTime.now(),
                                        firstDate: DateTime.now(),
                                        lastDate: DateTime.now().add(
                                          const Duration(days: 365),
                                        ),
                                      );
                                      if (date != null) {
                                        _discountStartDateController.text = date
                                            .toIso8601String()
                                            .split('T')[0];
                                      }
                                    },
                                    readOnly: true,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: _buildTextField(
                                    controller: _discountEndDateController,
                                    label: t('admin.discountEndDate'),
                                    onTap: () async {
                                      final date = await showDatePicker(
                                        context: context,
                                        initialDate: DateTime.now(),
                                        firstDate: DateTime.now(),
                                        lastDate: DateTime.now().add(
                                          const Duration(days: 365),
                                        ),
                                      );
                                      if (date != null) {
                                        _discountEndDateController.text = date
                                            .toIso8601String()
                                            .split('T')[0];
                                      }
                                    },
                                    readOnly: true,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],

                      const SizedBox(height: 20),

                      // Media Card
                      _buildCard(
                        title: t('admin.media'),
                        icon: Icons.image,
                        iconColor: Colors.indigo,
                        children: [
                          const SizedBox(height: 16),

                          // Main Image Section
                          _buildMainImageSection(),

                          const SizedBox(height: 16),

                          // Video Section
                          _buildVideoSection(),

                          const SizedBox(height: 16),

                          // Existing Media Section
                          _buildExistingMediaSection(),

                          const SizedBox(height: 16),

                          // New Media Section
                          _buildNewMediaSection(),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Action Buttons
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
                border: Border(top: BorderSide(color: Colors.grey[200]!)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(t('common.cancel')),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _handleSave,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: _isLoading
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(t('saving')),
                            ],
                          )
                        : Text(t('common.ok')),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard({
    required String title,
    required IconData icon,
    required Color iconColor,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          ...children,
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    bool isRequired = false,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
    VoidCallback? onTap,
    bool readOnly = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label${isRequired ? ' *' : ''}',
          style: const TextStyle(
            fontWeight: FontWeight.w500,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          validator: validator,
          onTap: onTap,
          readOnly: readOnly,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.blue),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.red),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField({
    required String label,
    required int? value,
    required List<DropdownMenuItem<int>> items,
    required ValueChanged<int?> onChanged,
    bool isLoading = false,
  }) {
    // Remove duplicate values from items
    final uniqueItems = <DropdownMenuItem<int>>[];
    final seenValues = <int>{};

    for (final item in items) {
      if (item.value != null && !seenValues.contains(item.value)) {
        seenValues.add(item.value!);
        uniqueItems.add(item);
      }
    }

    // Check if the current value exists in the items
    bool valueExists =
        value == null || uniqueItems.any((item) => item.value == value);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label',
          style: const TextStyle(
            fontWeight: FontWeight.w500,
            color: Colors.grey,
          ),
        ),
        //  const SizedBox(height: 8),
        DropdownButtonFormField<int>(
          value: valueExists ? value : null,
          items: [
            DropdownMenuItem(value: null, child: Text(isLoading ? '' : '')),
            ...uniqueItems,
          ],
          onChanged: onChanged,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.blue),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCheckboxTile({
    required String title,
    required bool value,
    required ValueChanged<bool?> onChanged,
  }) {
    return CheckboxListTile(
      title: Text(title),
      value: value,
      onChanged: onChanged,
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: EdgeInsets.zero,
    );
  }

  Widget _buildMainImageSection() {
    final t = trWarn;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${t('admin.image')} *',
          style: const TextStyle(
            fontWeight: FontWeight.w500,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            // Image Preview
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: _isUploadingImage
                    ? const Center(child: CircularProgressIndicator())
                    : _pickedImage != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          _pickedImage!,
                          width: 120,
                          height: 120,
                          fit: BoxFit.cover,
                        ),
                      )
                    : _uploadedImageUrl != null && _uploadedImageUrl!.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: CachedNetworkImage(
                          imageUrl: _uploadedImageUrl!,
                          width: 120,
                          height: 120,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Shimmer.fromColors(
                            baseColor: Colors.grey[300]!,
                            highlightColor: Colors.grey[100]!,
                            child: Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                          errorWidget: (context, url, error) =>
                              const Icon(Icons.broken_image),
                        ),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_a_photo,
                            size: 32,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            t('admin.uploadImage'),
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(width: 16),
            // Image URL Input
            Expanded(
              child: _buildTextField(
                controller: _imageUrlController,
                label: t('imageUrl'),
              ),
            ),
          ],
        ),
        if (_pickedImage != null ||
            _uploadedImageUrl != null ||
            _imageUrlController.text.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green, size: 16),
                const SizedBox(width: 8),
                Text(
                  t('addImage'),
                  style: TextStyle(color: Colors.green[700], fontSize: 12),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildVideoSection() {
    final t = trWarn;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t('admin.video'),
          style: const TextStyle(
            fontWeight: FontWeight.w500,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            // Video Preview
            GestureDetector(
              onTap: _pickVideo,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: _isUploadingVideo
                    ? const Center(child: CircularProgressIndicator())
                    : _pickedVideo != null ||
                          (_uploadedVideoUrl != null &&
                              _uploadedVideoUrl!.isNotEmpty)
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.videocam, size: 32, color: Colors.blue),
                          const SizedBox(height: 8),
                          Text(
                            t('admin.video'),
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_to_photos,
                            size: 32,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            t('admin.uploadVideo'),
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(width: 16),
            // Video URL Input
            Expanded(
              child: _buildTextField(
                controller: _videoUrlController,
                label: t('videoURL'),
              ),
            ),
          ],
        ),
        if (_pickedVideo != null ||
            _uploadedVideoUrl != null ||
            _videoUrlController.text.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.blue, size: 16),
                const SizedBox(width: 8),
                Text(
                  t('addVideo'),
                  style: TextStyle(color: Colors.blue[700], fontSize: 12),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildExistingMediaSection() {
    final t = trWarn;

    if (widget.product == null || widget.product!['productId'] == null) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t('admin.existingMedia'),
          style: const TextStyle(
            fontWeight: FontWeight.w500,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 12),
        if (_isLoadingMedia)
          const Center(child: CircularProgressIndicator())
        else if (_existingMedia.isNotEmpty)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _existingMedia.map((media) {
              return Stack(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: media['type'] == 'image'
                          ? CachedNetworkImage(
                              imageUrl: media['url'],
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                color: Colors.grey[200],
                                child: const Icon(Icons.image),
                              ),
                              errorWidget: (context, url, error) =>
                                  const Icon(Icons.broken_image),
                            )
                          : Container(
                              color: Colors.blue[100],
                              child: const Icon(
                                Icons.videocam,
                                color: Colors.blue,
                              ),
                            ),
                    ),
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: GestureDetector(
                      onTap: () => _removeExistingMedia(media),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }).toList(),
          )
        else
          Text(t('admin.noMedia'), style: TextStyle(color: Colors.grey[600])),
      ],
    );
  }

  Widget _buildNewMediaSection() {
    final t = trWarn;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t('admin.newMedia'),
          style: const TextStyle(
            fontWeight: FontWeight.w500,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 12),

        // New Images
        if (_newImages.isNotEmpty) ...[
          Text(
            t('admin.newImages'),
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _newImages.asMap().entries.map((entry) {
              final index = entry.key;
              final image = entry.value;
              return Stack(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: image['type'] == 'file'
                          ? Image.file(File(image['value']), fit: BoxFit.cover)
                          : CachedNetworkImage(
                              imageUrl: image['value'],
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                color: Colors.grey[200],
                                child: const Icon(Icons.image),
                              ),
                              errorWidget: (context, url, error) =>
                                  const Icon(Icons.broken_image),
                            ),
                    ),
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: GestureDetector(
                      onTap: () => _removeNewImage(index),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
        ],

        // New Videos
        if (_newVideos.isNotEmpty) ...[
          Text(
            t('admin.newVideos'),
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _newVideos.asMap().entries.map((entry) {
              final index = entry.key;
              final video = entry.value;
              return Stack(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        color: Colors.blue[100],
                        child: const Icon(Icons.videocam, color: Colors.blue),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: GestureDetector(
                      onTap: () => _removeNewVideo(index),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
        ],

        // Add Media Buttons
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.add_photo_alternate),
                label: Text(t('admin.uploadImage')),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[50],
                  foregroundColor: Colors.blue[700],
                  elevation: 0,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _pickVideo,
                icon: const Icon(Icons.videocam),
                label: Text(t('admin.uploadVideo')),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[50],
                  foregroundColor: Colors.green[700],
                  elevation: 0,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () =>
                    setState(() => _showImageUrlInput = !_showImageUrlInput),
                icon: const Icon(Icons.link),
                label: Text(t('admin.addImageUrl')),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange[50],
                  foregroundColor: Colors.orange[700],
                  elevation: 0,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () =>
                    setState(() => _showVideoUrlInput = !_showVideoUrlInput),
                icon: const Icon(Icons.link),
                label: Text(t('admin.addVideoUrl')),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple[50],
                  foregroundColor: Colors.purple[700],
                  elevation: 0,
                ),
              ),
            ),
          ],
        ),

        // URL Input Fields
        if (_showImageUrlInput) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: TextEditingController(text: _newImageUrl),
                  onChanged: (value) => _newImageUrl = value,
                  decoration: InputDecoration(
                    labelText: t('admin.imageURL'),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _addImageUrl,
                child: Text(t('admin.add')),
              ),
            ],
          ),
        ],

        if (_showVideoUrlInput) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: TextEditingController(text: _newVideoUrl),
                  onChanged: (value) => _newVideoUrl = value,
                  decoration: InputDecoration(
                    labelText: t('admin.videoURL'),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _addVideoUrl,
                child: Text(t('admin.add')),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Future<void> _handleSave() async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);

      try {
        // Prepare product data
        final productData = {
          'name': _nameController.text,
          'description': _descController.text,
          'price': double.tryParse(_priceController.text) ?? 0,
          'stock': int.tryParse(_stockController.text) ?? 0,
          'image_url': _uploadedImageUrl ?? _imageUrlController.text,
          'video_url': _uploadedVideoUrl ?? _videoUrlController.text,
          'category_id': _selectedCategoryId,
          'is_new': _isNew,
          'is_best_selling': _isBestSelling,
          'is_deal_offer': _isDealOffer,
          'original_price': double.tryParse(_originalPriceController.text),
          'discount_percentage': double.tryParse(
            _discountPercentageController.text,
          ),
          'discount_start_date': _discountStartDateController.text.isNotEmpty
              ? _discountStartDateController.text
              : null,
          'discount_end_date': _discountEndDateController.text.isNotEmpty
              ? _discountEndDateController.text
              : null,
        };

        // If editing a product with media, use the media API
        if (widget.product != null && widget.product!['productId'] != null) {
          // Prepare media data for update
          final mediaData = {
            'toAdd': [
              ..._newImages.map(
                (img) => {'url': img['value'], 'type': 'image'},
              ),
              ..._newVideos.map(
                (video) => {'url': video['value'], 'type': 'video'},
              ),
            ],
            'toDelete': _deletedMediaIds,
          };

          // Update product with media
          await AdminService.updateProductWithMedia(
            widget.product!['productId'],
            productData,
            mediaData,
          );
        }

        // Return the product data
        Navigator.of(context).pop(productData);
      } catch (e) {
                // Fallback to regular save
        Navigator.of(context).pop({
          'name': _nameController.text,
          'description': _descController.text,
          'price': double.tryParse(_priceController.text) ?? 0,
          'stock': int.tryParse(_stockController.text) ?? 0,
          'image_url': _uploadedImageUrl ?? _imageUrlController.text,
          'video_url': _uploadedVideoUrl ?? _videoUrlController.text,
          'category_id': _selectedCategoryId,
          'is_new': _isNew,
          'is_best_selling': _isBestSelling,
          'is_deal_offer': _isDealOffer,
        });
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }
}
