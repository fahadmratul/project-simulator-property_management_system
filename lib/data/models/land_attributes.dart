class LandAttributes {
  final String plotNumber;
  final String dimensions; // e.g. "50 x 80 ft"
  final double roadAccessWidthFeet; // e.g. 30 ft
  final String boundaryNorth;
  final String boundarySouth;
  final String boundaryEast;
  final String boundaryWest;
  final String landType; // Residential, Commercial, Industrial, Agricultural
  final String soilType; // Red soil, Sandy, Alluvial
  final bool hasElectricityConnection;
  final bool hasGasConnection;
  final bool isDemarcated;

  LandAttributes({
    required this.plotNumber,
    required this.dimensions,
    required this.roadAccessWidthFeet,
    this.boundaryNorth = '30ft Wide Road',
    this.boundarySouth = 'Plot #12B',
    this.boundaryEast = 'Park / Lake',
    this.boundaryWest = 'Plot #10',
    this.landType = 'Residential',
    this.soilType = 'Solid Red Soil',
    this.hasElectricityConnection = true,
    this.hasGasConnection = false,
    this.isDemarcated = true,
  });

  factory LandAttributes.fromJson(Map<String, dynamic> json) {
    return LandAttributes(
      plotNumber: json['plot_number'] ?? json['plotNumber'] ?? '',
      dimensions: json['dimensions'] ?? '',
      roadAccessWidthFeet: (json['road_access_width_feet'] ?? json['roadAccessWidthFeet'] ?? 25.0).toDouble(),
      boundaryNorth: json['boundary_north'] ?? json['boundaryNorth'] ?? '',
      boundarySouth: json['boundary_south'] ?? json['boundarySouth'] ?? '',
      boundaryEast: json['boundary_east'] ?? json['boundaryEast'] ?? '',
      boundaryWest: json['boundary_west'] ?? json['boundaryWest'] ?? '',
      landType: json['land_type'] ?? json['landType'] ?? 'Residential',
      soilType: json['soil_type'] ?? json['soilType'] ?? 'Solid Soil',
      hasElectricityConnection: json['has_electricity_connection'] ?? json['hasElectricityConnection'] ?? true,
      hasGasConnection: json['has_gas_connection'] ?? json['hasGasConnection'] ?? false,
      isDemarcated: json['is_demarcated'] ?? json['isDemarcated'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'plot_number': plotNumber,
      'dimensions': dimensions,
      'road_access_width_feet': roadAccessWidthFeet,
      'boundary_north': boundaryNorth,
      'boundary_south': boundarySouth,
      'boundary_east': boundaryEast,
      'boundary_west': boundaryWest,
      'land_type': landType,
      'soil_type': soilType,
      'has_electricity_connection': hasElectricityConnection,
      'has_gas_connection': hasGasConnection,
      'is_demarcated': isDemarcated,
    };
  }
}
