import 'package:get/get.dart';
import '../models/user_model.dart';
import '../models/complaint_model.dart';
import '../models/audit_log_model.dart';
import '../../core/constants/mock_data.dart';
import '../../core/services/storage_service.dart';
import 'auth_repository.dart';

class AdminRepository extends GetxService {
  final StorageService storageService;
  final RxList<ComplaintModel> complaints = <ComplaintModel>[].obs;
  final RxList<AuditLogModel> auditLogs = <AuditLogModel>[].obs;

  AdminRepository(this.storageService);

  @override
  void onInit() {
    super.onInit();
    final cachedReports = storageService.getReports();
    if (cachedReports != null) {
      complaints.assignAll(cachedReports);
    } else {
      complaints.assignAll(MockData.sampleComplaints);
      storageService.saveReports(complaints);
    }
    auditLogs.assignAll(MockData.sampleAuditLogs);
  }

  void addAuditLog(String action, String details, UserModel user) {
    final log = AuditLogModel(
      id: 'LOG-${DateTime.now().millisecondsSinceEpoch}',
      userId: user.id,
      userName: user.name,
      userRole: user.role,
      action: action,
      details: details,
      timestamp: DateTime.now(),
    );
    auditLogs.insert(0, log);
  }

  Future<void> submitComplaint(ComplaintModel complaint) async {
    await Future.delayed(const Duration(milliseconds: 300));
    complaints.insert(0, complaint);
    await storageService.saveReports(complaints.toList());
  }

  /// Admin-only: Update report status (Pending, Under Review, Fixed, Rejected) & feedback.
  Future<void> updateComplaintStatus(
    String id,
    String newStatus, {
    String? resolution,
  }) async {
    final authRepo = Get.find<AuthRepository>();
    authRepo.requireAdmin();

    final idx = complaints.indexWhere((c) => c.id == id);
    if (idx != -1) {
      complaints[idx] = complaints[idx].copyWith(
        status: newStatus,
        resolutionNotes: resolution,
        reviewedAt: DateTime.now(),
        reviewedBy: authRepo.currentUser.value?.name ?? 'Admin',
      );
      await storageService.saveReports(complaints.toList());
    }
  }
}
