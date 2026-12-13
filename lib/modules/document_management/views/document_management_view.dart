import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/document_controller.dart';
import '../../../data/models/document_model.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../app/theme/app_colors.dart';

class DocumentManagementView extends GetView<DocumentController> {
  const DocumentManagementView({super.key});

  void _showUploadDialog(BuildContext context) {
    final properties = controller.propertyRepo.properties;
    String selectedPropId = properties.isNotEmpty ? properties.first.id : 'PROP-101';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            final prop = properties.firstWhereOrNull((p) => p.id == selectedPropId) ?? properties.first;

            return Padding(
              padding: EdgeInsets.only(
                top: 20,
                left: 20,
                right: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Upload Property Document', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary(context))),
                        IconButton(icon: const Icon(Icons.close), onPressed: () => Get.back()),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text('Assign to Property', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary(context))),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      initialValue: selectedPropId,
                      isExpanded: true,
                      dropdownColor: AppColors.cardBg(context),
                      items: properties.map((p) => DropdownMenuItem(value: p.id, child: Text(p.title, overflow: TextOverflow.ellipsis))).toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => selectedPropId = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    Text('Document Type', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary(context))),
                    const SizedBox(height: 6),
                    Obx(
                      () => DropdownButtonFormField<String>(
                        initialValue: controller.selectedDocType.value,
                        isExpanded: true,
                        dropdownColor: AppColors.cardBg(context),
                        items: AppConstants.documentTypes.map((t) => DropdownMenuItem(value: t, child: Text(t, style: const TextStyle(fontSize: 13)))).toList(),
                        onChanged: (v) => controller.selectedDocType.value = v ?? AppConstants.documentTypes.first,
                      ),
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(
                      controller: controller.docTitleController,
                      label: 'Document Identification / Title',
                      hint: 'e.g. Registered Title Deed Saf Kabala #1024',
                    ),
                    const SizedBox(height: 12),
                    Obx(
                      () => CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Confidential Legal Document', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                        subtitle: const Text('Only authorized buyer, seller, and admin can view', style: TextStyle(fontSize: 11)),
                        value: controller.isConfidential.value,
                        onChanged: (v) => controller.isConfidential.value = v ?? true,
                      ),
                    ),
                    const SizedBox(height: 16),
                    CustomButton(
                      text: 'Upload & Submit for Verification',
                      icon: Icons.cloud_upload_outlined,
                      onPressed: () => controller.uploadDocument(prop.id, prop.title),
                      height: 48,
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Property Documents'),
        actions: [
          IconButton(
            tooltip: 'Upload Document',
            icon: const Icon(Icons.upload_file_rounded),
            onPressed: () => _showUploadDialog(context),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: ['All', 'Verified', 'Pending', 'Rejected'].map((s) {
                  return Obx(
                    () => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(s),
                        selected: controller.selectedFilter.value == s,
                        onSelected: (_) => controller.selectedFilter.value = s,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const Divider(height: 1),

            Expanded(
              child: Obx(() {
                final docs = controller.displayedDocuments;

                if (docs.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.folder_open_rounded, size: 60, color: AppColors.textMuted(context)),
                          const SizedBox(height: 16),
                          Text('No Documents in this Category', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary(context))),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.upload_file_rounded),
                            label: const Text('Upload Document'),
                            onPressed: () => _showUploadDialog(context),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    return _DocumentCard(doc: doc, controller: controller);
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _DocumentCard extends StatelessWidget {
  final DocumentModel doc;
  final DocumentController controller;

  const _DocumentCard({required this.doc, required this.controller});

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.accentAdaptive(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.red.withAlpha(25),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.picture_as_pdf_rounded, color: Colors.red, size: 28),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          StatusBadge(status: doc.status, compact: true),
                          if (doc.isConfidential)
                            const Row(
                              children: [
                                Icon(Icons.lock_outline_rounded, size: 12, color: Colors.amber),
                                SizedBox(width: 4),
                                Text('Restricted', style: TextStyle(fontSize: 10, color: Colors.amber, fontWeight: FontWeight.w700)),
                              ],
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        doc.title,
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.textPrimary(context)),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        doc.documentType,
                        style: TextStyle(fontSize: 12, color: accent, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Property: ${doc.propertyTitle}',
                        style: TextStyle(fontSize: 11, color: AppColors.textSecondary(context)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Size: ${doc.fileSize} • Uploaded ${DateFormatter.formatDate(doc.uploadedAt)}',
                  style: TextStyle(fontSize: 11, color: AppColors.textMuted(context)),
                ),
                Text('By: ${doc.uploadedBy}', style: TextStyle(fontSize: 11, color: AppColors.textSecondary(context))),
              ],
            ),
            if (doc.adminNotes != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.subtleBg(context),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Admin Note: ${doc.adminNotes}',
                  style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: AppColors.textSecondary(context)),
                ),
              ),
            ],
            if (controller.isAdmin) ...[
              const SizedBox(height: 10),
              const Divider(height: 1),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => controller.updateStatus(doc.id, 'Rejected', notes: 'Requires certified verification copy'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    ),
                    child: const Text('Reject', style: TextStyle(fontSize: 11)),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () => controller.updateStatus(doc.id, 'Verified', notes: 'Verified at Sub-Registry'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade700,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    ),
                    child: const Text('Verify Deed', style: TextStyle(fontSize: 11)),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
