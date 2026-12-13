import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/inspection_model.dart';
import '../../../data/repositories/inspection_repository.dart';
import '../../../data/repositories/property_repository.dart';
import '../../../data/repositories/auth_repository.dart';

class InspectionController extends GetxController {
  final InspectionRepository inspectionRepo = Get.find<InspectionRepository>();
  final PropertyRepository propertyRepo = Get.find<PropertyRepository>();
  final AuthRepository authRepo = Get.find<AuthRepository>();

  final selectedPropertyId = 'All'.obs;

  // New Inspection Form
  final inspectorNameController = TextEditingController(text: 'Engr. Mahbubul Alam');
  final overallRating = 4.5.obs;
  final notesController = TextEditingController();
  final item1Controller = TextEditingController(text: 'Satisfactory, verified standard compliance');
  final item2Controller = TextEditingController(text: 'Good condition, no structural defects');
  final item3Controller = TextEditingController(text: 'Adequate, functions properly');

  List<InspectionModel> get displayedInspections {
    if (selectedPropertyId.value == 'All') {
      return inspectionRepo.inspections;
    }
    return inspectionRepo.getInspectionsForProperty(selectedPropertyId.value);
  }

  void addInspection(String propId, String propTitle, String propType) {
    final user = authRepo.currentUser.value;
    final Map<String, String> items = {};

    if (propType == 'Flat') {
      items['Electrical Systems'] = item1Controller.text;
      items['Plumbing & Drainage'] = item2Controller.text;
      items['Walls & Ceilings'] = item3Controller.text;
      items['Ventilation & Lighting'] = 'Satisfactory';
      items['Water Supply'] = 'Normal WASA pressure';
    } else {
      items['Boundary Demarcation'] = item1Controller.text;
      items['Road Access Condition'] = item2Controller.text;
      items['Surface & Drainage'] = item3Controller.text;
      items['Measurements'] = 'Verified against Mouza map';
    }

    final newInsp = InspectionModel(
      id: 'INSP-${DateTime.now().millisecondsSinceEpoch % 10000}',
      propertyId: propId,
      propertyTitle: propTitle,
      propertyType: propType,
      inspectorId: user?.id ?? 'USR-ADMIN-01',
      inspectorName: inspectorNameController.text.trim(),
      inspectionDate: DateTime.now(),
      overallRating: overallRating.value,
      checklistItems: items,
      inspectorNotes: notesController.text.trim().isNotEmpty
          ? notesController.text.trim()
          : 'Inspection successfully completed and verified.',
      inspectionImages: [
        'https://images.unsplash.com/photo-1600585154340-be6161a56a0c?w=400',
      ],
      status: 'Completed',
    );

    inspectionRepo.addInspection(newInsp);
    Get.back();
    Get.snackbar(
      'Inspection Recorded',
      'Property physical inspection has been recorded.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green.shade700,
      colorText: Colors.white,
    );
  }

  @override
  void onClose() {
    inspectorNameController.dispose();
    notesController.dispose();
    item1Controller.dispose();
    item2Controller.dispose();
    item3Controller.dispose();
    super.onClose();
  }
}
