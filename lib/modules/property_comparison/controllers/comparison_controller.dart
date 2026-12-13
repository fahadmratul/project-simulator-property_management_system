import 'package:get/get.dart';
import '../../../data/models/property_model.dart';
import '../../../data/repositories/property_repository.dart';

class ComparisonController extends GetxController {
  final PropertyRepository propertyRepo = Get.find<PropertyRepository>();

  List<PropertyModel> get compareProperties => propertyRepo.compareProperties;

  void removeProperty(String id) {
    propertyRepo.toggleCompare(id);
    update();
  }

  void clearAll() {
    propertyRepo.clearCompare();
    update();
  }

  void addProperty(String id) {
    bool ok = propertyRepo.toggleCompare(id);
    if (!ok) {
      Get.snackbar('Limit Reached', 'You can compare maximum 4 properties.');
    }
    update();
  }
}
