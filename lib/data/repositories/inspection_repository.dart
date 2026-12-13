import 'package:get/get.dart';
import '../models/inspection_model.dart';
import '../../core/constants/mock_data.dart';

class InspectionRepository extends GetxService {
  final RxList<InspectionModel> inspections = <InspectionModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    inspections.assignAll(MockData.sampleInspections);
  }

  List<InspectionModel> getInspectionsForProperty(String propertyId) {
    return inspections.where((i) => i.propertyId == propertyId).toList();
  }

  Future<void> addInspection(InspectionModel inspection) async {
    await Future.delayed(const Duration(milliseconds: 500));
    inspections.insert(0, inspection);
  }
}
