import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/wishlist_controller.dart';
import '../../../core/widgets/property_card.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/routes/app_routes.dart';

class WishlistView extends GetView<WishlistController> {
  const WishlistView({super.key});

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.accentAdaptive(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Wishlist'),
        actions: [
          Obx(() {
            if (controller.propertyRepo.favoriteIds.isNotEmpty) {
              return TextButton(
                onPressed: controller.clearAll,
                child: const Text('Clear All', style: TextStyle(color: Colors.red)),
              );
            }
            return const SizedBox.shrink();
          }),
        ],
      ),
      body: SafeArea(
        child: Obx(() {
          final favorites = controller.favoriteProperties;

          if (favorites.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.red.withAlpha(25),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.favorite_border_rounded, size: 50, color: Colors.red),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Your Wishlist is Empty',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary(context),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Explore flats and land plots and tap the heart icon on any listing to save it here for later tracking.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textSecondary(context)),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.explore_rounded),
                      label: const Text('Browse Properties'),
                      onPressed: () => Get.toNamed(Routes.propertyListing),
                    ),
                  ],
                ),
              ),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Notification info banner
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: accent.withAlpha(20),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: accent.withAlpha(55)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.notifications_active_outlined, color: accent, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Tap any saved Flat or Land card to inspect full property details, documents, and pricing.',
                        style: TextStyle(fontSize: 12, color: AppColors.textPrimary(context)),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: favorites.length,
                  itemBuilder: (context, index) {
                    final prop = favorites[index];
                    return Column(
                      children: [
                        if (prop.status != 'Available')
                          Container(
                            margin: const EdgeInsets.only(bottom: 6),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.amber.withAlpha(35),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.amber.withAlpha(90)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.info_outline, size: 14, color: Colors.amber),
                                const SizedBox(width: 6),
                                Text(
                                  'Status Notice: This property is currently ${prop.status}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        PropertyCard(
                          key: ValueKey('wishlist_${prop.id}'),
                          property: prop,
                          isFavorite: true,
                          isComparing: controller.propertyRepo.isComparing(prop.id),
                          onTap: () => Get.toNamed(
                            '${Routes.propertyDetails}?id=${prop.id}',
                            arguments: {'propertyId': prop.id, 'property': prop},
                          ),
                          onFavoriteTap: () => controller.removeFavorite(prop.id),
                          onCompareTap: () => controller.propertyRepo.toggleCompare(prop.id),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
