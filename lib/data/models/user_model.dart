import '../../core/constants/app_constants.dart';

class UserModel {
  final String id;
  final String username;
  final String name;
  final String email;
  final String phone;
  final String role; // Customer, Buyer, Seller, Agent, Admin
  final String? avatarUrl;
  final String verificationStatus; // Not Verified, Pending, Verified, Rejected
  final String? verificationRejectionReason;
  final DateTime? verificationSubmittedAt;
  final DateTime createdAt;
  final String? companyName;
  final String? licenseNumber;

  UserModel({
    required this.id,
    String? username,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    this.avatarUrl,
    String? verificationStatus,
    bool isVerified = false,
    this.verificationRejectionReason,
    this.verificationSubmittedAt,
    required this.createdAt,
    this.companyName,
    this.licenseNumber,
  })  : username = (username != null && username.isNotEmpty)
            ? username
            : email.split('@').first.toLowerCase().replaceAll(RegExp(r'[^a-z0-9_]'), '_'),
        verificationStatus = verificationStatus ??
            (isVerified ? AppConstants.verificationVerified : AppConstants.verificationNotVerified);

  bool get isVerified => verificationStatus == AppConstants.verificationVerified;
  bool get isCustomer => role.toLowerCase() == 'customer';
  bool get isBuyer => role.toLowerCase() == 'buyer' || isCustomer;
  bool get isSeller => role.toLowerCase() == 'seller';
  bool get isAgent => role.toLowerCase() == 'agent';
  bool get isAdmin => role.toLowerCase() == 'admin';

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final bool legacyVerified = json['is_verified'] ?? json['isVerified'] ?? false;
    final String? statusStr = json['verification_status'] ?? json['verificationStatus'];
    return UserModel(
      id: json['id'] ?? '',
      username: json['username'],
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      role: json['role'] ?? 'Buyer',
      avatarUrl: json['avatar_url'] ?? json['avatarUrl'],
      verificationStatus: statusStr ??
          (legacyVerified ? AppConstants.verificationVerified : AppConstants.verificationNotVerified),
      isVerified: legacyVerified || statusStr == AppConstants.verificationVerified,
      verificationRejectionReason: json['verification_rejection_reason'] ?? json['verificationRejectionReason'],
      verificationSubmittedAt: json['verification_submitted_at'] != null
          ? DateTime.parse(json['verification_submitted_at'])
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      companyName: json['company_name'],
      licenseNumber: json['license_number'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
      'avatar_url': avatarUrl,
      'is_verified': isVerified,
      'verification_status': verificationStatus,
      'verification_rejection_reason': verificationRejectionReason,
      'verification_submitted_at': verificationSubmittedAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'company_name': companyName,
      'license_number': licenseNumber,
    };
  }

  UserModel copyWith({
    String? username,
    String? name,
    String? phone,
    String? role,
    String? avatarUrl,
    bool? isVerified,
    String? verificationStatus,
    String? verificationRejectionReason,
    DateTime? verificationSubmittedAt,
    String? companyName,
    String? licenseNumber,
  }) {
    final resolvedStatus = verificationStatus ??
        (isVerified != null
            ? (isVerified ? AppConstants.verificationVerified : AppConstants.verificationNotVerified)
            : this.verificationStatus);
    return UserModel(
      id: id,
      username: username ?? this.username,
      name: name ?? this.name,
      email: email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      verificationStatus: resolvedStatus,
      isVerified: resolvedStatus == AppConstants.verificationVerified,
      verificationRejectionReason: verificationRejectionReason ?? this.verificationRejectionReason,
      verificationSubmittedAt: verificationSubmittedAt ?? this.verificationSubmittedAt,
      createdAt: createdAt,
      companyName: companyName ?? this.companyName,
      licenseNumber: licenseNumber ?? this.licenseNumber,
    );
  }
}
