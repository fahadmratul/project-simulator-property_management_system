import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/document_model.dart';
import '../../../data/repositories/document_repository.dart';
import '../../../data/repositories/property_repository.dart';
import '../../../data/repositories/auth_repository.dart';

class DocumentController extends GetxController {
  final DocumentRepository documentRepo = Get.find<DocumentRepository>();
  final PropertyRepository propertyRepo = Get.find<PropertyRepository>();
  final AuthRepository authRepo = Get.find<AuthRepository>();

  final selectedFilter = 'All'.obs; // All, Verified, Pending, Rejected

  // Upload Document Form
  final docTitleController = TextEditingController();
  final selectedDocType = 'Title Deed (Kabala)'.obs;
  final isConfidential = true.obs;

  List<DocumentModel> get displayedDocuments {
    if (selectedFilter.value == 'All') {
      return documentRepo.documents;
    }
    return documentRepo.documents
        .where((d) => d.status.toLowerCase() == selectedFilter.value.toLowerCase())
        .toList();
  }

  bool get isAdmin => authRepo.currentUser.value?.isAdmin ?? false;

  void uploadDocument(String propertyId, String propertyTitle) {
    if (docTitleController.text.trim().isEmpty) {
      Get.snackbar('Title Required', 'Please enter a document title.');
      return;
    }

    final user = authRepo.currentUser.value;
    final newDoc = DocumentModel(
      id: 'DOC-${DateTime.now().millisecondsSinceEpoch % 10000}',
      propertyId: propertyId,
      propertyTitle: propertyTitle,
      title: docTitleController.text.trim(),
      documentType: selectedDocType.value,
      fileUrl: 'https://example.com/docs/${DateTime.now().millisecondsSinceEpoch}.pdf',
      fileSize: '2.5 MB',
      uploadedBy: user?.name ?? 'Salma Khan',
      uploadedAt: DateTime.now(),
      status: 'Pending',
      isConfidential: isConfidential.value,
    );

    documentRepo.uploadDocument(newDoc);
    docTitleController.clear();
    Get.back();
    Get.snackbar(
      'Document Uploaded',
      'Document submitted for administrative review & title verification.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green.shade700,
      colorText: Colors.white,
    );
  }

  void updateStatus(String documentId, String newStatus, {String? notes}) {
    documentRepo.updateDocumentStatus(documentId, newStatus, notes: notes);
    Get.snackbar('Status Updated', 'Document status changed to $newStatus.');
  }

  void deleteDocument(String documentId) {
    documentRepo.deleteDocument(documentId);
    Get.snackbar('Deleted', 'Document deleted.');
  }

  @override
  void onClose() {
    docTitleController.dispose();
    super.onClose();
  }
}
