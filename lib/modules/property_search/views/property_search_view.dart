import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/search_controller.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/property_card.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/routes/app_routes.dart';

class PropertySearchView extends GetView<SearchControllerPMS> {
  const PropertySearchView({super.key});

  void _showFilterModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final accent = AppColors.accentAdaptive(context);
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
                      Text(
                        'Filter Properties',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary(context)),
                      ),
                      TextButton(
                        onPressed: () {
                          controller.resetFilters();
                          Get.back();
                        },
                        child: const Text('Reset All'),
                      ),
                    ],
                  ),
                  const Divider(),
                  const SizedBox(height: 12),

                  Text('Property Type', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.textPrimary(context))),
                  const SizedBox(height: 8),
                  Obx(
                    () => Row(
                      children: [
                        _FilterChipBtn(
                          label: 'All',
                          isSelected: controller.selectedType.value == 'All',
                          onTap: () => controller.selectedType.value = 'All',
                        ),
                        const SizedBox(width: 8),
                        _FilterChipBtn(
                          label: 'Flat / Apt',
                          isSelected: controller.selectedType.value == 'Flat',
                          onTap: () => controller.selectedType.value = 'Flat',
                        ),
                        const SizedBox(width: 8),
                        _FilterChipBtn(
                          label: 'Land / Plot',
                          isSelected: controller.selectedType.value == 'Land',
                          onTap: () => controller.selectedType.value = 'Land',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  Text('Division', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.textPrimary(context))),
                  const SizedBox(height: 6),
                  Obx(
                    () => DropdownButtonFormField<String>(
                      initialValue: controller.selectedDivision.value,
                      dropdownColor: AppColors.cardBg(context),
                      decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 10)),
                      items: [
                        const DropdownMenuItem(value: 'All', child: Text('All Divisions')),
                        ...AppConstants.divisions.map((d) => DropdownMenuItem(value: d, child: Text(d))),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          controller.selectedDivision.value = val;
                          controller.selectedDistrict.value = 'All';
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

                  Obx(
                    () => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Price Range', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.textPrimary(context))),
                            Text(
                              'Up to ${CurrencyFormatter.format(controller.maxPrice.value)}',
                              style: TextStyle(fontWeight: FontWeight.w700, color: accent, fontSize: 13),
                            ),
                          ],
                        ),
                        Slider(
                          value: controller.maxPrice.value,
                          min: 5000000,
                          max: 100000000,
                          divisions: 19,
                          activeColor: accent,
                          label: CurrencyFormatter.format(controller.maxPrice.value),
                          onChanged: (val) => controller.maxPrice.value = val,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  Obx(() {
                    if (controller.selectedType.value != 'Land') {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Minimum Bedrooms (Flats)', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.textPrimary(context))),
                          const SizedBox(height: 8),
                          Row(
                            children: [0, 1, 2, 3, 4].map((bed) {
                              final isSel = controller.minBedrooms.value == bed;
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: InkWell(
                                  onTap: () => controller.minBedrooms.value = bed,
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: isSel ? AppColors.accent : AppColors.subtleBg(context),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      bed == 0 ? 'Any' : '$bed+',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                                        color: isSel ? Colors.white : AppColors.textPrimary(context),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 16),
                        ],
                      );
                    }
                    return const SizedBox.shrink();
                  }),

                  Obx(
                    () => SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Verified Properties Only', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      subtitle: Text('Listings with verified deeds and inspections', style: TextStyle(fontSize: 12, color: AppColors.textSecondary(context))),
                      value: controller.verifiedOnly.value,
                      activeThumbColor: AppColors.verified,
                      onChanged: (val) => controller.verifiedOnly.value = val,
                    ),
                  ),
                  const SizedBox(height: 24),

                  CustomButton(
                    text: 'Apply Filters',
                    onPressed: () => Get.back(),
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
        title: const Text('Search Properties'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              color: AppColors.surfaceBg(context),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller.searchInputController,
                      onChanged: controller.performSearch,
                      decoration: InputDecoration(
                        hintText: 'Search by location, ID (PROP-101), or title...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: Obx(
                          () => controller.searchQuery.value.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear_rounded, size: 18),
                                  onPressed: () {
                                    controller.searchInputController.clear();
                                    controller.performSearch('');
                                  },
                                )
                              : const SizedBox.shrink(),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  InkWell(
                    onTap: () => _showFilterModal(context),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: accent.withAlpha(25),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: accent.withAlpha(70)),
                      ),
                      child: Icon(Icons.tune_rounded, color: accent),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Obx(
                    () => Text(
                      '${controller.searchResults.length} Properties found',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.textSecondary(context)),
                    ),
                  ),
                  Obx(
                    () => (controller.selectedType.value != 'All' || controller.verifiedOnly.value)
                        ? TextButton(
                            onPressed: controller.resetFilters,
                            child: const Text('Clear Filters', style: TextStyle(fontSize: 12)),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),

            Expanded(
              child: Obx(() {
                final results = controller.searchResults;

                if (results.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.location_off_rounded, size: 60, color: AppColors.textMuted(context)),
                          const SizedBox(height: 16),
                          Text('No Matching Properties', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary(context))),
                          const SizedBox(height: 6),
                          Text('Try searching with a broader keyword or resetting filters.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary(context))),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: results.length,
                  itemBuilder: (context, index) {
                    final prop = results[index];
                    return PropertyCard(
                      property: prop,
                      isFavorite: controller.propertyRepo.isFavorite(prop.id),
                      isComparing: controller.propertyRepo.isComparing(prop.id),
                      onTap: () => Get.toNamed('${Routes.propertyDetails}?id=${prop.id}', arguments: prop),
                      onFavoriteTap: () => controller.propertyRepo.toggleFavorite(prop.id),
                      onCompareTap: () {
                        bool ok = controller.propertyRepo.toggleCompare(prop.id);
                        if (!ok) {
                          Get.snackbar('Limit Reached', 'You can compare maximum 4 properties.');
                        }
                      },
                    );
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

class _FilterChipBtn extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChipBtn({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.accent : AppColors.subtleBg(context),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? Colors.white : AppColors.textPrimary(context),
            ),
          ),
        ),
      ),
    );
  }
}
