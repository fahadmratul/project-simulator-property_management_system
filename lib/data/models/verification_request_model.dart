import '../../core/constants/app_constants.dart';

class VerificationRequestModel {
  final String id;
  final String userId;
  final String username;
  final String userName;
  final String userEmail;
  final String userRole;
  final String documentType;
  final String documentNumber;
  final String documentFileName;
  final String documentUrl;
  final String notes;
  final String status; // Pending, Verified, Rejected
  final String? adminFeedback;
  final DateTime submittedAt;
  final DateTime? reviewedAt;
  final String? reviewedByAdminId;

  VerificationRequestModel({
    required this.id,
    required this.userId,
    required this.username,
    required this.userName,
    required this.userEmail,
    required this.userRole,
    required this.documentType,
    required this.documentNumber,
    required this.documentFileName,
    required this.documentUrl,
    this.notes = '',
    this.status = AppConstants.verificationPending,
    this.adminFeedback,
    required this.submittedAt,
    this.reviewedAt,
    this.reviewedByAdminId,
  });

  bool get isPending => status == AppConstants.verificationPending;
  bool get isVerified => status == AppConstants.verificationVerified;
  bool get isRejected => status == AppConstants.verificationRejected;

  factory VerificationRequestModel.fromJson(Map<String, dynamic> json) {
    return VerificationRequestModel(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? json['userId'] ?? '',
      username: json['username'] ?? '',
      userName: json['user_name'] ?? json['userName'] ?? '',
      userEmail: json['user_email'] ?? json['userEmail'] ?? '',
      userRole: json['user_role'] ?? json['userRole'] ?? 'Buyer',
      documentType: json['document_type'] ?? json['documentType'] ?? 'National ID Card (NID)',
      documentNumber: json['document_number'] ?? json['documentNumber'] ?? '',
      documentFileName: json['document_file_name'] ?? json['documentFileName'] ?? 'document.pdf',
      documentUrl: json['document_url'] ?? json['documentUrl'] ?? '',
      notes: json['notes'] ?? '',
      status: json['status'] ?? AppConstants.verificationPending,
      adminFeedback: json['admin_feedback'] ?? json['adminFeedback'],
      submittedAt: json['submitted_at'] != null
          ? DateTime.parse(json['submitted_at'])
          : DateTime.now(),
      reviewedAt: json['reviewed_at'] != null
          ? DateTime.parse(json['reviewed_at'])
          : null,
      reviewedByAdminId: json['reviewed_by_admin_id'] ?? json['reviewedByAdminId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'username': username,
      'user_name': userName,
      'user_email': userEmail,
      'user_role': userRole,
      'document_type': documentType,
      'document_number': documentNumber,
      'document_file_name': documentFileName,
      'document_url': documentUrl,
      'notes': notes,
      'status': status,
      'admin_feedback': adminFeedback,
      'submitted_at': submittedAt.toIso8601String(),
      'reviewed_at': reviewedAt?.toIso8601String(),
      'reviewed_by_admin_id': reviewedByAdminId,
    };
  }

  VerificationRequestModel copyWith({
    String? status,
    String? adminFeedback,
    DateTime? reviewedAt,
    String? reviewedByAdminId,
  }) {
    return VerificationRequestModel(
      id: id,
      userId: userId,
      username: username,
      userName: userName,
      userEmail: userEmail,
      userRole: userRole,
      documentType: documentType,
      documentNumber: documentNumber,
      documentFileName: documentFileName,
      documentUrl: documentUrl,
      notes: notes,
      status: status ?? this.status,
      adminFeedback: adminFeedback ?? this.adminFeedback,
      submittedAt: submittedAt,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      reviewedByAdminId: reviewedByAdminId ?? this.reviewedByAdminId,
    );
  }
}
