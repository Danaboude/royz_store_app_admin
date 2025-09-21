
import 'package:cached_network_image/cached_network_image.dart';
import 'package:ecommerce_mobile_royz_admin/models/product.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:easy_localization/easy_localization.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final bool showDeleted;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onRestore;
  final VoidCallback onView;
  final bool canManageProducts; // New parameter for subscription check
  
  const ProductCard({
    required this.product,
    required this.showDeleted,
    required this.onEdit,
    required this.onDelete,
    required this.onRestore,
    required this.onView,
    this.canManageProducts = true, // Default to true for backward compatibility
  });

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    final theme = Theme.of(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 500;
    final isTablet = screenWidth >= 600 && screenWidth < 900;
    final isDesktop = screenWidth >= 900;
    
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(isMobile ? 16 : 22),
        gradient: LinearGradient(
          colors: [
            Colors.white,
            Colors.grey[50]!,
            Colors.grey[100]!
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: isMobile ? 12 : 18,
            offset: Offset(0, isMobile ? 4 : 8),
            spreadRadius: 0,
          ),
        ],
      ),
      margin: EdgeInsets.symmetric(
        vertical: isMobile ? 4 : 6,
        horizontal: isMobile ? 1 : 2
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(isMobile ? 16 : 22),
        child: InkWell(
          borderRadius: BorderRadius.circular(isMobile ? 16 : 22),
          onTap: onView,
          child: Padding(
            padding: EdgeInsets.all(isMobile ? 8 : isTablet ? 16 : 22),
            child: isMobile
                ? _buildMobileLayout(context, t, theme, isMobile)
                : _buildDesktopLayout(context, t, theme, isDesktop),
          ),
        ),
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context, Function t, ThemeData theme, bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image
            Hero(
              tag: 'product-image-${product.productId}',
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.13),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  border: Border.all(color: Colors.grey[200]!, width: 2),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: product.imageUrl != null && product.imageUrl!.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: product.imageUrl!,
                          width: 70,
                          height: 70,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Shimmer.fromColors(
                            baseColor: Colors.grey[300]!,
                            highlightColor: Colors.grey[100]!,
                            child: Container(
                              width: 70,
                              height: 70,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                          errorWidget: (context, url, error) => const Icon(Icons.broken_image),
                          fadeInDuration: Duration(milliseconds: 500),
                        )
                      : Container(
                          width: 70,
                          height: 70,
                          color: Colors.grey[200],
                          child: const Icon(Icons.image, size: 32, color: Colors.grey),
                        ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            
            // Product Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: isMobile ? 14 : 18
                    ),
                    maxLines: isMobile ? 2 : 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: isMobile ? 1 : 2),
                  
                  // Status Badges
                  Wrap(
                    spacing: isMobile ? 2 : 4,
                    runSpacing: isMobile ? 2 : 4,
                    children: [
                      if (product.isBestSelling)
                        _buildStatusChip(
                          t('admin.bestSelling'),
                          Colors.orange[100]!,
                          Colors.orange[700]!,
                          isMobile,
                        ),
                      if (product.isNew)
                        _buildStatusChip(
                          t('admin.new'),
                          Colors.green[100]!,
                          Colors.green[700]!,
                          isMobile,
                        ),
                    ],
                  ),
                  
                  // Description
                  if (product.description != null && product.description!.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.only(top: isMobile ? 1.0 : 2.0),
                      child: Text(
                        product.description!,
                        maxLines: isMobile ? 1 : 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.grey[700],
                          fontSize: isMobile ? 11 : null,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            
            // Action Buttons
            Column(
              children: [
                _ActionButton(
                  icon: Icons.visibility,
                  tooltip: t('admin.view'),
                  onTap: onView,
                  isDisabled: false,
                ),
                _ActionButton(
                  icon: Icons.edit,
                  tooltip: canManageProducts ? t('admin.edit') : t('admin.subscription_required'),
                  onTap: canManageProducts ? onEdit : () {},
                  isDisabled: !canManageProducts,
                ),
                showDeleted
                    ? _ActionButton(
                        icon: Icons.restore,
                        tooltip: canManageProducts ? t('admin.restore') : t('admin.subscription_required'),
                        onTap: canManageProducts ? onRestore : () {},
                        isDisabled: !canManageProducts,
                      )
                    : _ActionButton(
                        icon: Icons.delete,
                        tooltip: canManageProducts ? t('admin.delete') : t('admin.subscription_required'),
                        onTap: canManageProducts ? onDelete : () {},
                        isDisabled: !canManageProducts,
                      ),
              ],
            ),
          ],
        ),
        
        SizedBox(height: isMobile ? 6 : 10),
        
        // Product Stats
        Wrap(
          spacing: isMobile ? 4 : 8,
          runSpacing: isMobile ? 2 : 4,
          children: [
            _Badge(
              icon: Icons.attach_money,
              color: Colors.green[700]!,
              text: '${product.price}',
              bgColor: Colors.green[50]!,
            ),
            _Badge(
              icon: Icons.inventory,
              color: Colors.blue[700]!,
              text: '${product.stock}',
              bgColor: Colors.blue[50]!,
            ),
            if (product.finalPrice != null && product.finalPrice != product.price)
              _Badge(
                icon: Icons.local_offer,
                color: Colors.red[700]!,
                text: '${product.finalPrice}',
                bgColor: Colors.red[50]!,
              ),
          ],
        ),
        
        SizedBox(height: isMobile ? 4 : 6),
        
        // Categories and Vendor
        Wrap(
          spacing: isMobile ? 4 : 6,
          runSpacing: isMobile ? 1 : 2,
          children: [
            if (product.categoryNameEn != null)
              _buildCategoryChip(product.categoryNameEn!, isMobile),
            if (product.vendorName != null)
              _buildCategoryChip(product.vendorName!, isMobile),
          ],
        ),
      ],
    );
  }

  Widget _buildDesktopLayout(BuildContext context, Function t, ThemeData theme, bool isDesktop) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Product Image
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.13),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border.all(color: Colors.grey[200]!, width: 2),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: product.imageUrl != null && product.imageUrl!.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: product.imageUrl!,
                    width: 90,
                    height: 90,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Shimmer.fromColors(
                      baseColor: Colors.grey[300]!,
                      highlightColor: Colors.grey[100]!,
                      child: Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    errorWidget: (context, url, error) => const Icon(Icons.broken_image),
                    fadeInDuration: Duration(milliseconds: 500),
                  )
                : Container(
                    width: 90,
                    height: 90,
                    color: Colors.grey[200],
                    child: const Icon(Icons.image, size: 40, color: Colors.grey),
                  ),
          ),
        ),
        
        const SizedBox(width: 22),
        
        // Product Info
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      product.name,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: isDesktop ? 20 : 22
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (product.isBestSelling)
                    Padding(
                      padding: const EdgeInsets.only(left: 8.0),
                      child: _buildStatusChip(
                        t('admin.bestSelling'),
                        Colors.orange[100]!,
                        Colors.orange[700]!,
                        false,
                      ),
                    ),
                  if (product.isNew)
                    Padding(
                      padding: const EdgeInsets.only(left: 8.0),
                      child: _buildStatusChip(
                        t('admin.new'),
                        Colors.green[100]!,
                        Colors.green[700]!,
                        false,
                      ),
                    ),
                ],
              ),
              
              if (product.description != null && product.description!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Text(
                    product.description!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[700],
                      fontSize: isDesktop ? 13 : null,
                    )
                  ),
                ),
              
              const SizedBox(height: 10),
              
              // Product Stats
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  _Badge(
                    icon: Icons.attach_money,
                    color: Colors.green[700]!,
                    text: '${product.price}',
                    bgColor: Colors.green[50]!,
                  ),
                  _Badge(
                    icon: Icons.inventory,
                    color: Colors.blue[700]!,
                    text: '${product.stock}',
                    bgColor: Colors.blue[50]!,
                  ),
                  if (product.finalPrice != null && product.finalPrice != product.price)
                    _Badge(
                      icon: Icons.local_offer,
                      color: Colors.red[700]!,
                      text: '${product.finalPrice}',
                      bgColor: Colors.red[50]!,
                    ),
                ],
              ),
              
              const SizedBox(height: 8),
              
              // Categories and Vendor
              Wrap(
                spacing: 10,
                runSpacing: 4,
                children: [
                  if (product.categoryNameEn != null)
                    _buildCategoryChip(product.categoryNameEn!, false),
                  if (product.vendorName != null)
                    _buildCategoryChip(product.vendorName!, false),
                ],
              ),
            ],
          ),
        ),
        
        const SizedBox(width: 8),
        
        // Action Buttons
        Column(
          children: [
            _ActionButton(
              icon: Icons.visibility,
              tooltip: t('admin.view'),
              onTap: onView,
              isDisabled: false,
            ),
            _ActionButton(
              icon: Icons.edit,
              tooltip: canManageProducts ? t('admin.edit') : t('admin.subscription_required'),
              onTap: canManageProducts ? onEdit : () {},
              isDisabled: !canManageProducts,
            ),
            showDeleted
                ? _ActionButton(
                    icon: Icons.restore,
                    tooltip: canManageProducts ? t('admin.restore') : t('admin.subscription_required'),
                    onTap: canManageProducts ? onRestore : () {},
                    isDisabled: !canManageProducts,
                  )
                : _ActionButton(
                    icon: Icons.delete,
                    tooltip: canManageProducts ? t('admin.delete') : t('admin.subscription_required'),
                    onTap: canManageProducts ? onDelete : () {},
                    isDisabled: !canManageProducts,
                  ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatusChip(String label, Color bgColor, Color textColor, bool isMobile) {
    return Chip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: isMobile ? 10 : 12,
          color: textColor,
          fontWeight: FontWeight.w600,
        ),
      ),
      backgroundColor: bgColor,
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }

  Widget _buildCategoryChip(String label, bool isMobile) {
    return Chip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: isMobile ? 9 : 11,
          color: Colors.black,
        ),
      ),
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool isDisabled;
  
  const _ActionButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.isDisabled = false,
  });
  
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    
    return Padding(
      padding: EdgeInsets.symmetric(vertical: isMobile ? 1.5 : 2.5),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(isMobile ? 6 : 8),
          onTap: isDisabled ? null : onTap,
          child: Tooltip(
            message: tooltip,
            child: Container(
              padding: EdgeInsets.all(isMobile ? 4 : 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(isMobile ? 6 : 8),
                color: isDisabled ? Colors.grey[300] : Colors.grey[100],
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.07),
                    blurRadius: isMobile ? 3 : 4,
                    offset: Offset(0, isMobile ? 1 : 2),
                  ),
                ],
              ),
              child: Icon(
                icon,
                size: isMobile ? 16 : 20,
                color: isDisabled ? Colors.grey[500] : Colors.grey[800],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;
  final Color bgColor;
  
  const _Badge({
    required this.icon,
    required this.color,
    required this.text,
    required this.bgColor,
  });
  
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 6 : 8,
        vertical: isMobile ? 3 : 4
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(isMobile ? 6 : 8),
        border: Border.all(color: color.withOpacity(0.2), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: isMobile ? 12 : 15),
          SizedBox(width: isMobile ? 2 : 3),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: isMobile ? 11 : 13
            )
          ),
        ],
      ),
    );
  }
}
