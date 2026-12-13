import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/comparison_controller.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/routes/app_routes.dart';

class ComparisonView extends GetView<ComparisonController> {
  const ComparisonView({super.key});

  void _showAddPropertyPicker(BuildContext context) {
    final available = controller.propertyRepo.availableProperties
        .where((p) => !controller.propertyRepo.isComparing(p.id))
        .toList();

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Add Property to Compare', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary(context))),
              const SizedBox(height: 12),
              Expanded(
                child: available.isEmpty
                    ? Center(child: Text('All available properties are already added.', style: TextStyle(color: AppColors.textSecondary(context))))
                    : ListView.builder(
                        itemCount: available.length,
                        itemBuilder: (context, index) {
                          final p = available[index];
                          return ListTile(
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: SizedBox(
                                width: 50,
                                height: 50,
                                child: p.images.isNotEmpty
                                    ? Image.network(p.images.first, fit: BoxFit.cover)
                                    : Container(color: AppColors.subtleBg(context)),
                              ),
                            ),
                            title: Text(p.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                            subtitle: Text('${p.propertyType} • ${CurrencyFormatter.format(p.price)}', style: const TextStyle(fontSize: 12)),
                            trailing: IconButton(
                              icon: Icon(Icons.add_circle_outline_rounded, color: AppColors.accentAdaptive(context)),
                              onPressed: () {
                                Get.back();
                                controller.addProperty(p.id);
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.accentAdaptive(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Property Comparison'),
        actions: [
          Obx(() {
            if (controller.propertyRepo.compareIds.isNotEmpty) {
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
          final properties = controller.compareProperties;

          if (properties.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.compare_arrows_rounded, size: 64, color: AppColors.textMuted(context)),
                    const SizedBox(height: 16),
                    Text('No Properties to Compare', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary(context))),
                    const SizedBox(height: 8),
                    Text(
                      'Select between 2 and 4 properties from listings or search to compare their prices, specifications, and attributes side by side.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textSecondary(context)),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Choose Properties'),
                      onPressed: () => _showAddPropertyPicker(context),
                    ),
                  ],
                ),
              ),
            );
          }

          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 130,
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Properties:', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: AppColors.textPrimary(context))),
                            const SizedBox(height: 6),
                            Text('Comparing ${properties.length} of 4', style: TextStyle(fontSize: 12, color: AppColors.textSecondary(context))),
                            const SizedBox(height: 12),
                            if (properties.length < 4)
                              OutlinedButton.icon(
                                icon: const Icon(Icons.add, size: 14),
                                label: const Text('Add', style: TextStyle(fontSize: 11)),
                                onPressed: () => _showAddPropertyPicker(context),
                                style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4)),
                              ),
                          ],
                        ),
                      ),
                      ...properties.map(
                        (p) => Container(
                          width: 200,
                          margin: const EdgeInsets.only(right: 12),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.cardBg(context),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border(context)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: SizedBox(
                                      height: 100,
                                      width: double.infinity,
                                      child: p.images.isNotEmpty
                                          ? Image.network(p.images.first, fit: BoxFit.cover)
                                          : Container(color: AppColors.subtleBg(context)),
                                    ),
                                  ),
                                  Positioned(
                                    top: 4,
                                    right: 4,
                                    child: InkWell(
                                      onTap: () => controller.removeProperty(p.id),
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                                        child: const Icon(Icons.close_rounded, size: 14, color: Colors.white),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                p.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.textPrimary(context)),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                CurrencyFormatter.format(p.price),
                                style: TextStyle(fontWeight: FontWeight.w800, color: accent, fontSize: 14),
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton(
                                  onPressed: () => Get.toNamed('${Routes.propertyDetails}?id=${p.id}', arguments: p),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 4),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                  child: const Text('View Full', style: TextStyle(fontSize: 11)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  _buildComparisonRow(context, 'Category', properties.map((p) => p.propertyType).toList()),
                  _buildComparisonRow(context, 'Asking Price', properties.map((p) => CurrencyFormatter.formatFull(p.price)).toList()),
                  _buildComparisonRow(context, 'Total Size', properties.map((p) => '${p.size} ${p.sizeUnit}').toList()),
                  _buildComparisonRow(context, 'Rate / Unit', properties.map((p) => CurrencyFormatter.formatPricePerSqft(p.price, p.size, unit: p.sizeUnit)).toList()),
                  _buildComparisonRow(context, 'Location', properties.map((p) => '${p.area}, ${p.district}').toList()),
                  _buildComparisonRow(context, 'Verification', properties.map((p) => p.isVerified ? 'Verified' : 'Unverified').toList()),
                  _buildComparisonRow(context, 'Listing Status', properties.map((p) => p.status).toList()),
                  _buildComparisonRow(context, 'Bedrooms', properties.map((p) => p.isFlat && p.flatAttributes != null ? '${p.flatAttributes!.bedrooms} Beds' : 'N/A (Land)').toList()),
                  _buildComparisonRow(context, 'Bathrooms', properties.map((p) => p.isFlat && p.flatAttributes != null ? '${p.flatAttributes!.bathrooms} Baths' : 'N/A (Land)').toList()),
                  _buildComparisonRow(context, 'Road Access', properties.map((p) => p.isLand && p.landAttributes != null ? '${p.landAttributes!.roadAccessWidthFeet.toInt()} ft Wide' : 'Standard').toList()),
                  _buildComparisonRow(context, 'Dimensions', properties.map((p) => p.isLand && p.landAttributes != null ? p.landAttributes!.dimensions : 'N/A').toList()),
                  _buildComparisonRow(context, 'Seller', properties.map((p) => p.sellerName).toList()),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildComparisonRow(BuildContext context, String label, List<String> values) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border(context), width: 0.8)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.textSecondary(context)),
            ),
          ),
          ...values.map(
            (v) => Container(
              width: 200,
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                v,
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.textPrimary(context)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
