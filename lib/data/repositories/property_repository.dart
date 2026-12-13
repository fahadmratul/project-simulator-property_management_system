import 'package:get/get.dart';
import '../models/property_model.dart';
import '../models/requirement_model.dart';
import '../../core/constants/mock_data.dart';
import '../../core/services/storage_service.dart';
import 'auth_repository.dart';

class PropertyRepository extends GetxService {
  final StorageService storageService;
  final RxList<PropertyModel> properties = <PropertyModel>[].obs;
  final RxList<String> favoriteIds = <String>[].obs;
  final RxList<String> compareIds = <String>[].obs;
  final RxList<RequirementModel> requirements = <RequirementModel>[].obs;

  PropertyRepository(this.storageService);

  @override
  void onInit() {
    super.onInit();
    final cachedProperties = storageService.getProperties();
    if (cachedProperties != null) {
      properties.assignAll(cachedProperties);
    } else {
      properties.assignAll(MockData.sampleProperties);
      storageService.saveProperties(properties);
    }
    requirements.assignAll(MockData.sampleRequirements);
    favoriteIds.assignAll(storageService.getFavorites());
    compareIds.assignAll(storageService.getCompareIds());
  }

  Future<void> _persistProperties() async {
    await storageService.saveProperties(properties.toList());
  }

  List<PropertyModel> get availableProperties =>
      properties.where((p) => p.status == 'Available').toList();

  List<PropertyModel> get flats =>
      properties.where((p) => p.isFlat && p.status == 'Available').toList();

  List<PropertyModel> get landListings =>
      properties.where((p) => p.isLand && p.status == 'Available').toList();

  List<PropertyModel> get favoriteProperties =>
      properties.where((p) => favoriteIds.contains(p.id)).toList();

  List<PropertyModel> get compareProperties =>
      properties.where((p) => compareIds.contains(p.id)).toList();

  // Wishlist toggle
  void toggleFavorite(String propertyId) {
    if (favoriteIds.contains(propertyId)) {
      favoriteIds.remove(propertyId);
    } else {
      favoriteIds.add(propertyId);
    }
    storageService.saveFavorites(favoriteIds.toList());
  }

  bool isFavorite(String propertyId) => favoriteIds.contains(propertyId);

  // Compare toggle (maximum 4 properties)
  bool toggleCompare(String propertyId) {
    if (compareIds.contains(propertyId)) {
      compareIds.remove(propertyId);
      storageService.saveCompareIds(compareIds.toList());
      return true;
    } else {
      if (compareIds.length >= 4) {
        return false; // Exceeded limit
      }
      compareIds.add(propertyId);
      storageService.saveCompareIds(compareIds.toList());
      return true;
    }
  }

  bool isComparing(String propertyId) => compareIds.contains(propertyId);
  void clearCompare() {
    compareIds.clear();
    storageService.saveCompareIds([]);
  }

  // Property CRUD
  PropertyModel? getPropertyById(String id) {
    return properties.firstWhereOrNull((p) => p.id == id);
  }

  void incrementViews(String id) {
    final idx = properties.indexWhere((p) => p.id == id);
    if (idx != -1) {
      final p = properties[idx];
      properties[idx] = p.copyWith(viewsCount: p.viewsCount + 1);
      _persistProperties();
    }
  }

  Future<void> addProperty(PropertyModel property) async {
    await Future.delayed(const Duration(milliseconds: 300));
    properties.insert(0, property);
    await _persistProperties();
  }

  Future<void> updateProperty(PropertyModel property) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final idx = properties.indexWhere((p) => p.id == property.id);
    if (idx != -1) {
      properties[idx] = property;
      await _persistProperties();
    }
  }

  Future<void> updatePropertyStatus(String id, String newStatus) async {
    final idx = properties.indexWhere((p) => p.id == id);
    if (idx != -1) {
      final p = properties[idx];
      properties[idx] = p.copyWith(
        status: newStatus,
        isVerified: newStatus == 'Available' ? true : p.isVerified,
        updatedAt: DateTime.now(),
      );
      await _persistProperties();
    }
  }

  Future<void> deleteProperty(String id) async {
    properties.removeWhere((p) => p.id == id);
    favoriteIds.remove(id);
    compareIds.remove(id);
    await _persistProperties();
    await storageService.saveFavorites(favoriteIds.toList());
    await storageService.saveCompareIds(compareIds.toList());
  }

  /// Admin-only: Remove any property listing (Flat or Land) from public listings, search, and wishlists.
  Future<void> adminRemoveProperty(String id) async {
    final authRepo = Get.find<AuthRepository>();
    authRepo.requireAdmin();
    await deleteProperty(id);
  }

  // Filter and Search
  List<PropertyModel> searchProperties({
    String query = '',
    String? propertyType,
    String? division,
    String? district,
    String? area,
    double? minPrice,
    double? maxPrice,
    double? minSize,
    double? maxSize,
    int? minBedrooms,
    bool? verifiedOnly,
    String sortBy = 'newest', // newest, price_low, price_high, size_large
  }) {
    List<PropertyModel> results = List.from(properties);

    if (query.isNotEmpty) {
      final q = query.toLowerCase();
      results = results.where((p) {
        return p.title.toLowerCase().contains(q) ||
            p.id.toLowerCase().contains(q) ||
            p.area.toLowerCase().contains(q) ||
            p.district.toLowerCase().contains(q) ||
            p.address.toLowerCase().contains(q) ||
            p.description.toLowerCase().contains(q);
      }).toList();
    }

    if (propertyType != null && propertyType != 'All') {
      results = results.where((p) => p.propertyType.toLowerCase() == propertyType.toLowerCase()).toList();
    }

    if (division != null && division != 'All') {
      results = results.where((p) => p.division == division).toList();
    }

    if (district != null && district != 'All') {
      results = results.where((p) => p.district == district).toList();
    }

    if (area != null && area != 'All') {
      results = results.where((p) => p.area.toLowerCase().contains(area.toLowerCase())).toList();
    }

    if (minPrice != null && minPrice > 0) {
      results = results.where((p) => p.price >= minPrice).toList();
    }

    if (maxPrice != null && maxPrice > 0) {
      results = results.where((p) => p.price <= maxPrice).toList();
    }

    if (minSize != null && minSize > 0) {
      results = results.where((p) => p.size >= minSize).toList();
    }

    if (maxSize != null && maxSize > 0) {
      results = results.where((p) => p.size <= maxSize).toList();
    }

    if (minBedrooms != null && minBedrooms > 0) {
      results = results.where((p) {
        if (!p.isFlat || p.flatAttributes == null) return false;
        return p.flatAttributes!.bedrooms >= minBedrooms;
      }).toList();
    }

    if (verifiedOnly == true) {
      results = results.where((p) => p.isVerified).toList();
    }

    // Sort
    switch (sortBy) {
      case 'price_low':
        results.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'price_high':
        results.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'size_large':
        results.sort((a, b) => b.size.compareTo(a.size));
        break;
      case 'newest':
      default:
        results.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
    }

    return results;
  }

  // Requirement matching
  void addRequirement(RequirementModel requirement) {
    requirements.insert(0, requirement);
  }

  List<Map<String, dynamic>> matchPropertiesForRequirement(RequirementModel req) {
    List<Map<String, dynamic>> matchedList = [];

    for (var prop in properties) {
      if (prop.status != 'Available' && prop.status != 'Pending') continue;

      int score = 0;
      List<String> matchReasons = [];

      // Type match (30 points)
      if (req.propertyType == 'Any' || req.propertyType.toLowerCase() == prop.propertyType.toLowerCase()) {
        score += 30;
        matchReasons.add('Property Type Match (${prop.propertyType})');
      }

      // Location match (25 points)
      if (req.preferredAreas.isNotEmpty) {
        bool areaMatch = req.preferredAreas.any((a) => prop.area.toLowerCase().contains(a.toLowerCase()));
        if (areaMatch) {
          score += 25;
          matchReasons.add('Preferred Area Match (${prop.area})');
        } else if (req.preferredDistrict.toLowerCase() == prop.district.toLowerCase()) {
          score += 15;
          matchReasons.add('District Match (${prop.district})');
        }
      } else if (req.preferredDistrict.toLowerCase() == prop.district.toLowerCase()) {
        score += 25;
        matchReasons.add('District Match (${prop.district})');
      }

      // Budget match (25 points)
      if (prop.price >= req.minBudget && prop.price <= req.maxBudget) {
        score += 25;
        matchReasons.add('Within Budget Range');
      } else if (prop.price <= req.maxBudget * 1.15) {
        score += 15;
        matchReasons.add('Close to Budget Range');
      }

      // Size match (20 points)
      if (prop.size >= req.minSize && prop.size <= req.maxSize) {
        score += 20;
        matchReasons.add('Matches Size Requirements');
      }

      // Flat bedroom match
      if (prop.isFlat && req.minBedrooms != null && prop.flatAttributes != null) {
        if (prop.flatAttributes!.bedrooms >= req.minBedrooms!) {
          score += 10;
          matchReasons.add('Bedrooms Satisfied (${prop.flatAttributes!.bedrooms} Beds)');
        }
      }

      if (score >= 40) {
        matchedList.add({
          'property': prop,
          'score': score.clamp(0, 100),
          'reasons': matchReasons,
        });
      }
    }

    matchedList.sort((a, b) => (b['score'] as int).compareTo(a['score'] as int));
    return matchedList;
  }
}
