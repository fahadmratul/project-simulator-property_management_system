import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/requirement_model.dart';
import '../../../data/models/property_model.dart';
import '../../../data/repositories/property_repository.dart';
import '../../../data/repositories/auth_repository.dart';

class RequirementController extends GetxController {
  final PropertyRepository propertyRepo = Get.find<PropertyRepository>();
  final AuthRepository authRepo = Get.find<AuthRepository>();

  final selectedRequirement = Rx<RequirementModel?>(null);

  // Form Controllers for creating requirement
  final reqType = 'Flat'.obs;
  final reqDivision = 'Dhaka'.obs;
  final reqDistrict = 'Dhaka'.obs;
  final reqAreasController = TextEditingController(text: 'Gulshan 2, Banani');
  final minBudgetController = TextEditingController(text: '20000000');
  final maxBudgetController = TextEditingController(text: '35000000');
  final minSizeController = TextEditingController(text: '1800');
  final maxSizeController = TextEditingController(text: '2600');
  final minBedrooms = 3.obs;
  final urgent = true.obs;
  final notesController = TextEditingController(text: 'Looking for south-facing flat with elevator and generator.');

  @override
  void onInit() {
    super.onInit();
    if (propertyRepo.requirements.isNotEmpty) {
      selectedRequirement.value = propertyRepo.requirements.first;
    }
  }

  List<RequirementModel> get myRequirements => propertyRepo.requirements;

  List<Map<String, dynamic>> get matchedListings {
    final req = selectedRequirement.value;
    if (req == null) return [];
    return propertyRepo.matchPropertiesForRequirement(req);
  }

  void selectRequirement(RequirementModel req) {
    selectedRequirement.value = req;
  }

  void addRequirement() {
    final user = authRepo.currentUser.value;
    final newReq = RequirementModel(
      id: 'REQ-${DateTime.now().millisecondsSinceEpoch % 10000}',
      buyerId: user?.id ?? 'USR-BUYER-01',
      buyerName: user?.name ?? 'Rahim Chowdhury',
      buyerPhone: user?.phone ?? '+880 1711 000111',
      buyerEmail: user?.email ?? 'buyer@pms.com',
      propertyType: reqType.value,
      preferredDivision: reqDivision.value,
      preferredDistrict: reqDistrict.value,
      preferredAreas: reqAreasController.text.split(',').map((s) => s.trim()).toList(),
      minBudget: double.tryParse(minBudgetController.text) ?? 15000000,
      maxBudget: double.tryParse(maxBudgetController.text) ?? 35000000,
      minSize: double.tryParse(minSizeController.text) ?? 1500,
      maxSize: double.tryParse(maxSizeController.text) ?? 3000,
      minBedrooms: reqType.value == 'Flat' ? minBedrooms.value : null,
      urgent: urgent.value,
      notes: notesController.text.trim(),
      createdAt: DateTime.now(),
    );

    propertyRepo.addRequirement(newReq);
    selectedRequirement.value = newReq;
    Get.back();
    Get.snackbar(
      'Requirement Created',
      'Searching database for properties matching your criteria...',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green.shade700,
      colorText: Colors.white,
    );
  }

  @override
  void onClose() {
    reqAreasController.dispose();
    minBudgetController.dispose();
    maxBudgetController.dispose();
    minSizeController.dispose();
    maxSizeController.dispose();
    notesController.dispose();
    super.onClose();
  }
}
