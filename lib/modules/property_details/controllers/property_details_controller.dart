import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/property_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/property_repository.dart';
import '../../../data/repositories/inspection_repository.dart';
import '../../../data/repositories/document_repository.dart';
import '../../../data/repositories/admin_repository.dart';

class PropertyDetailsController extends GetxController {
  final PropertyRepository propertyRepo = Get.find<PropertyRepository>();
  final InspectionRepository inspectionRepo = Get.find<InspectionRepository>();
  final DocumentRepository documentRepo = Get.find<DocumentRepository>();
  final AuthRepository authRepo = Get.find<AuthRepository>();
  final AdminRepository adminRepo = Get.find<AdminRepository>();

  PropertyModel? _property;
  PropertyModel? get propertyOrNull => _property;
  PropertyModel get property => _property ?? propertyRepo.properties.first;

  final currentImageIndex = 0.obs;

  @override
  void onInit() {
    super.onInit();
    _resolveProperty();
    if (_property != null) {
      final id = _property!.id;
      Future.microtask(() => propertyRepo.incrementViews(id));
    }
  }

  void _resolveProperty() {
    final paramId = Get.parameters['id'];
    final args = Get.arguments;

    String? targetId = paramId;
    PropertyModel? fallbackModel;

    if (args is PropertyModel) {
      targetId ??= args.id;
      fallbackModel = args;
    } else if (args is Map) {
      if (args['propertyId'] is String) {
        targetId ??= args['propertyId'] as String;
      }
      if (args['property'] is PropertyModel) {
        fallbackModel = args['property'] as PropertyModel;
        targetId ??= fallbackModel.id;
      }
    } else if (args is String && args.isNotEmpty) {
      targetId ??= args;
    }

    if (targetId != null) {
      _property = propertyRepo.getPropertyById(targetId) ?? fallbackModel;
    } else if (fallbackModel != null) {
      _property = fallbackModel;
    } else if (propertyRepo.properties.isNotEmpty) {
      _property = propertyRepo.properties.first;
    }
  }

  bool get isAdmin => authRepo.isAdmin;
  bool get isFavorite => _property != null && propertyRepo.isFavorite(_property!.id);
  bool get isComparing => _property != null && propertyRepo.isComparing(_property!.id);

  void toggleFavorite() {
    if (_property == null) return;
    propertyRepo.toggleFavorite(_property!.id);
    update();
  }

  void toggleCompare() {
    if (_property == null) return;
    bool ok = propertyRepo.toggleCompare(_property!.id);
    if (!ok) {
      Get.snackbar('Limit Reached', 'You can compare maximum 4 properties at a time.');
    } else {
      update();
    }
  }

  Future<void> adminRemoveProperty() async {
    if (_property == null) return;
    try {
      final id = _property!.id;
      final title = _property!.title;
      await propertyRepo.adminRemoveProperty(id);
      if (authRepo.currentUser.value != null) {
        adminRepo.addAuditLog(
          'Admin Removed Property',
          'Removed listing $id ($title).',
          authRepo.currentUser.value!,
        );
      }
      Get.back();
      Get.snackbar(
        'Listing Removed',
        'Property has been removed from public listings, search, and wishlists.',
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Access Denied',
        e.toString().replaceAll('Exception: ', ''),
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
    }
  }

  int get inspectionsCount =>
      _property == null ? 0 : inspectionRepo.getInspectionsForProperty(_property!.id).length;
  int get documentsCount =>
      _property == null ? 0 : documentRepo.getDocumentsForProperty(_property!.id).length;
}
