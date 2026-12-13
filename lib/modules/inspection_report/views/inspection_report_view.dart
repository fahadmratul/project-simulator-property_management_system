import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/inspection_controller.dart';
import '../../../data/models/inspection_model.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../app/theme/app_colors.dart';

class InspectionReportView extends GetView<InspectionController> {
  const InspectionReportView({super.key});

  void _showAddInspectionDialog(BuildContext context) {
    final properties = controller.propertyRepo.properties;
    String selectedPropId = properties.isNotEmpty ? properties.first.id : 'PROP-101';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.85,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) {
            return StatefulBuilder(
              builder: (context, setState) {
                final currentProp = properties.firstWhereOrNull((p) => p.id == selectedPropId) ?? properties.first;
                final accent = AppColors.accentAdaptive(context);

                return SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Record Property Inspection', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary(context))),
                          IconButton(icon: const Icon(Icons.close), onPressed: () => Get.back()),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text('Select Property to Inspect', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary(context))),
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
                      const SizedBox(height: 14),
                      CustomTextField(
                        controller: controller.inspectorNameController,
                        label: 'Certified Inspector / Surveyor Name',
                        hint: 'e.g. Engr. Mahbubul Alam',
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Overall Condition Rating', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary(context))),
                          Obx(() => Text('${controller.overallRating.value.toStringAsFixed(1)} / 5.0', style: TextStyle(fontWeight: FontWeight.w700, color: accent))),
                        ],
                      ),
                      Obx(
                        () => Slider(
                          value: controller.overallRating.value,
                          min: 1.0,
                          max: 5.0,
                          divisions: 8,
                          label: controller.overallRating.value.toString(),
                          onChanged: (v) => controller.overallRating.value = v,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        currentProp.isFlat ? 'Flat Checklist Inspection Findings:' : 'Land Checklist Inspection Findings:',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.textPrimary(context)),
                      ),
                      const SizedBox(height: 10),
                      CustomTextField(
                        controller: controller.item1Controller,
                        label: currentProp.isFlat ? 'Electrical & Wiring' : 'Boundary Demarcation & Pillars',
                      ),
                      const SizedBox(height: 10),
                      CustomTextField(
                        controller: controller.item2Controller,
                        label: currentProp.isFlat ? 'Plumbing, Fixtures & Drains' : 'Road Access & Surface Condition',
                      ),
                      const SizedBox(height: 10),
                      CustomTextField(
                        controller: controller.item3Controller,
                        label: currentProp.isFlat ? 'Walls, Ceilings & Paint' : 'Drainage & Measurement Accuracy',
                      ),
                      const SizedBox(height: 14),
                      CustomTextField(
                        controller: controller.notesController,
                        label: 'Professional Surveyor Remarks',
                        hint: 'Summary of structural stability, code compliance, and observations',
                        maxLines: 3,
                      ),
                      const SizedBox(height: 20),
                      CustomButton(
                        text: 'Save Official Inspection Report',
                        onPressed: () => controller.addInspection(currentProp.id, currentProp.title, currentProp.propertyType),
                        height: 48,
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Property Inspection Reports'),
        actions: [
          IconButton(
            tooltip: 'Record Inspection',
            icon: const Icon(Icons.add_task_rounded),
            onPressed: () => _showAddInspectionDialog(context),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? Colors.amber.withAlpha(30) : const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: isDark ? Colors.amber.withAlpha(90) : const Color(0xFFFDE68A)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.shield_outlined, size: 20, color: isDark ? Colors.amberAccent : const Color(0xFFD97706)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Legal Note: An inspection report evaluates physical condition and specifications. It does not by itself establish legal title or title deed validity.',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? AppColors.textPrimaryDark : const Color(0xFF92400E),
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: Obx(() {
                final list = controller.displayedInspections;

                if (list.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.fact_check_outlined, size: 60, color: AppColors.textMuted(context)),
                          const SizedBox(height: 16),
                          Text('No Inspection Reports Found', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary(context))),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.add_task_rounded),
                            label: const Text('Record New Inspection'),
                            onPressed: () => _showAddInspectionDialog(context),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: list.length,
                  itemBuilder: (context, index) {
                    final insp = list[index];
                    return _InspectionCard(inspection: insp);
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

class _InspectionCard extends StatelessWidget {
  final InspectionModel inspection;

  const _InspectionCard({required this.inspection});

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.accentAdaptive(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.green.shade700,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.star_rounded, size: 14, color: Colors.white),
                          const SizedBox(width: 4),
                          Text('${inspection.overallRating} / 5.0', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: AppColors.subtleBg(context), borderRadius: BorderRadius.circular(6)),
                      child: Text(inspection.propertyType, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textPrimary(context))),
                    ),
                  ],
                ),
                Text(
                  DateFormatter.formatDate(inspection.inspectionDate),
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary(context)),
                ),
              ],
            ),
            const SizedBox(height: 10),

            Text(
              inspection.propertyTitle,
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.textPrimary(context)),
            ),
            const SizedBox(height: 4),
            Text(
              'Inspector: ${inspection.inspectorName}',
              style: TextStyle(fontSize: 12, color: accent, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 12),

            Text('Checklist Items Assessed:', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.textPrimary(context))),
            const SizedBox(height: 8),
            ...inspection.checklistItems.entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.check_circle_rounded, size: 15, color: AppColors.verified),
                    const SizedBox(width: 8),
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          style: TextStyle(fontSize: 12, color: AppColors.textPrimary(context)),
                          children: [
                            TextSpan(text: '${entry.key}: ', style: const TextStyle(fontWeight: FontWeight.w600)),
                            TextSpan(text: entry.value, style: TextStyle(color: AppColors.textSecondary(context))),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 8),

            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.subtleBg(context),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border(context)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.notes_rounded, size: 16, color: AppColors.textSecondary(context)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      inspection.inspectorNotes,
                      style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: AppColors.textSecondary(context)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
