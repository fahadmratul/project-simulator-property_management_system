import 'package:get/get.dart';
import '../models/document_model.dart';
import '../../core/constants/mock_data.dart';

class DocumentRepository extends GetxService {
  final RxList<DocumentModel> documents = <DocumentModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    documents.assignAll(MockData.sampleDocuments);
  }

  List<DocumentModel> getDocumentsForProperty(String propertyId) {
    return documents.where((d) => d.propertyId == propertyId).toList();
  }

  Future<void> uploadDocument(DocumentModel document) async {
    await Future.delayed(const Duration(milliseconds: 500));
    documents.insert(0, document);
  }

  Future<void> updateDocumentStatus(String documentId, String newStatus, {String? notes}) async {
    final idx = documents.indexWhere((d) => d.id == documentId);
    if (idx != -1) {
      documents[idx] = documents[idx].copyWith(
        status: newStatus,
        adminNotes: notes,
      );
    }
  }

  Future<void> deleteDocument(String documentId) async {
    documents.removeWhere((d) => d.id == documentId);
  }
}
