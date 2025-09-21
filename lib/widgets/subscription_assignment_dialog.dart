import 'package:ecommerce_mobile_royz_admin/services/subscription_packages_service.dart';
import 'package:ecommerce_mobile_royz_admin/viewmodels/dashboard_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../services/admin_service.dart';
import '../theme/app_theme.dart';
import '../models/subscription_package.dart';

class SubscriptionAssignmentDialog extends StatefulWidget {
  final VoidCallback onClose;
  final VoidCallback onAssign;
  final int? vendorId;
  final int? roleid;

  const SubscriptionAssignmentDialog({
    Key? key,
    required this.onClose,
    required this.onAssign,
    this.vendorId,
    required this.roleid,
  }) : super(key: key);

  @override
  State<SubscriptionAssignmentDialog> createState() =>
      _SubscriptionAssignmentDialogState();
}

class _SubscriptionAssignmentDialogState
    extends State<SubscriptionAssignmentDialog> {
  List<SubscriptionPackage> packages = [];
  SubscriptionPackage? selectedPackage;
  int durationMonths = 1;
  bool autoRenew = true;
  bool loading = false;
  String error = '';
  bool showWarning = false;
  bool confirmOverwrite = false;
  String selectedDuration = 'month';
  int numProducts = 1;
  bool isRealEstate = false;

  @override
  void initState() {
    super.initState();
    _loadPackages();
  }

  Future<void> _loadPackages() async {
    setState(() {
      loading = true;
      error = '';
    });

    try {
      // For now, we'll use a default vendor type (1 for seller)
      // In a real implementation, you'd get the vendor type from the vendor data
      final packagesData =
          await SubscriptionPackagesService.getSubscriptionPackages();
      List<SubscriptionPackage> filteredPackages = packagesData;
            if (widget.roleid != null) {
        if (widget.roleid == 3) {
          filteredPackages = packagesData
              .where((p) => [1, 2, 3, 4].contains(p.packageId))
              .toList();
        } else if (widget.roleid == 4) {
          filteredPackages = packagesData
              .where((p) => [9, 10, 11, 12].contains(p.packageId))
              .toList();
        } else if (widget.roleid == 5) {
          filteredPackages = packagesData
              .where((p) => [5, 6, 7, 8].contains(p.packageId))
              .toList();
        }
      }
            setState(() {
        packages = filteredPackages;
        loading = false;
      });
    } catch (e) {
      setState(() {
        error = 'Failed to load packages: $e';
        loading = false;
      });
    }
  }

  double calculateTotalAmount() {
    if (selectedPackage == null) return 0;

    if (isRealEstate && selectedDuration == 'none') {
      return 0; // No charge for 'none' duration
    }

    if (isRealEstate && selectedDuration == '2weeks') {
      return (selectedPackage!.price2Weeks ?? 0) * numProducts;
    }

    if (isRealEstate) {
      return selectedPackage!.price * numProducts * durationMonths;
    }

    return selectedPackage!.price * durationMonths;
  }

  Future<void> _assignSubscription() async {
    if (selectedPackage == null) {
      setState(() {
        error = context.tr('vendors.packageRequired');
      });
      return;
    }

    if (isRealEstate && selectedDuration == 'month' && durationMonths < 1) {
      setState(() {
        error = context.tr('vendors.durationRequired');
      });
      return;
    }

    if (!isRealEstate && durationMonths < 1) {
      setState(() {
        error = context.tr('vendors.durationRequired');
      });
      return;
    }

    setState(() {
      loading = true;
      error = '';
    });

    try {
      Map<String, dynamic> payload = {
        'user_id': widget.vendorId,
        'package_id': selectedPackage!.packageId,
        'auto_renew': autoRenew,
      };

      if (isRealEstate) {
        if (selectedDuration == '2weeks') {
          payload['duration_days'] = 14;
          payload['num_products'] = numProducts;
        } else if (selectedDuration == 'month') {
          payload['duration_months'] = durationMonths;
          payload['num_products'] = numProducts;
        } else if (selectedDuration == 'none') {
          payload['num_products'] = numProducts;
        }
      } else {
        payload['duration_months'] = durationMonths;
      }

      await AdminService.assignSubscriptionToVendor(payload);

      widget.onAssign();
      widget.onClose();
    } catch (e) {
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = trWarn;
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Container(
        constraints: BoxConstraints(
          maxWidth: isMobile ? double.infinity : 600,
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.1),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(18),
                  topRight: Radius.circular(18),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.assignment_ind,
                    color: AppTheme.primaryColor,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t(
                            'vendors.assignSubscriptionTo',
                          ).replaceAll('{name}', 'Vendor'),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                        Text(
                          t('vendors.adminAssignmentNote'),
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.successColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, color: AppTheme.primaryColor),
                    onPressed: widget.onClose,
                  ),
                ],
              ),
            ),

            // Content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Error message
                    if (error.isNotEmpty) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.lightErrorColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppTheme.lightErrorColor.withOpacity(0.3),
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
                                error,
                                style: TextStyle(color: AppTheme.errorColor),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Package Selection
                    Text(
                      t('vendors.selectPackage'),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.darkColor,
                      ),
                    ),
                    const SizedBox(height: 12),

                    if (loading) ...[
                      Center(
                        child: CircularProgressIndicator(
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ] else ...[
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: isMobile ? 1 : 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 1.4,
                        ),
                        itemCount: packages.length,
                        itemBuilder: (context, index) {
                          final package = packages[index];
                          final isSelected =
                              selectedPackage?.packageId == package.packageId;
                          return InkWell(
                            onTap: () {
                              setState(() {
                                selectedPackage = package;
                                // Check if it's a real estate package
                                isRealEstate = [
                                  9,
                                  10,
                                  11,
                                  12,
                                ].contains(package.packageId);
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppTheme.primaryColor.withOpacity(0.1)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected
                                      ? AppTheme.primaryColor
                                      : Colors.grey.shade300,
                                  width: isSelected ? 2 : 1,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          package.nameAr,
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: AppTheme.darkColor,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        '\$${package.price}',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: AppTheme.primaryColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    package.descriptionAr,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.darkColor.withOpacity(
                                        0.7,
                                      ),
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.inventory,
                                        size: 12,
                                        color: AppTheme.darkColor.withOpacity(
                                          0.5,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Max: ${package.maxProducts}',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: AppTheme.darkColor.withOpacity(
                                            0.5,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Icon(
                                        Icons.percent,
                                        size: 12,
                                        color: AppTheme.darkColor.withOpacity(
                                          0.5,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${package.commissionRate}%',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: AppTheme.darkColor.withOpacity(
                                            0.5,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ],

                    const SizedBox(height: 20),

                    // Duration/Properties Selection for Real Estate
                    if (isRealEstate && selectedPackage != null) ...[
                      Text(
                        t('vendors.duration'),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.darkColor,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _DurationButton(
                              title: t('vendors.none'),
                              isSelected: selectedDuration == 'none',
                              onTap: () =>
                                  setState(() => selectedDuration = 'none'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _DurationButton(
                              title: t('vendors.twoWeeks'),
                              isSelected: selectedDuration == '2weeks',
                              onTap: () =>
                                  setState(() => selectedDuration = '2weeks'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _DurationButton(
                              title: t('vendors.oneMonth'),
                              isSelected: selectedDuration == 'month',
                              onTap: () =>
                                  setState(() => selectedDuration = 'month'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Number of Properties
                      Row(
                        children: [
                          Text(
                            t('vendors.numProperties'),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.darkColor,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                              ),
                              onChanged: (value) {
                                setState(() {
                                  numProducts = int.tryParse(value) ?? 1;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    ],

                    // Duration for non-Real Estate
                    if (!isRealEstate && selectedPackage != null) ...[
                      Row(
                        children: [
                          Text(
                            t('vendors.durationMonths'),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.darkColor,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                              ),
                              onChanged: (value) {
                                setState(() {
                                  durationMonths = int.tryParse(value) ?? 1;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    ],

                    const SizedBox(height: 16),

                    // Auto Renew
                    Row(
                      children: [
                        Checkbox(
                          value: autoRenew,
                          onChanged: (value) {
                            setState(() {
                              autoRenew = value ?? true;
                            });
                          },
                          activeColor: AppTheme.primaryColor,
                        ),
                        Text(
                          t('vendors.autoRenew'),
                          style: TextStyle(color: AppTheme.darkColor),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Summary
                    if (selectedPackage != null) ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.lightInfoColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppTheme.lightInfoColor.withOpacity(0.3),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t('vendors.subscriptionDetails'),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.darkColor,
                              ),
                            ),
                            const SizedBox(height: 12),
                            _SummaryRow(
                              label: t('vendors.packageName'),
                              value: selectedPackage!.nameEn,
                            ),
                            if (isRealEstate && selectedDuration == 'none') ...[
                              _SummaryRow(
                                label: t('vendors.numProperties'),
                                value: numProducts.toString(),
                              ),
                            ] else if (isRealEstate &&
                                selectedDuration == '2weeks') ...[
                              _SummaryRow(
                                label: t('vendors.duration'),
                                value: '14 ${t('vendors.days')}',
                              ),
                              _SummaryRow(
                                label: t('vendors.numProperties'),
                                value: numProducts.toString(),
                              ),
                            ] else ...[
                              _SummaryRow(
                                label: t('vendors.durationMonths'),
                                value:
                                    '${durationMonths} ${t('vendors.month')}',
                              ),
                              if (isRealEstate) ...[
                                _SummaryRow(
                                  label: t('vendors.numProperties'),
                                  value: numProducts.toString(),
                                ),
                              ],
                            ],
                            const Divider(),
                            _SummaryRow(
                              label: t('vendors.totalAmount'),
                              value:
                                  '\$${calculateTotalAmount().toStringAsFixed(2)}',
                              isTotal: true,
                            ),
                            _SummaryRow(
                              label: t('vendors.paymentMethod'),
                              value: t('vendors.adminPayment'),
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
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(18),
                  bottomRight: Radius.circular(18),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: widget.onClose,
                      child: Text(t('common.cancel')),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: loading ? null : _assignSubscription,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: loading
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(t('vendors.loading')),
                              ],
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.check_circle, size: 16),
                                const SizedBox(width: 8),
                                Text(t('vendors.confirmAssignment')),
                              ],
                            ),
                    ),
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

class _DurationButton extends StatelessWidget {
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const _DurationButton({
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppTheme.primaryColor : Colors.grey.shade300,
          ),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected ? Colors.white : AppTheme.darkColor,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isTotal;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.isTotal = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: AppTheme.darkColor.withOpacity(0.7),
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: AppTheme.darkColor,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 16 : 14,
            ),
          ),
        ],
      ),
    );
  }
}
