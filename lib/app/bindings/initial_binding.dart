import 'package:get/get.dart';
import '../../core/services/storage_service.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/property_repository.dart';
import '../../data/repositories/inspection_repository.dart';
import '../../data/repositories/document_repository.dart';
import '../../data/repositories/admin_repository.dart';
import '../../data/repositories/verification_repository.dart';

class InitialBinding extends Bindings {
  final StorageService storageService;

  InitialBinding(this.storageService);

  @override
  void dependencies() {
    Get.put<StorageService>(storageService, permanent: true);
    Get.put<AuthRepository>(AuthRepository(storageService), permanent: true);
    Get.put<PropertyRepository>(PropertyRepository(storageService), permanent: true);
    Get.put<InspectionRepository>(InspectionRepository(), permanent: true);
    Get.put<DocumentRepository>(DocumentRepository(), permanent: true);
    Get.put<AdminRepository>(AdminRepository(storageService), permanent: true);
    Get.put<VerificationRepository>(VerificationRepository(storageService), permanent: true);
  }
}
