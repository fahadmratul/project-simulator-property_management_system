import 'package:get/get.dart';
import '../../../data/models/property_model.dart';
import '../../../data/repositories/property_repository.dart';
import '../../../data/repositories/auth_repository.dart';

class ManagePropertyController extends GetxController {
  final PropertyRepository propertyRepo = Get.find<PropertyRepository>();
  final AuthRepository authRepo = Get.find<AuthRepository>();

  final selectedStatusFilter = 'All'.obs;

  List<PropertyModel> get myManagedProperties {
    final user = authRepo.currentUser.value;
    if (user == null) return [];

    List<PropertyModel> list;
    if (user.isAdmin) {
      list = propertyRepo.properties;
    } else if (user.isAgent) {
      list = propertyRepo.properties
          .where((p) => p.assignedAgentId == user.id || p.sellerId == user.id)
          .toList();
    } else {
      list = propertyRepo.properties.where((p) => p.sellerId == user.id).toList();
    }

    if (selectedStatusFilter.value != 'All') {
      list = list.where((p) => p.status.toLowerCase() == selectedStatusFilter.value.toLowerCase()).toList();
    }

    return list;
  }

  void setStatusFilter(String status) {
    selectedStatusFilter.value = status;
  }

  Future<void> updateStatus(String propertyId, String newStatus) async {
    await propertyRepo.updatePropertyStatus(propertyId, newStatus);
    Get.snackbar(
      'Status Updated',
      'Listing status has been changed to $newStatus.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  Future<void> deleteListing(String propertyId) async {
    await propertyRepo.deleteProperty(propertyId);
    Get.snackbar(
      'Listing Deleted',
      'The property listing has been removed.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}
