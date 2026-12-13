import 'package:get/get.dart';
import '../../../data/models/property_model.dart';
import '../../../data/repositories/property_repository.dart';

class WishlistController extends GetxController {
  final PropertyRepository propertyRepo = Get.find<PropertyRepository>();

  List<PropertyModel> get favoriteProperties => propertyRepo.favoriteProperties;

  void removeFavorite(String propertyId) {
    propertyRepo.toggleFavorite(propertyId);
    update();
  }

  void clearAll() {
    for (var id in List<String>.from(propertyRepo.favoriteIds)) {
      propertyRepo.toggleFavorite(id);
    }
    update();
  }
}
