import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/listing_controller.dart';
import '../../../core/widgets/property_card.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/routes/app_routes.dart';

class PropertyListingView extends GetView<ListingController> {
  const PropertyListingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Available Properties'),
        actions: [
          IconButton(
            tooltip: 'Search & Advanced Filters',
            icon: const Icon(Icons.search_rounded),
            onPressed: () => Get.toNamed(Routes.propertySearch),
          ),
          Obx(() {
            final count = controller.propertyRepo.compareIds.length;
            return IconButton(
              tooltip: 'Compare ($count/4)',
              icon: Badge(
                isLabelVisible: count > 0,
                label: Text('$count'),
                child: const Icon(Icons.compare_arrows_rounded),
              ),
              onPressed: () => Get.toNamed(Routes.propertyComparison),
            );
          }),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Filter and Sort Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: AppColors.surfaceBg(context),
              child: Column(
                children: [
                  Row(
                    children: [
                      Obx(() => _FilterChip(
                            label: 'All Properties',
                            isSelected: controller.selectedTypeFilter.value == 'All',
                            onTap: () => controller.setTypeFilter('All'),
                          )),
                      const SizedBox(width: 8),
                      Obx(() => _FilterChip(
                            label: 'Flats & Apartments',
                            isSelected: controller.selectedTypeFilter.value == 'Flat',
                            onTap: () => controller.setTypeFilter('Flat'),
                          )),
                      const SizedBox(width: 8),
                      Obx(() => _FilterChip(
                            label: 'Land & Plots',
                            isSelected: controller.selectedTypeFilter.value == 'Land',
                            onTap: () => controller.setTypeFilter('Land'),
                          )),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Obx(
                        () => InkWell(
                          onTap: controller.toggleVerifiedOnly,
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: controller.verifiedOnlyFilter.value ? AppColors.verified.withAlpha(30) : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: controller.verifiedOnlyFilter.value ? AppColors.verified : AppColors.border(context),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  controller.verifiedOnlyFilter.value ? Icons.verified_rounded : Icons.verified_outlined,
                                  size: 14,
                                  color: controller.verifiedOnlyFilter.value ? AppColors.verified : AppColors.textSecondary(context),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Verified Only',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: controller.verifiedOnlyFilter.value ? FontWeight.w700 : FontWeight.w500,
                                    color: controller.verifiedOnlyFilter.value ? AppColors.verified : AppColors.textSecondary(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Obx(
                        () => DropdownButton<String>(
                          value: controller.sortBy.value,
                          dropdownColor: AppColors.cardBg(context),
                          underline: const SizedBox.shrink(),
                          icon: Icon(Icons.arrow_drop_down_rounded, color: AppColors.textPrimary(context)),
                          style: TextStyle(fontSize: 12, color: AppColors.textPrimary(context), fontWeight: FontWeight.w600),
                          items: const [
                            DropdownMenuItem(value: 'newest', child: Text('Sort: Newest First')),
                            DropdownMenuItem(value: 'price_low', child: Text('Price: Low to High')),
                            DropdownMenuItem(value: 'price_high', child: Text('Price: High to Low')),
                            DropdownMenuItem(value: 'size_large', child: Text('Size: Largest First')),
                          ],
                          onChanged: (val) {
                            if (val != null) controller.setSortBy(val);
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(height: 1),

            // Property List
            Expanded(
              child: Obx(() {
                final properties = controller.displayedProperties;

                if (properties.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.search_off_rounded, size: 64, color: AppColors.textMuted(context)),
                          const SizedBox(height: 16),
                          Text(
                            'No Properties Found',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary(context)),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Try adjusting your filters or resetting the category selection.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppColors.textSecondary(context)),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () {
                              controller.setTypeFilter('All');
                              controller.verifiedOnlyFilter.value = false;
                            },
                            child: const Text('Reset Filters'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: properties.length,
                  itemBuilder: (context, index) {
                    final property = properties[index];
                    return PropertyCard(
                      property: property,
                      isFavorite: controller.propertyRepo.isFavorite(property.id),
                      isComparing: controller.propertyRepo.isComparing(property.id),
                      onTap: () => Get.toNamed('${Routes.propertyDetails}?id=${property.id}', arguments: property),
                      onFavoriteTap: () => controller.propertyRepo.toggleFavorite(property.id),
                      onCompareTap: () {
                        bool ok = controller.propertyRepo.toggleCompare(property.id);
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

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.accent : AppColors.subtleBg(context),
            borderRadius: BorderRadius.circular(10),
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
