class Vendor {
  final int userId;
  final String name;
  final String email;
  final String phone;
  final String address;
  final String? profileImage;
  final int isActive;
  final int isVerified;
  final String createdAt;
  final int roleId;
  final String roleName;
  final String? businessName;
  final String? businessLicense;
  final String? businessAddress;
  final String? businessPhone;
  final String? businessEmail;
  final String? businessWebsite;
  final int? vendorTypeId;
  final String? typeName;
  final double? commissionRate;
  final int? subscriptionId;
  final String? startDate;
  final String? endDate;
  final String? subscriptionStatus;
  final String? paymentStatus;
  final double? amountPaid;
  final int? autoRenew;
  final int? packageId;
  final String? packageName;
  final double? packagePrice;
  final int? durationMonths;
  final int? daysRemaining;
  final String? ownerName;
  final String? identityNumber;
  final String? taxNumber;
  final String? commercialRegistrationNumber;
  final String? commercialRegistrationDoc;
  final String? taxRegistrationDoc;
  final String? identityDoc;
  final String? signatureAuthorizationDoc;
  final String? leaseOrOwnershipDoc;
  final String? specialLicenseDoc;

  Vendor({
    required this.userId,
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    this.profileImage,
    required this.isActive,
    required this.isVerified,
    required this.createdAt,
    required this.roleId,
    required this.roleName,
    this.businessName,
    this.businessLicense,
    this.businessAddress,
    this.businessPhone,
    this.businessEmail,
    this.businessWebsite,
    this.vendorTypeId,
    this.typeName,
    this.commissionRate,
    this.subscriptionId,
    this.startDate,
    this.endDate,
    this.subscriptionStatus,
    this.paymentStatus,
    this.amountPaid,
    this.autoRenew,
    this.packageId,
    this.packageName,
    this.packagePrice,
    this.durationMonths,
    this.daysRemaining,
    this.ownerName,
    this.identityNumber,
    this.taxNumber,
    this.commercialRegistrationNumber,
    this.commercialRegistrationDoc,
    this.taxRegistrationDoc,
    this.identityDoc,
    this.signatureAuthorizationDoc,
    this.leaseOrOwnershipDoc,
    this.specialLicenseDoc,
  });

  static int _toInt(dynamic val, {int fallback = 0}) {
    return int.tryParse(val?.toString() ?? '') ?? fallback;
  }

  static double? _toDouble(dynamic val) {
    if (val == null) return null;
    return double.tryParse(val.toString());
  }
  
  static int? _toIntNullable(dynamic val) {
    if (val == null) return null;
    return int.tryParse(val.toString());
  }

  factory Vendor.fromJson(Map<String, dynamic> json) {
    return Vendor(
      userId: _toInt(json['user_id']),
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      profileImage: json['profile_image'],
      isActive: _toInt(json['is_active']),
      isVerified: _toInt(json['is_verified']),
      createdAt: json['created_at'] ?? '',
      roleId: _toInt(json['role_id']),
      roleName: json['role_name'] ?? '',
      businessName: json['business_name'],
      businessLicense: json['business_license'],
      businessAddress: json['business_address'],
      businessPhone: json['business_phone'],
      businessEmail: json['business_email'],
      businessWebsite: json['business_website'],
      vendorTypeId: _toIntNullable(json['vendor_type_id']),
      typeName: json['type_name'],
      commissionRate: _toDouble(json['commission_rate']),
      subscriptionId: _toIntNullable(json['subscription_id']),
      startDate: json['start_date'],
      endDate: json['end_date'],
      subscriptionStatus: json['subscriptionStatus']?.toString() ?? json['subscription_status']?.toString(),
      paymentStatus: json['payment_status'],
      amountPaid: _toDouble(json['amount_paid']),
      autoRenew: _toIntNullable(json['auto_renew']),
      packageId: _toIntNullable(json['package_id']),
      packageName: json['package_name'],
      packagePrice: _toDouble(json['package_price']),
      durationMonths: _toIntNullable(json['duration_months']),
      daysRemaining: _toIntNullable(json['daysRemaining'] ?? json['days_remaining']),
      ownerName: json['owner_name'],
      identityNumber: json['identity_number']?.toString(),
      taxNumber: json['tax_number']?.toString(),
      commercialRegistrationNumber: json['commercial_registration_number']?.toString(),
      commercialRegistrationDoc: json['commercial_registration_doc'],
      taxRegistrationDoc: json['tax_registration_doc'],
      identityDoc: json['identity_doc'],
      signatureAuthorizationDoc: json['signature_authorization_doc'],
      leaseOrOwnershipDoc: json['lease_or_ownership_doc'],
      specialLicenseDoc: json['special_license_doc'],
    );
  }
}