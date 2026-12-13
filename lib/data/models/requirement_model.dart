class RequirementModel {
  final String id;
  final String buyerId;
  final String buyerName;
  final String buyerPhone;
  final String buyerEmail;
  final String propertyType; // Flat or Land or Any
  final String preferredDivision;
  final String preferredDistrict;
  final List<String> preferredAreas;
  final double minBudget;
  final double maxBudget;
  final double minSize;
  final double maxSize;
  final int? minBedrooms;
  final bool urgent;
  final String notes;
  final DateTime createdAt;

  RequirementModel({
    required this.id,
    required this.buyerId,
    required this.buyerName,
    required this.buyerPhone,
    required this.buyerEmail,
    required this.propertyType,
    required this.preferredDivision,
    required this.preferredDistrict,
    required this.preferredAreas,
    required this.minBudget,
    required this.maxBudget,
    required this.minSize,
    required this.maxSize,
    this.minBedrooms,
    this.urgent = false,
    this.notes = '',
    required this.createdAt,
  });

  factory RequirementModel.fromJson(Map<String, dynamic> json) {
    return RequirementModel(
      id: json['id'] ?? '',
      buyerId: json['buyer_id'] ?? json['buyerId'] ?? '',
      buyerName: json['buyer_name'] ?? json['buyerName'] ?? '',
      buyerPhone: json['buyer_phone'] ?? json['buyerPhone'] ?? '',
      buyerEmail: json['buyer_email'] ?? json['buyerEmail'] ?? '',
      propertyType: json['property_type'] ?? json['propertyType'] ?? 'Flat',
      preferredDivision: json['preferred_division'] ?? json['preferredDivision'] ?? 'Dhaka',
      preferredDistrict: json['preferred_district'] ?? json['preferredDistrict'] ?? 'Dhaka',
      preferredAreas: json['preferred_areas'] != null 
          ? List<String>.from(json['preferred_areas']) 
          : (json['preferredAreas'] != null ? List<String>.from(json['preferredAreas']) : []),
      minBudget: (json['min_budget'] ?? json['minBudget'] ?? 0).toDouble(),
      maxBudget: (json['max_budget'] ?? json['maxBudget'] ?? 0).toDouble(),
      minSize: (json['min_size'] ?? json['minSize'] ?? 0).toDouble(),
      maxSize: (json['max_size'] ?? json['maxSize'] ?? 0).toDouble(),
      minBedrooms: json['min_bedrooms'] ?? json['minBedrooms'],
      urgent: json['urgent'] ?? false,
      notes: json['notes'] ?? '',
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'buyer_id': buyerId,
      'buyer_name': buyerName,
      'buyer_phone': buyerPhone,
      'buyer_email': buyerEmail,
      'property_type': propertyType,
      'preferred_division': preferredDivision,
      'preferred_district': preferredDistrict,
      'preferred_areas': preferredAreas,
      'min_budget': minBudget,
      'max_budget': maxBudget,
      'min_size': minSize,
      'max_size': maxSize,
      'min_bedrooms': minBedrooms,
      'urgent': urgent,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
