import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/product.dart';
import '../theme/app_theme.dart';

class ProductDetailView extends StatelessWidget {
  final Product product;
  const ProductDetailView({required this.product, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.lightTheme;
    final isMobile = MediaQuery.of(context).size.width < 600;
    
    // Check if product is deleted and show appropriate message
    if (product.deleted == true) {
      return Dialog(
        insetPadding: const EdgeInsets.all(0),
        backgroundColor: Colors.transparent,
        child: Container(
          width: double.infinity,
          height: double.infinity,
          color: AppTheme.lightTheme.colorScheme.surface,
          child: SafeArea(
            child: Scaffold(
              backgroundColor: Colors.transparent,
              appBar: AppBar(
                backgroundColor: AppTheme.whiteColor,
                elevation: 0.5,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
                ),
                title: Text('Product Details', style: theme.textTheme.titleLarge?.copyWith(color: AppTheme.primaryColor)),
                centerTitle: true,
                leading: IconButton(
                  icon: Icon(Icons.close, color: AppTheme.primaryColor),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.delete_forever, size: 64, color: AppTheme.errorColor),
                    const SizedBox(height: 16),
                    Text(
                      'This product has been deleted',
                      style: theme.textTheme.titleLarge?.copyWith(color: AppTheme.errorColor),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Product: ${product.name}',
                      style: theme.textTheme.bodyMedium?.copyWith(color: AppTheme.darkColor.withOpacity(0.7)),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(Icons.arrow_back, color: AppTheme.whiteColor),
                      label: Text('Go Back', style: TextStyle(color: AppTheme.whiteColor)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.errorColor,
                        foregroundColor: AppTheme.whiteColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }
    
    // Mock data for vendor, sales, and reviews (replace with real data if available)
    final vendor = {
      'name': 'Vendor Name',
      'email': 'vendor@email.com',
      'phone': '+123456789',
      'role': 'Seller',
      'type': 'Retail',
      'commission': '10%',
      'subscription': 'Active',
    };
    final sales = {
      'totalOrders': 42,
      'quantitySold': 120,
      'totalRevenue': 5000,
      'uniqueCustomers': 30,
    };
    final reviews = [
      {'customer': 'John Doe', 'rating': 5, 'comment': 'Great product!', 'date': '2024-06-01'},
      {'customer': 'Jane Smith', 'rating': 4, 'comment': 'Good value.', 'date': '2024-06-02'},
    ];
    final media = [
      if (product.imageUrl != null && product.imageUrl!.isNotEmpty)
        {'type': 'image', 'url': product.imageUrl!},
      // Add more media if available
    ];
    return Dialog(
      insetPadding: const EdgeInsets.all(0),
      backgroundColor: Colors.transparent,
      child: Container(
        width: double.infinity,
        height: double.infinity,
        color: AppTheme.lightTheme.colorScheme.surface,
        child: SafeArea(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              backgroundColor: AppTheme.whiteColor,
              elevation: 0.5,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
              ),
              title: Text(product.name, style: theme.textTheme.titleLarge?.copyWith(color: AppTheme.primaryColor)),
              centerTitle: true,
              leading: IconButton(
                icon: Icon(Icons.close, color: AppTheme.primaryColor),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Product Image
                  Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: CachedNetworkImage(
                        imageUrl: product.imageUrl ?? '',
                        width: isMobile ? 180 : 260,
                        height: isMobile ? 180 : 260,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          width: isMobile ? 180 : 260,
                          height: isMobile ? 180 : 260,
                          color: AppTheme.darkColor.withOpacity(0.1),
                        ),
                        errorWidget: (context, url, error) => Icon(Icons.broken_image, size: 80, color: AppTheme.darkColor.withOpacity(0.5)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  // Product Info
                  Card(
                    margin: const EdgeInsets.only(bottom: 18),
                    color: AppTheme.whiteColor,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.info, color: AppTheme.infoColor),
                              const SizedBox(width: 8),
                              Text('Product Information', style: theme.textTheme.titleMedium?.copyWith(color: AppTheme.darkColor)),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(product.name, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: AppTheme.darkColor)),
                          const SizedBox(height: 4),
                          Text(product.description ?? '', style: theme.textTheme.bodyMedium?.copyWith(color: AppTheme.darkColor.withOpacity(0.8))),
                          const SizedBox(height: 8),
                          Text('Price: ${product.price}', style: theme.textTheme.bodyLarge?.copyWith(color: AppTheme.successColor)),
                          if (product.finalPrice != null && product.finalPrice != product.price)
                            Text('Discount: ${product.finalPrice}', style: theme.textTheme.bodyLarge?.copyWith(color: AppTheme.errorColor)),
                          const SizedBox(height: 8),
                          Text('Stock: ${product.stock}', style: theme.textTheme.bodyMedium?.copyWith(color: AppTheme.darkColor)),
                        ],
                      ),
                    ),
                  ),
                  // Vendor Info
                  Card(
                    margin: const EdgeInsets.only(bottom: 18),
                    color: AppTheme.whiteColor,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.store, color: AppTheme.successColor),
                              const SizedBox(width: 8),
                              Text('Vendor Information', style: theme.textTheme.titleMedium?.copyWith(color: AppTheme.darkColor)),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text('Name: ${vendor['name']}', style: TextStyle(color: AppTheme.darkColor)),
                          Text('Email: ${vendor['email']}', style: TextStyle(color: AppTheme.darkColor)),
                          Text('Phone: ${vendor['phone']}', style: TextStyle(color: AppTheme.darkColor)),
                          Text('Role: ${vendor['role']}', style: TextStyle(color: AppTheme.darkColor)),
                          Text('Type: ${vendor['type']}', style: TextStyle(color: AppTheme.darkColor)),
                          Text('Commission: ${vendor['commission']}', style: TextStyle(color: AppTheme.darkColor)),
                          Text('Subscription: ${vendor['subscription']}', style: TextStyle(color: AppTheme.darkColor)),
                        ],
                      ),
                    ),
                  ),
                  // Sales Statistics
                  Card(
                    margin: const EdgeInsets.only(bottom: 18),
                    color: AppTheme.whiteColor,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.bar_chart, color: AppTheme.primaryColor),
                              const SizedBox(width: 8),
                              Text('Sales Statistics', style: theme.textTheme.titleMedium?.copyWith(color: AppTheme.darkColor)),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text('Total Orders: ${sales['totalOrders']}', style: TextStyle(color: AppTheme.darkColor)),
                          Text('Quantity Sold: ${sales['quantitySold']}', style: TextStyle(color: AppTheme.darkColor)),
                          Text('Total Revenue: ${sales['totalRevenue']}', style: TextStyle(color: AppTheme.darkColor)),
                          Text('Unique Customers: ${sales['uniqueCustomers']}', style: TextStyle(color: AppTheme.darkColor)),
                        ],
                      ),
                    ),
                  ),
                  // Media
                  Card(
                    margin: const EdgeInsets.only(bottom: 18),
                    color: AppTheme.whiteColor,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.perm_media, color: AppTheme.infoColor),
                              const SizedBox(width: 8),
                              Text('Media', style: theme.textTheme.titleMedium?.copyWith(color: AppTheme.darkColor)),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            children: media.map((m) {
                              if (m['type'] == 'image') {
                                return ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: CachedNetworkImage(
                                    imageUrl: m['url']??'',
                                    width: 60,
                                    height: 60,
                                    fit: BoxFit.cover,
                                    placeholder: (context, url) => Container(width: 60, height: 60, color: AppTheme.darkColor.withOpacity(0.1)),
                                    errorWidget: (context, url, error) => Icon(Icons.broken_image, color: AppTheme.darkColor.withOpacity(0.5)),
                                  ),
                                );
                              }
                              // Add video or other media types as needed
                              return const SizedBox();
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Reviews
                  Card(
                    margin: const EdgeInsets.only(bottom: 18),
                    color: AppTheme.whiteColor,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.reviews, color: AppTheme.warningColor),
                              const SizedBox(width: 8),
                              Text('Reviews', style: theme.textTheme.titleMedium?.copyWith(color: AppTheme.darkColor)),
                            ],
                          ),
                          const SizedBox(height: 10),
                          if (reviews.isEmpty)
                            Text('No reviews yet.', style: theme.textTheme.bodyMedium?.copyWith(color: AppTheme.darkColor.withOpacity(0.7))),
                          ...reviews.map((r) => ListTile(
                                leading: Icon(Icons.person, color: AppTheme.darkColor.withOpacity(0.5)),
                                title: Text(r['customer'].toString(), style: TextStyle(color: AppTheme.darkColor)),
                                subtitle: Text(r['comment'].toString(), style: TextStyle(color: AppTheme.darkColor.withOpacity(0.8))),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.star, color: AppTheme.warningColor, size: 18),
                                    Text('${r['rating']}', style: TextStyle(color: AppTheme.darkColor)),
                                  ],
                                ),
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                              )),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
} 