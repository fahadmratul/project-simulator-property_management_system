class DocumentModel {
  final String id;
  final String propertyId;
  final String propertyTitle;
  final String title;
  final String documentType; // Deed, Mutation, Khatiyan, Building Approval, Tax Clearance
  final String fileUrl;
  final String fileSize; // e.g. "2.4 MB"
  final String uploadedBy;
  final DateTime uploadedAt;
  final String status; // Pending, Verified, Rejected, Missing_Info
  final String? adminNotes;
  final bool isConfidential;

  DocumentModel({
    required this.id,
    required this.propertyId,
    required this.propertyTitle,
    required this.title,
    required this.documentType,
    required this.fileUrl,
    required this.fileSize,
    required this.uploadedBy,
    required this.uploadedAt,
    this.status = 'Pending',
    this.adminNotes,
    this.isConfidential = true,
  });

  bool get isVerified => status.toLowerCase() == 'verified';

  factory DocumentModel.fromJson(Map<String, dynamic> json) {
    return DocumentModel(
      id: json['id'] ?? '',
      propertyId: json['property_id'] ?? json['propertyId'] ?? '',
      propertyTitle: json['property_title'] ?? json['propertyTitle'] ?? '',
      title: json['title'] ?? '',
      documentType: json['document_type'] ?? json['documentType'] ?? 'Title Deed (Kabala)',
      fileUrl: json['file_url'] ?? json['fileUrl'] ?? '',
      fileSize: json['file_size'] ?? json['fileSize'] ?? '1.5 MB',
      uploadedBy: json['uploaded_by'] ?? json['uploadedBy'] ?? '',
      uploadedAt: json['uploaded_at'] != null 
          ? DateTime.parse(json['uploaded_at']) 
          : DateTime.now(),
      status: json['status'] ?? 'Pending',
      adminNotes: json['admin_notes'] ?? json['adminNotes'],
      isConfidential: json['is_confidential'] ?? json['isConfidential'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'property_id': propertyId,
      'property_title': propertyTitle,
      'title': title,
      'document_type': documentType,
      'file_url': fileUrl,
      'file_size': fileSize,
      'uploaded_by': uploadedBy,
      'uploaded_at': uploadedAt.toIso8601String(),
      'status': status,
      'admin_notes': adminNotes,
      'is_confidential': isConfidential,
    };
  }

  DocumentModel copyWith({
    String? status,
    String? adminNotes,
  }) {
    return DocumentModel(
      id: id,
      propertyId: propertyId,
      propertyTitle: propertyTitle,
      title: title,
      documentType: documentType,
      fileUrl: fileUrl,
      fileSize: fileSize,
      uploadedBy: uploadedBy,
      uploadedAt: uploadedAt,
      status: status ?? this.status,
      adminNotes: adminNotes ?? this.adminNotes,
      isConfidential: isConfidential,
    );
  }
}
