import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/manage_property_controller.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/routes/app_routes.dart';

class ManagePropertyView extends GetView<ManagePropertyController> {
  const ManagePropertyView({super.key});

  void _showStatusDialog(BuildContext context, String propertyId, String currentStatus) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update Listing Status'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Select new operational status for this property:'),
            const SizedBox(height: 12),
            _StatusOption(title: 'Available (Active for Sale)', status: 'Available', onSelect: () => _update(propertyId, 'Available')),
            _StatusOption(title: 'Reserved (Under Negotiation)', status: 'Reserved', onSelect: () => _update(propertyId, 'Reserved')),
            _StatusOption(title: 'Sold (Sale Finalized)', status: 'Sold', onSelect: () => _update(propertyId, 'Sold')),
            _StatusOption(title: 'Draft (Private)', status: 'Draft', onSelect: () => _update(propertyId, 'Draft')),
            _StatusOption(title: 'Pending (Submit for Approval)', status: 'Pending', onSelect: () => _update(propertyId, 'Pending')),
          ],
        ),
      ),
    );
  }

  void _update(String id, String status) {
    Get.back();
    controller.updateStatus(id, status);
  }

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.accentAdaptive(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Properties'),
        actions: [
          IconButton(
            tooltip: 'Add New Property',
            icon: const Icon(Icons.add_rounded),
            onPressed: () => Get.toNamed(Routes.addProperty),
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
                children: [
                  'All',
                  'Available',
                  'Pending',
                  'Reserved',
                  'Sold',
                  'Draft',
                  'Rejected',
                ].map((s) {
                  return Obx(
                    () => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(s),
                        selected: controller.selectedStatusFilter.value == s,
                        onSelected: (_) => controller.setStatusFilter(s),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const Divider(height: 1),

            Expanded(
              child: Obx(() {
                final list = controller.myManagedProperties;

                if (list.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.inventory_2_outlined, size: 64, color: AppColors.textMuted(context)),
                          const SizedBox(height: 16),
                          Text('No Properties Found', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary(context))),
                          const SizedBox(height: 6),
                          Text(
                            'You do not have any properties matching this status filter.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppColors.textSecondary(context)),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.add_rounded),
                            label: const Text('Add Property'),
                            onPressed: () => Get.toNamed(Routes.addProperty),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  itemBuilder: (context, index) {
                    final prop = list[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 14),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: SizedBox(
                                    width: 80,
                                    height: 80,
                                    child: prop.images.isNotEmpty
                                        ? Image.network(prop.images.first, fit: BoxFit.cover)
                                        : Container(color: AppColors.subtleBg(context)),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          StatusBadge(status: prop.status, compact: true),
                                          Row(
                                            children: [
                                              Icon(Icons.visibility_outlined, size: 14, color: AppColors.textSecondary(context)),
                                              const SizedBox(width: 4),
                                              Text('${prop.viewsCount}', style: TextStyle(fontSize: 12, color: AppColors.textSecondary(context))),
                                            ],
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        prop.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.textPrimary(context)),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${prop.propertyType} • ${CurrencyFormatter.format(prop.price)}',
                                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: accent),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${prop.size} ${prop.sizeUnit} • ${prop.area}',
                                        style: TextStyle(fontSize: 11, color: AppColors.textSecondary(context)),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            const Divider(height: 1),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                TextButton.icon(
                                  icon: const Icon(Icons.edit_note_rounded, size: 16),
                                  label: const Text('Change Status', style: TextStyle(fontSize: 12)),
                                  onPressed: () => _showStatusDialog(context, prop.id, prop.status),
                                ),
                                Row(
                                  children: [
                                    OutlinedButton(
                                      onPressed: () => Get.toNamed('${Routes.propertyDetails}?id=${prop.id}', arguments: prop),
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                      ),
                                      child: const Text('Preview', style: TextStyle(fontSize: 12)),
                                    ),
                                    const SizedBox(width: 6),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline_rounded, color: Colors.red, size: 20),
                                      onPressed: () => controller.deleteListing(prop.id),
                                    ),
                                  ],
                                ),
                              ],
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
        ),
      ),
    );
  }
}

class _StatusOption extends StatelessWidget {
  final String title;
  final String status;
  final VoidCallback onSelect;

  const _StatusOption({required this.title, required this.status, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      title: Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary(context))),
      trailing: StatusBadge(status: status, compact: true),
      onTap: onSelect,
    );
  }
}
