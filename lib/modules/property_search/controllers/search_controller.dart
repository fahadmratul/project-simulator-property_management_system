import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/property_model.dart';
import '../../../data/repositories/property_repository.dart';

class SearchControllerPMS extends GetxController {
  final PropertyRepository propertyRepo = Get.find<PropertyRepository>();

  final searchInputController = TextEditingController();
  final searchQuery = ''.obs;

  // Filter criteria
  final selectedType = 'All'.obs;
  final selectedDivision = 'All'.obs;
  final selectedDistrict = 'All'.obs;
  final minPrice = 0.0.obs;
  final maxPrice = 100000000.0.obs; // 10 Crore
  final minSize = 0.0.obs;
  final maxSize = 10000.0.obs;
  final minBedrooms = 0.obs;
  final verifiedOnly = false.obs;
  final sortBy = 'newest'.obs;

  List<PropertyModel> get searchResults {
    return propertyRepo.searchProperties(
      query: searchQuery.value,
      propertyType: selectedType.value,
      division: selectedDivision.value,
      district: selectedDistrict.value,
      minPrice: minPrice.value > 0 ? minPrice.value : null,
      maxPrice: maxPrice.value < 100000000.0 ? maxPrice.value : null,
      minSize: minSize.value > 0 ? minSize.value : null,
      maxSize: maxSize.value < 10000.0 ? maxSize.value : null,
      minBedrooms: minBedrooms.value > 0 ? minBedrooms.value : null,
      verifiedOnly: verifiedOnly.value ? true : null,
      sortBy: sortBy.value,
    );
  }

  void performSearch(String q) {
    searchQuery.value = q;
  }

  void resetFilters() {
    selectedType.value = 'All';
    selectedDivision.value = 'All';
    selectedDistrict.value = 'All';
    minPrice.value = 0.0;
    maxPrice.value = 100000000.0;
    minSize.value = 0.0;
    maxSize.value = 10000.0;
    minBedrooms.value = 0;
    verifiedOnly.value = false;
    sortBy.value = 'newest';
  }

  @override
  void onClose() {
    searchInputController.dispose();
    super.onClose();
  }
}
