import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/vendor.dart';
import '../widgets/draweradmin.dart';
import '../widgets/subscription_assignment_dialog.dart';
import '../services/admin_service.dart';
import '../theme/app_theme.dart';

class VendorsView extends StatefulWidget {
  @override
  State<VendorsView> createState() => _VendorsViewState();
}

class _VendorsViewState extends State<VendorsView> {
  String search = '';
  String statusFilter = 'all';
  String roleFilter = 'all';
  Vendor? selectedVendor;
  bool showDeleteDialog = false;
  bool showEditDialog = false;
  bool showSubscriptionDialog = false;
  int page = 1;
  int totalPages = 1;
  List<Vendor> vendors = [];
  bool loading = true;
  String error = '';

  @override
  void initState() {
    super.initState();
    _fetchVendors();
  }

  Future<void> _fetchVendors() async {
    setState(() {
      loading = true;
      error = '';
    });

    try {
      final data = await AdminService.getAdminvendors();

      // Map the *filtered* list of vendors
      final vendorList = (data)
          .map((e) => Vendor.fromJson(e as Map<String, dynamic>))
          .toList();

      setState(() {
        loading = false;
        vendors = vendorList;
        totalPages = ((vendorList.length + 19) / 20).ceil();
        error = '';
      });
    } catch (e) {
      setState(() {
        loading = false;
        error = e.toString();
        vendors = [];
      });
    }
  }

  void _onSearch(String value) {
    setState(() {
      search = value;
      page = 1;
    });
    _fetchVendors();
  }

  void _onFilterChange() {
    setState(() {
      page = 1;
    });
    _fetchVendors();
  }

  void _onEdit(Vendor vendor) {
    setState(() {
      selectedVendor = vendor;
      showEditDialog = true;
    });
  }

  void _onDelete(Vendor vendor) {
    setState(() {
      selectedVendor = vendor;
      showDeleteDialog = true;
    });
  }

  void _onAssignSubscription(Vendor vendor) {
    setState(() {
      selectedVendor = vendor;
      showSubscriptionDialog = true;
    });
  }

  void _closeDialogs() {
    setState(() {
      showEditDialog = false;
      showDeleteDialog = false;
      showSubscriptionDialog = false;
      selectedVendor = null;
    });
  }

  void _onSubscriptionAssigned() {
    _closeDialogs();
    _fetchVendors(); // Refresh the vendors list
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _getLocalizedText(String key) {
    return context.tr(key);
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 700;

    return Stack(
      children: [
        Scaffold(
          drawer: AdminDrawer(),
          appBar: AppBar(
            title: Text(_getLocalizedText('admin.vendors')),
            backgroundColor: AppTheme.whiteColor,
            foregroundColor: AppTheme.primaryColor,
            elevation: 1,
          ),
          body: RefreshIndicator(
            onRefresh: () async {
              _fetchVendors();
            },
            child: loading
                ? Center(
                    child: CircularProgressIndicator(
                      color: AppTheme.primaryColor,
                    ),
                  )
                : error.isNotEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error, size: 64, color: AppTheme.errorColor),
                        SizedBox(height: 16),
                        Text(
                          error,
                          style: TextStyle(color: AppTheme.errorColor),
                        ),
                        SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _fetchVendors,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryColor,
                            foregroundColor: AppTheme.whiteColor,
                          ),
                          child: Text(_getLocalizedText('vendors.retry')),
                        ),
                      ],
                    ),
                  )
                : vendors.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.people_outline,
                          size: 64,
                          color: AppTheme.darkColor.withOpacity(0.4),
                        ),
                        SizedBox(height: 16),
                        Text(
                          _getLocalizedText('vendors.noVendors'),
                          style: TextStyle(
                            fontSize: 18,
                            color: AppTheme.darkColor,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Search: $search, Status: $statusFilter, Role: $roleFilter',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.darkColor.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Top action cards
                        Container(
                          width: double.infinity,
                          child: Row(
                            children: [
                              Expanded(
                                child: _ActionCard(
                                  title: _getLocalizedText('vendors.analytics'),
                                  icon: Icons.analytics,
                                  color: AppTheme.primaryColor,
                                  onTap: () => Navigator.of(
                                    context,
                                  ).pushNamed('/vendorAnalytics'),
                                ),
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: _ActionCard(
                                  title: _getLocalizedText(
                                    'vendors.monitoring',
                                  ),
                                  icon: Icons.monitor_heart,
                                  color: AppTheme.successColor,
                                  onTap: () => Navigator.of(
                                    context,
                                  ).pushNamed('/vendorMonitoring'),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 20),

                        // Search and filters
                        Container(
                          width: double.infinity,
                          child: Column(
                            children: [
                              TextField(
                                decoration: InputDecoration(
                                  prefixIcon: Icon(
                                    Icons.search,
                                    color: AppTheme.primaryColor,
                                  ),
                                  hintText: _getLocalizedText(
                                    'vendors.searchVendorsPlaceholder',
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  filled: true,
                                  fillColor: AppTheme.darkColor.withOpacity(
                                    0.05,
                                  ),
                                ),
                                onSubmitted: _onSearch,
                              ),
                              SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: DropdownButtonFormField<String>(
                                      value: roleFilter,
                                      decoration: InputDecoration(
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        contentPadding: EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        filled: true,
                                        fillColor: AppTheme.darkColor
                                            .withOpacity(0.05),
                                      ),
                                      items: [
                                        DropdownMenuItem(
                                          value: 'all',
                                          child: Text(
                                            _getLocalizedText('admin.allTypes'),
                                          ),
                                        ),
                                        DropdownMenuItem(
                                          value: '3',
                                          child: Text(
                                            _getLocalizedText('admin.seller'),
                                          ),
                                        ),
                                        DropdownMenuItem(
                                          value: '4',
                                          child: Text(
                                            _getLocalizedText(
                                              'admin.realEstate',
                                            ),
                                          ),
                                        ),
                                        DropdownMenuItem(
                                          value: '5',
                                          child: Text(
                                            _getLocalizedText('admin.factory'),
                                          ),
                                        ),
                                      ],
                                      onChanged: (v) {
                                        setState(() {
                                          roleFilter = v!;
                                        });
                                        _onFilterChange();
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 20),

                        // Vendors list
                        Container(
                          width: double.infinity,
                          child: isWide ? _buildWideView() : _buildMobileView(),
                        ),

                        // Summary stats
                        if (vendors.isNotEmpty) ...[
                          SizedBox(height: 20),
                          Container(
                            width: double.infinity,
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  _StatCard(
                                    label: _getLocalizedText(
                                      'vendors.totalVendors',
                                    ),
                                    value: vendors.length.toString(),
                                    color: AppTheme.primaryColor,
                                  ),
                                  SizedBox(width: 16),
                                  _StatCard(
                                    label: _getLocalizedText(
                                      'vendors.activeSubscriptions',
                                    ),
                                    value: vendors
                                        .where((v) => v.isActive == 1)
                                        .length
                                        .toString(),
                                    color: AppTheme.successColor,
                                  ),
                                  SizedBox(width: 16),
                                  _StatCard(
                                    label: _getLocalizedText(
                                      'vendors.expiringSoon',
                                    ),
                                    value: vendors
                                        .where(
                                          (v) =>
                                              v.subscriptionStatus ==
                                                  'Expiring Soon' ||
                                              v.subscriptionStatus ==
                                                  'Expiring Very Soon',
                                        )
                                        .length
                                        .toString(),
                                    color: AppTheme.warningColor,
                                  ),
                                  SizedBox(width: 16),
                                  _StatCard(
                                    label: _getLocalizedText('vendors.expired'),
                                    value: vendors
                                        .where(
                                          (v) =>
                                              v.subscriptionStatus == 'Expired',
                                        )
                                        .length
                                        .toString(),
                                    color: AppTheme.errorColor,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],

                        // Pagination
                        if (totalPages > 1) ...[
                          SizedBox(height: 20),
                          Container(
                            width: double.infinity,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                IconButton(
                                  icon: Icon(
                                    Icons.chevron_left,
                                    color: AppTheme.primaryColor,
                                  ),
                                  onPressed: page > 1
                                      ? () => setState(() {
                                          page -= 1;
                                          _fetchVendors();
                                        })
                                      : null,
                                ),
                                Text(
                                  '$page / $totalPages',
                                  style: TextStyle(color: AppTheme.darkColor),
                                ),
                                IconButton(
                                  icon: Icon(
                                    Icons.chevron_right,
                                    color: AppTheme.primaryColor,
                                  ),
                                  onPressed: page < totalPages
                                      ? () => setState(() {
                                          page += 1;
                                          _fetchVendors();
                                        })
                                      : null,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
          ),
        ),
        // Show subscription assignment dialog
        if (showSubscriptionDialog)
          SubscriptionAssignmentDialog(
            onClose: _closeDialogs,
            roleid: selectedVendor!.roleId,
            onAssign: _onSubscriptionAssigned,
            vendorId: selectedVendor?.userId,
          ),
      ],
    );
  }

  Widget _buildWideView() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: [
          DataColumn(
            label: Text(
              _getLocalizedText('vendors.name'),
              style: TextStyle(
                color: AppTheme.primaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          DataColumn(
            label: Text(
              _getLocalizedText('vendors.email'),
              style: TextStyle(
                color: AppTheme.primaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          DataColumn(
            label: Text(
              _getLocalizedText('vendors.status'),
              style: TextStyle(
                color: AppTheme.primaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          DataColumn(
            label: Text(
              _getLocalizedText('vendors.actions'),
              style: TextStyle(
                color: AppTheme.primaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
        rows: vendors
            .map(
              (vendor) => DataRow(
                cells: [
                  DataCell(
                    Text(
                      vendor.name,
                      style: TextStyle(color: AppTheme.darkColor),
                    ),
                  ),
                  DataCell(
                    Text(
                      vendor.email,
                      style: TextStyle(color: AppTheme.darkColor),
                    ),
                  ),
                  DataCell(
                    Text(
                      vendor.isActive == 1
                          ? _getLocalizedText('vendors.active')
                          : _getLocalizedText('vendors.inactive'),
                      style: TextStyle(
                        color: vendor.isActive == 1
                            ? AppTheme.successColor
                            : AppTheme.errorColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  DataCell(
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.edit, color: AppTheme.primaryColor),
                          tooltip: _getLocalizedText('vendors.edit'),
                          onPressed: () => _onEdit(vendor),
                        ),
                        IconButton(
                          icon: Icon(Icons.delete, color: AppTheme.errorColor),
                          tooltip: _getLocalizedText('vendors.delete'),
                          onPressed: () => _onDelete(vendor),
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.assignment_ind,
                            color: AppTheme.infoColor,
                          ),
                          tooltip: _getLocalizedText(
                            'vendors.assignSubscription',
                          ),
                          onPressed: () => _onAssignSubscription(vendor),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildMobileView() {
    return ListView.separated(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: vendors.length,
      separatorBuilder: (_, __) => SizedBox(height: 12),
      itemBuilder: (context, index) {
        final vendor = vendors[index];
        return Card(
          elevation: 2,
          color: AppTheme.whiteColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with avatar and basic info
                Row(
                  children: [
                    CircleAvatar(
                      backgroundImage: vendor.profileImage != null
                          ? NetworkImage(vendor.profileImage!)
                          : null,
                      child: vendor.profileImage == null
                          ? Icon(
                              Icons.person,
                              color: AppTheme.darkColor.withOpacity(0.4),
                            )
                          : null,
                      radius: 24,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            vendor.name,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: AppTheme.darkColor,
                            ),
                          ),
                          Text(
                            vendor.email,
                            style: TextStyle(
                              color: AppTheme.darkColor.withOpacity(0.7),
                              fontSize: 14,
                            ),
                          ),
                          if (vendor.phone.isNotEmpty)
                            Text(
                              vendor.phone,
                              style: TextStyle(
                                color: AppTheme.darkColor.withOpacity(0.5),
                                fontSize: 12,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: vendor.isActive == 1
                            ? AppTheme.successColor.withOpacity(0.1)
                            : AppTheme.errorColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        vendor.isActive == 1
                            ? _getLocalizedText('vendors.active')
                            : _getLocalizedText('vendors.inactive'),
                        style: TextStyle(
                          color: vendor.isActive == 1
                              ? AppTheme.successColor
                              : AppTheme.errorColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 12),

                // Vendor details section
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.lightInfoColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppTheme.lightInfoColor.withOpacity(0.3),
                    ),
                  ),
                  child: Column(
                    children: [
                      // Subscription status
                      Row(
                        children: [
                          Icon(
                            Icons.subscriptions,
                            size: 16,
                            color: AppTheme.infoColor,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Subscription: ${vendor.subscriptionStatus ?? 'No Subscription'}',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.darkColor.withOpacity(0.7),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8),

                      // Address if available
                      if (vendor.address.isNotEmpty) ...[
                        Row(
                          children: [
                            Icon(
                              Icons.location_on,
                              size: 16,
                              color: AppTheme.infoColor,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                vendor.address,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.darkColor.withOpacity(0.7),
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                      ],

                      // Created date if available
                    ],
                  ),
                ),

                SizedBox(height: 12),
                _buildDetailsSection(vendor),
                SizedBox(height: 12),
                _buildDocumentsSection(vendor),
                SizedBox(height: 12),

                // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: Icon(Icons.assignment_ind, size: 16),
                        label: Text(
                          _getLocalizedText('vendors.assignSubscription'),
                        ),
                        onPressed: () => _onAssignSubscription(vendor),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.infoColor,
                          foregroundColor: AppTheme.whiteColor,
                          minimumSize: Size(0, 36),
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: Icon(Icons.delete, size: 16),
                        label: Text(_getLocalizedText('vendors.delete')),
                        onPressed: () => _onDelete(vendor),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.errorColor,
                          side: BorderSide(color: AppTheme.errorColor),
                          minimumSize: Size(0, 36),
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
    );
  }

  Widget _buildDetailsSection(Vendor vendor) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.lightInfoColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.lightInfoColor.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow(
            Icons.business,
            context.tr('vendors.role').replaceAll('{0}', vendor.roleName),
          ),
          if (vendor.ownerName != null && vendor.ownerName!.isNotEmpty)
            _buildInfoRow(
              Icons.person_pin,
              context
                  .tr('vendors.ownerName')
                  .replaceAll('{0}', vendor.ownerName!),
            ),
          if (vendor.identityNumber != null &&
              vendor.identityNumber!.isNotEmpty)
            _buildInfoRow(
              Icons.badge,
              context
                  .tr('vendors.identityNumber')
                  .replaceAll('{0}', vendor.identityNumber!),
            ),
          if (vendor.taxNumber != null && vendor.taxNumber!.isNotEmpty)
            _buildInfoRow(
              Icons.receipt,
              context
                  .tr('vendors.taxNumber')
                  .replaceAll('{0}', vendor.taxNumber!),
            ),
          if (vendor.commercialRegistrationNumber != null &&
              vendor.commercialRegistrationNumber!.isNotEmpty)
            _buildInfoRow(
              Icons.store,
              context
                  .tr('vendors.commercialRegNo')
                  .replaceAll('{0}', vendor.commercialRegistrationNumber!),
            ),
          if (vendor.createdAt.isNotEmpty)
            _buildInfoRow(
              Icons.calendar_today,
              context.tr('vendors.joined').replaceAll('{0}', vendor.createdAt),
            ),
        ],
      ),
    );
  }

  Widget _buildDocumentsSection(Vendor vendor) {
    final documents = {
      context.tr('vendors.commercialRegDoc'): vendor.commercialRegistrationDoc,
      context.tr('vendors.taxRegDoc'): vendor.taxRegistrationDoc,
      context.tr('vendors.identityDoc'): vendor.identityDoc,
      context.tr('vendors.signatureAuthDoc'): vendor.signatureAuthorizationDoc,
      context.tr('vendors.leaseOrOwnershipDoc'): vendor.leaseOrOwnershipDoc,
      context.tr('vendors.specialLicenseDoc'): vendor.specialLicenseDoc,
    };

    final availableDocs = documents.entries
        .where((e) => e.value != null && e.value!.isNotEmpty)
        .toList();

    if (availableDocs.isEmpty) {
      return SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr('vendors.documents'),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: AppTheme.darkColor,
          ),
        ),
        SizedBox(height: 8),
        Container(
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.lightSuccessColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: AppTheme.lightSuccessColor.withOpacity(0.3),
            ),
          ),
          child: Column(
            children: availableDocs
                .map(
                  (doc) => _buildDocumentButton(
                    doc.key,
                    'https://api.royzstore.com/${doc.value}',
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String text, {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppTheme.infoColor),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.darkColor.withOpacity(0.7),
              ),
              maxLines: maxLines,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentButton(String title, String url) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: TextButton.icon(
        icon: Icon(Icons.download_for_offline, color: AppTheme.successColor),
        label: Text(
          title,
          style: TextStyle(
            color: AppTheme.darkColor,
            decoration: TextDecoration.underline,
          ),
        ),
        onPressed: () => _launchURL(url),
        style: TextButton.styleFrom(
          padding: EdgeInsets.zero,
          alignment: Alignment.centerLeft,
        ),
      ),
    );
  }
}

  Future<void> _launchURL(String? url) async {


    final Uri uri = Uri.parse(url!);
    await launchUrl(uri, mode: LaunchMode.externalApplication);


  }

class _ActionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 32),
            SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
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
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.darkColor.withOpacity(0.7),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
