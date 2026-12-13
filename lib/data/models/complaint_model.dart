import '../../core/constants/app_constants.dart';

class ComplaintModel {
  final String id;
  final String propertyId;
  final String propertyTitle;
  final String submittedByUserId;
  final String submittedByUserName;
  final String submittedByRole;
  final String reason;
  final String subject;
  final String description;
  final String status; // Pending, Under Review, Fixed, Rejected
  final DateTime createdAt;
  final String? resolutionNotes; // Admin feedback / response to reporter
  final DateTime? reviewedAt;
  final String? reviewedBy;

  ComplaintModel({
    required this.id,
    required this.propertyId,
    required this.propertyTitle,
    required this.submittedByUserId,
    required this.submittedByUserName,
    this.submittedByRole = 'Buyer',
    this.reason = 'Other Issue',
    required this.subject,
    required this.description,
    this.status = AppConstants.reportPending,
    required this.createdAt,
    this.resolutionNotes,
    this.reviewedAt,
    this.reviewedBy,
  });

  factory ComplaintModel.fromJson(Map<String, dynamic> json) {
    return ComplaintModel(
      id: json['id'] ?? '',
      propertyId: json['property_id'] ?? json['propertyId'] ?? '',
      propertyTitle: json['property_title'] ?? json['propertyTitle'] ?? '',
      submittedByUserId: json['submitted_by_user_id'] ?? json['submittedByUserId'] ?? '',
      submittedByUserName: json['submitted_by_user_name'] ?? json['submittedByUserName'] ?? '',
      submittedByRole: json['submitted_by_role'] ?? json['submittedByRole'] ?? 'Buyer',
      reason: json['reason'] ?? 'Other Issue',
      subject: json['subject'] ?? '',
      description: json['description'] ?? '',
      status: json['status'] ?? AppConstants.reportPending,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : DateTime.now(),
      resolutionNotes: json['resolution_notes'] ?? json['resolutionNotes'],
      reviewedAt: json['reviewed_at'] != null ? DateTime.parse(json['reviewed_at']) : null,
      reviewedBy: json['reviewed_by'] ?? json['reviewedBy'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'property_id': propertyId,
      'property_title': propertyTitle,
      'submitted_by_user_id': submittedByUserId,
      'submitted_by_user_name': submittedByUserName,
      'submitted_by_role': submittedByRole,
      'reason': reason,
      'subject': subject,
      'description': description,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'resolution_notes': resolutionNotes,
      'reviewed_at': reviewedAt?.toIso8601String(),
      'reviewed_by': reviewedBy,
    };
  }

  ComplaintModel copyWith({
    String? status,
    String? resolutionNotes,
    DateTime? reviewedAt,
    String? reviewedBy,
  }) {
    return ComplaintModel(
      id: id,
      propertyId: propertyId,
      propertyTitle: propertyTitle,
      submittedByUserId: submittedByUserId,
      submittedByUserName: submittedByUserName,
      submittedByRole: submittedByRole,
      reason: reason,
      subject: subject,
      description: description,
      status: status ?? this.status,
      createdAt: createdAt,
      resolutionNotes: resolutionNotes ?? this.resolutionNotes,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      reviewedBy: reviewedBy ?? this.reviewedBy,
    );
  }
}
