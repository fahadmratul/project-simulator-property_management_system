import 'flat_attributes.dart';
import 'land_attributes.dart';

class PropertyModel {
  final String id;
  final String sellerId;
  final String sellerName;
  final String sellerPhone;
  final String sellerEmail;
  final String title;
  final String description;
  final String propertyType; // Flat or Land
  final double price;
  final double size; // e.g. 1850 sqft or 5 Katha
  final String sizeUnit; // sqft or Katha / Decimal
  final String division;
  final String district;
  final String area;
  final String address;
  final String status; // Draft, Pending, Approved, Available, Reserved, Sold, Rejected
  final bool isVerified;
  final List<String> images;
  final bool featured;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int viewsCount;
  final String? assignedAgentId;
  final String? assignedAgentName;
  final FlatAttributes? flatAttributes;
  final LandAttributes? landAttributes;

  PropertyModel({
    required this.id,
    required this.sellerId,
    required this.sellerName,
    required this.sellerPhone,
    required this.sellerEmail,
    required this.title,
    required this.description,
    required this.propertyType,
    required this.price,
    required this.size,
    required this.sizeUnit,
    required this.division,
    required this.district,
    required this.area,
    required this.address,
    required this.status,
    this.isVerified = false,
    required this.images,
    this.featured = false,
    required this.createdAt,
    required this.updatedAt,
    this.viewsCount = 0,
    this.assignedAgentId,
    this.assignedAgentName,
    this.flatAttributes,
    this.landAttributes,
  });

  bool get isFlat => propertyType.toLowerCase() == 'flat';
  bool get isLand => propertyType.toLowerCase() == 'land';

  String get formattedLocation => '$area, $district';
  String get fullLocation => '$address, $area, $district, $division';

  factory PropertyModel.fromJson(Map<String, dynamic> json) {
    return PropertyModel(
      id: json['id'] ?? '',
      sellerId: json['seller_id'] ?? json['sellerId'] ?? '',
      sellerName: json['seller_name'] ?? json['sellerName'] ?? '',
      sellerPhone: json['seller_phone'] ?? json['sellerPhone'] ?? '',
      sellerEmail: json['seller_email'] ?? json['sellerEmail'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      propertyType: json['property_type'] ?? json['propertyType'] ?? 'Flat',
      price: (json['price'] ?? 0).toDouble(),
      size: (json['size'] ?? 0).toDouble(),
      sizeUnit: json['size_unit'] ?? json['sizeUnit'] ?? 'sqft',
      division: json['division'] ?? 'Dhaka',
      district: json['district'] ?? 'Dhaka',
      area: json['area'] ?? '',
      address: json['address'] ?? '',
      status: json['status'] ?? 'Available',
      isVerified: json['is_verified'] ?? json['isVerified'] ?? false,
      images: json['images'] != null ? List<String>.from(json['images']) : [],
      featured: json['featured'] ?? false,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : DateTime.now(),
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : DateTime.now(),
      viewsCount: json['views_count'] ?? json['viewsCount'] ?? 0,
      assignedAgentId: json['assigned_agent_id'] ?? json['assignedAgentId'],
      assignedAgentName: json['assigned_agent_name'] ?? json['assignedAgentName'],
      flatAttributes: json['flat_attributes'] != null 
          ? FlatAttributes.fromJson(Map<String, dynamic>.from(json['flat_attributes'])) 
          : null,
      landAttributes: json['land_attributes'] != null 
          ? LandAttributes.fromJson(Map<String, dynamic>.from(json['land_attributes'])) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'seller_id': sellerId,
      'seller_name': sellerName,
      'seller_phone': sellerPhone,
      'seller_email': sellerEmail,
      'title': title,
      'description': description,
      'property_type': propertyType,
      'price': price,
      'size': size,
      'size_unit': sizeUnit,
      'division': division,
      'district': district,
      'area': area,
      'address': address,
      'status': status,
      'is_verified': isVerified,
      'images': images,
      'featured': featured,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'views_count': viewsCount,
      'assigned_agent_id': assignedAgentId,
      'assigned_agent_name': assignedAgentName,
      'flat_attributes': flatAttributes?.toJson(),
      'land_attributes': landAttributes?.toJson(),
    };
  }

  PropertyModel copyWith({
    String? title,
    String? description,
    double? price,
    double? size,
    String? sizeUnit,
    String? division,
    String? district,
    String? area,
    String? address,
    String? status,
    bool? isVerified,
    List<String>? images,
    bool? featured,
    DateTime? updatedAt,
    int? viewsCount,
    String? assignedAgentId,
    String? assignedAgentName,
    FlatAttributes? flatAttributes,
    LandAttributes? landAttributes,
  }) {
    return PropertyModel(
      id: id,
      sellerId: sellerId,
      sellerName: sellerName,
      sellerPhone: sellerPhone,
      sellerEmail: sellerEmail,
      title: title ?? this.title,
      description: description ?? this.description,
      propertyType: propertyType,
      price: price ?? this.price,
      size: size ?? this.size,
      sizeUnit: sizeUnit ?? this.sizeUnit,
      division: division ?? this.division,
      district: district ?? this.district,
      area: area ?? this.area,
      address: address ?? this.address,
      status: status ?? this.status,
      isVerified: isVerified ?? this.isVerified,
      images: images ?? this.images,
      featured: featured ?? this.featured,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      viewsCount: viewsCount ?? this.viewsCount,
      assignedAgentId: assignedAgentId ?? this.assignedAgentId,
      assignedAgentName: assignedAgentName ?? this.assignedAgentName,
      flatAttributes: flatAttributes ?? this.flatAttributes,
      landAttributes: landAttributes ?? this.landAttributes,
    );
  }
}
