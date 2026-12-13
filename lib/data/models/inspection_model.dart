class InspectionModel {
  final String id;
  final String propertyId;
  final String propertyTitle;
  final String propertyType;
  final String inspectorId;
  final String inspectorName;
  final DateTime inspectionDate;
  final double overallRating; // 1.0 to 5.0
  final Map<String, String> checklistItems; // Item Name -> Status (e.g. "Satisfactory", "Excellent", "Needs Repair")
  final String inspectorNotes;
  final List<String> inspectionImages;
  final String status; // Completed, Pending, Scheduled

  InspectionModel({
    required this.id,
    required this.propertyId,
    required this.propertyTitle,
    required this.propertyType,
    required this.inspectorId,
    required this.inspectorName,
    required this.inspectionDate,
    required this.overallRating,
    required this.checklistItems,
    required this.inspectorNotes,
    required this.inspectionImages,
    this.status = 'Completed',
  });

  factory InspectionModel.fromJson(Map<String, dynamic> json) {
    return InspectionModel(
      id: json['id'] ?? '',
      propertyId: json['property_id'] ?? json['propertyId'] ?? '',
      propertyTitle: json['property_title'] ?? json['propertyTitle'] ?? '',
      propertyType: json['property_type'] ?? json['propertyType'] ?? 'Flat',
      inspectorId: json['inspector_id'] ?? json['inspectorId'] ?? '',
      inspectorName: json['inspector_name'] ?? json['inspectorName'] ?? '',
      inspectionDate: json['inspection_date'] != null 
          ? DateTime.parse(json['inspection_date']) 
          : DateTime.now(),
      overallRating: (json['overall_rating'] ?? json['overallRating'] ?? 4.5).toDouble(),
      checklistItems: json['checklist_items'] != null 
          ? Map<String, String>.from(json['checklist_items']) 
          : {},
      inspectorNotes: json['inspector_notes'] ?? json['inspectorNotes'] ?? '',
      inspectionImages: json['inspection_images'] != null 
          ? List<String>.from(json['inspection_images']) 
          : [],
      status: json['status'] ?? 'Completed',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'property_id': propertyId,
      'property_title': propertyTitle,
      'property_type': propertyType,
      'inspector_id': inspectorId,
      'inspector_name': inspectorName,
      'inspection_date': inspectionDate.toIso8601String(),
      'overall_rating': overallRating,
      'checklist_items': checklistItems,
      'inspector_notes': inspectorNotes,
      'inspection_images': inspectionImages,
      'status': status,
    };
  }
}
