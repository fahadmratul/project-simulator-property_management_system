import 'package:get/get.dart';
import '../models/verification_request_model.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/mock_data.dart';
import '../../core/services/storage_service.dart';
import 'auth_repository.dart';
import 'admin_repository.dart';

class VerificationRepository extends GetxService {
  final StorageService storageService;
  final RxList<VerificationRequestModel> requests = <VerificationRequestModel>[].obs;

  VerificationRepository(this.storageService);

  @override
  void onInit() {
    super.onInit();
    final cached = storageService.getVerificationRequests();
    if (cached != null) {
      requests.assignAll(cached);
    } else {
      requests.assignAll(MockData.sampleVerificationRequests);
      storageService.saveVerificationRequests(requests);
    }
  }

  Future<void> _persist() async {
    await storageService.saveVerificationRequests(requests.toList());
  }

  List<VerificationRequestModel> getRequestsForUser(String userId) {
    return requests.where((r) => r.userId == userId).toList();
  }

  VerificationRequestModel? getLatestRequestForUser(String userId) {
    return requests.firstWhereOrNull((r) => r.userId == userId);
  }

  /// User submits verification appeal + supporting document.
  Future<VerificationRequestModel> submitVerificationRequest({
    required String documentType,
    required String documentNumber,
    required String documentFileName,
    String notes = '',
  }) async {
    final authRepo = Get.find<AuthRepository>();
    final user = authRepo.currentUser.value;
    if (user == null) {
      throw Exception('You must be signed in to submit a verification request.');
    }
    if (user.isAdmin) {
      throw Exception('Administrator accounts do not use user verification appeals.');
    }

    await Future.delayed(const Duration(milliseconds: 400));

    final newRequest = VerificationRequestModel(
      id: 'VER-${DateTime.now().millisecondsSinceEpoch % 100000}',
      userId: user.id,
      username: user.username,
      userName: user.name,
      userEmail: user.email,
      userRole: user.role,
      documentType: documentType,
      documentNumber: documentNumber.trim(),
      documentFileName: documentFileName.trim(),
      documentUrl: 'private://verification-documents/${user.id}/$documentFileName',
      notes: notes.trim(),
      status: AppConstants.verificationPending,
      submittedAt: DateTime.now(),
    );

    requests.insert(0, newRequest);
    await _persist();
    await authRepo.markVerificationPending(user.id);

    final adminRepo = Get.find<AdminRepository>();
    adminRepo.addAuditLog(
      'Verification Appeal Submitted',
      'User ${user.name} (@${user.username}) submitted $documentType for verification.',
      user,
    );

    return newRequest;
  }

  /// Admin-only: Approve user verification request.
  Future<void> approveRequest(String requestId, {String? feedback}) async {
    final authRepo = Get.find<AuthRepository>();
    authRepo.requireAdmin();

    final idx = requests.indexWhere((r) => r.id == requestId);
    if (idx == -1) return;

    final req = requests[idx];
    final updated = req.copyWith(
      status: AppConstants.verificationVerified,
      adminFeedback: feedback ?? 'Identity documents verified by Administrator.',
      reviewedAt: DateTime.now(),
      reviewedByAdminId: authRepo.currentUser.value?.id,
    );
    requests[idx] = updated;
    await _persist();

    await authRepo.setUserVerificationStatus(
      req.userId,
      AppConstants.verificationVerified,
    );

    Get.find<AdminRepository>().addAuditLog(
      'Approved User Verification',
      'Verified user @${req.username} (${req.userName}).',
      authRepo.currentUser.value!,
    );
  }

  /// Admin-only: Reject user verification request.
  Future<void> rejectRequest(String requestId, {String? reason}) async {
    final authRepo = Get.find<AuthRepository>();
    authRepo.requireAdmin();

    final idx = requests.indexWhere((r) => r.id == requestId);
    if (idx == -1) return;

    final req = requests[idx];
    final finalReason = (reason != null && reason.trim().isNotEmpty)
        ? reason.trim()
        : 'Submitted document could not be validated. Please re-submit a clear scan.';

    final updated = req.copyWith(
      status: AppConstants.verificationRejected,
      adminFeedback: finalReason,
      reviewedAt: DateTime.now(),
      reviewedByAdminId: authRepo.currentUser.value?.id,
    );
    requests[idx] = updated;
    await _persist();

    await authRepo.setUserVerificationStatus(
      req.userId,
      AppConstants.verificationRejected,
      rejectionReason: finalReason,
    );

    Get.find<AdminRepository>().addAuditLog(
      'Rejected User Verification',
      'Rejected verification for @${req.username}: $finalReason',
      authRepo.currentUser.value!,
    );
  }
}
