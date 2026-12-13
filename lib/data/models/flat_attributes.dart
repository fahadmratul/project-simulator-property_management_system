class FlatAttributes {
  final int bedrooms;
  final int bathrooms;
  final int balconies;
  final int floorNumber;
  final int totalFloors;
  final String facingDirection; // North, South, East, West, North-East, etc.
  final String buildingName;
  final int yearBuilt;
  final bool parkingAvailable;
  final bool isFurnished;
  final bool hasLift;
  final bool hasGenerator;
  final double serviceCharge;

  FlatAttributes({
    required this.bedrooms,
    required this.bathrooms,
    this.balconies = 1,
    required this.floorNumber,
    required this.totalFloors,
    this.facingDirection = 'South',
    this.buildingName = '',
    this.yearBuilt = 2022,
    this.parkingAvailable = true,
    this.isFurnished = false,
    this.hasLift = true,
    this.hasGenerator = true,
    this.serviceCharge = 5000,
  });

  factory FlatAttributes.fromJson(Map<String, dynamic> json) {
    return FlatAttributes(
      bedrooms: json['bedrooms'] ?? 3,
      bathrooms: json['bathrooms'] ?? 3,
      balconies: json['balconies'] ?? 1,
      floorNumber: json['floor_number'] ?? json['floorNumber'] ?? 4,
      totalFloors: json['total_floors'] ?? json['totalFloors'] ?? 10,
      facingDirection: json['facing_direction'] ?? json['facingDirection'] ?? 'South',
      buildingName: json['building_name'] ?? json['buildingName'] ?? '',
      yearBuilt: json['year_built'] ?? json['yearBuilt'] ?? 2022,
      parkingAvailable: json['parking_available'] ?? json['parkingAvailable'] ?? true,
      isFurnished: json['is_furnished'] ?? json['isFurnished'] ?? false,
      hasLift: json['has_lift'] ?? json['hasLift'] ?? true,
      hasGenerator: json['has_generator'] ?? json['hasGenerator'] ?? true,
      serviceCharge: (json['service_charge'] ?? json['serviceCharge'] ?? 5000).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bedrooms': bedrooms,
      'bathrooms': bathrooms,
      'balconies': balconies,
      'floor_number': floorNumber,
      'total_floors': totalFloors,
      'facing_direction': facingDirection,
      'building_name': buildingName,
      'year_built': yearBuilt,
      'parking_available': parkingAvailable,
      'is_furnished': isFurnished,
      'has_lift': hasLift,
      'has_generator': hasGenerator,
      'service_charge': serviceCharge,
    };
  }
}
