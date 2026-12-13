import 'package:get/get.dart';
import '../../../data/models/property_model.dart';
import '../../../data/repositories/property_repository.dart';

class ListingController extends GetxController {
  final PropertyRepository propertyRepo = Get.find<PropertyRepository>();

  final selectedTypeFilter = 'All'.obs; // All, Flat, Land
  final verifiedOnlyFilter = false.obs;
  final sortBy = 'newest'.obs; // newest, price_low, price_high, size_large

  List<PropertyModel> get displayedProperties {
    return propertyRepo.searchProperties(
      propertyType: selectedTypeFilter.value,
      verifiedOnly: verifiedOnlyFilter.value ? true : null,
      sortBy: sortBy.value,
    ).where((p) => p.status == 'Available').toList();
  }

  void setTypeFilter(String type) {
    selectedTypeFilter.value = type;
  }

  void toggleVerifiedOnly() {
    verifiedOnlyFilter.value = !verifiedOnlyFilter.value;
  }

  void setSortBy(String sort) {
    sortBy.value = sort;
  }
}
