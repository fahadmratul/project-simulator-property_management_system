import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/requirement_controller.dart';
import '../../../data/models/property_model.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/routes/app_routes.dart';

class RequirementMatchingView extends GetView<RequirementController> {
  const RequirementMatchingView({super.key});

  void _showAddRequirementSheet(BuildContext context) {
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
            return SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Define Property Requirement', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary(context))),
                      IconButton(icon: const Icon(Icons.close), onPressed: () => Get.back()),
                    ],
                  ),
                  Text('Our matching engine will instantly scan all flats and land for high compatibility.', style: TextStyle(fontSize: 12, color: AppColors.textSecondary(context))),
                  const SizedBox(height: 16),

                  Text('Target Property Type', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary(context))),
                  const SizedBox(height: 8),
                  Obx(
                    () => Row(
                      children: ['Flat', 'Land', 'Any'].map((t) {
                        final isSel = controller.reqType.value == t;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(t),
                            selected: isSel,
                            onSelected: (_) => controller.reqType.value = t,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 14),

                  CustomTextField(
                    controller: controller.reqAreasController,
                    label: 'Preferred Areas / Locations',
                    hint: 'e.g. Gulshan 2, Banani, Purbachal',
                  ),
                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          controller: controller.minBudgetController,
                          label: 'Min Budget (৳)',
                          hint: '20000000',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: CustomTextField(
                          controller: controller.maxBudgetController,
                          label: 'Max Budget (৳)',
                          hint: '35000000',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          controller: controller.minSizeController,
                          label: 'Min Size (sqft / katha)',
                          hint: '1800',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: CustomTextField(
                          controller: controller.maxSizeController,
                          label: 'Max Size',
                          hint: '2500',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  CustomTextField(
                    controller: controller.notesController,
                    label: 'Additional Preferences & Notes',
                    hint: 'e.g. Must have elevator, 2 parking spaces, corner plot',
                    maxLines: 2,
                  ),
                  const SizedBox(height: 14),

                  Obx(
                    () => CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Urgent Purchase Requirement', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                      value: controller.urgent.value,
                      onChanged: (v) => controller.urgent.value = v ?? false,
                    ),
                  ),
                  const SizedBox(height: 20),

                  CustomButton(
                    text: 'Save & Find Matches',
                    onPressed: controller.addRequirement,
                    height: 48,
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.accentAdaptive(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Property Matching'),
        actions: [
          IconButton(
            tooltip: 'Add Requirement',
            icon: const Icon(Icons.add_rounded),
            onPressed: () => _showAddRequirementSheet(context),
          ),
        ],
      ),
      body: SafeArea(
        child: Obx(() {
          final requirements = controller.myRequirements;
          final selected = controller.selectedRequirement.value;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                color: AppColors.surfaceBg(context),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Your Saved Requirements',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.textSecondary(context)),
                        ),
                        TextButton.icon(
                          icon: const Icon(Icons.add, size: 14),
                          label: const Text('+ New', style: TextStyle(fontSize: 12)),
                          onPressed: () => _showAddRequirementSheet(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: requirements.map((req) {
                          final isSel = selected?.id == req.id;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text('${req.propertyType}: ${req.preferredAreas.isNotEmpty ? req.preferredAreas.first : req.preferredDistrict}'),
                              selected: isSel,
                              onSelected: (_) => controller.selectRequirement(req),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),

              if (selected != null)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Target: ${selected.propertyType} (${selected.preferredDistrict})',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15),
                            ),
                            if (selected.urgent)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(6)),
                                child: const Text('URGENT', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Budget: ${CurrencyFormatter.format(selected.minBudget)} - ${CurrencyFormatter.format(selected.maxBudget)} • Size: ${selected.minSize.toInt()}-${selected.maxSize.toInt()}',
                          style: const TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),

              Expanded(
                child: Obx(() {
                  final matches = controller.matchedListings;

                  if (matches.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.search_off_rounded, size: 54, color: AppColors.textMuted(context)),
                            const SizedBox(height: 14),
                            Text('No Matching Properties Found', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary(context))),
                            const SizedBox(height: 6),
                            Text(
                              'Try widening your budget range or preferred locations.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: AppColors.textSecondary(context)),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: matches.length,
                    itemBuilder: (context, index) {
                      final item = matches[index];
                      final PropertyModel prop = item['property'];
                      final int score = item['score'];
                      final List<String> reasons = item['reasons'];

                      return Card(
                        margin: const EdgeInsets.only(bottom: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(
                            color: score >= 80 ? Colors.green.shade400 : AppColors.border(context),
                            width: score >= 80 ? 1.5 : 1,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: score >= 80 ? Colors.green.shade700 : AppColors.accent,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.star_rounded, size: 14, color: Colors.white),
                                        const SizedBox(width: 4),
                                        Text(
                                          '$score% Match',
                                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    CurrencyFormatter.format(prop.price),
                                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: accent),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),

                              Text(
                                prop.title,
                                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.textPrimary(context)),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${prop.propertyType} • ${prop.size} ${prop.sizeUnit} • ${prop.area}, ${prop.district}',
                                style: TextStyle(fontSize: 12, color: AppColors.textSecondary(context)),
                              ),
                              const SizedBox(height: 8),

                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: reasons.map((r) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: AppColors.subtleBg(context),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(r, style: TextStyle(fontSize: 10, color: AppColors.textPrimary(context), fontWeight: FontWeight.w600)),
                                  );
                                }).toList(),
                              ),
                              const SizedBox(height: 10),
                              const Divider(height: 1),
                              const SizedBox(height: 6),

                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton.icon(
                                  icon: const Icon(Icons.arrow_forward_rounded, size: 14),
                                  label: const Text('View Matched Listing', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                                  onPressed: () => Get.toNamed('${Routes.propertyDetails}?id=${prop.id}', arguments: prop),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                }),
              ),
            ],
          );
        }),
      ),
    );
  }
}
