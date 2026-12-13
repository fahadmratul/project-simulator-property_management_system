import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/property_details_controller.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/report_property_dialog.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/routes/app_routes.dart';

class PropertyDetailsView extends GetView<PropertyDetailsController> {
  const PropertyDetailsView({super.key});

  void _showContactDialog(BuildContext context) {
    final property = controller.property;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.contact_phone_rounded, color: AppColors.accentAdaptive(context)),
            const SizedBox(width: 8),
            const Text('Contact Seller / Agent', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Seller: ${property.sellerName}', style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text('Phone: ${property.sellerPhone}', style: TextStyle(color: AppColors.textSecondary(context))),
            Text('Email: ${property.sellerEmail}', style: TextStyle(color: AppColors.textSecondary(context))),
            if (property.assignedAgentName != null) ...[
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 4),
              Text('Assigned Agent: ${property.assignedAgentName}', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.accentAdaptive(context))),
            ],
            const SizedBox(height: 16),
            const Text('Choose an option to reach out:'),
          ],
        ),
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.call_rounded),
            label: const Text('Call'),
            onPressed: () {
              Get.back();
              Get.snackbar('Calling', 'Dialing ${property.sellerPhone}');
            },
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.chat_bubble_outline_rounded),
            label: const Text('Send Message'),
            onPressed: () {
              Get.back();
              Get.snackbar('Message Sent', 'Your inquiry has been sent to the property owner.');
            },
          ),
        ],
      ),
    );
  }

  void _confirmAdminRemoval(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove Property Listing?'),
        content: Text(
          'Are you sure you want to permanently remove "${controller.property.title}"? It will be removed from public listings, search results, and all user wishlists.',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () {
              Get.back();
              controller.adminRemoveProperty();
            },
            child: const Text('Remove Listing'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final property = controller.propertyOrNull;
    if (property == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Property Details')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.home_work_outlined, size: 56, color: AppColors.textMuted(context)),
              const SizedBox(height: 12),
              Text(
                'Property Listing Unavailable',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textPrimary(context)),
              ),
              const SizedBox(height: 6),
              Text(
                'This property may have been removed by an administrator or owner.',
                style: TextStyle(color: AppColors.textSecondary(context)),
              ),
            ],
          ),
        ),
      );
    }

    final accent = AppColors.accentAdaptive(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Collapsible Image Carousel App Bar
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                children: [
                  PageView.builder(
                    itemCount: property.images.isNotEmpty ? property.images.length : 1,
                    onPageChanged: (idx) => controller.currentImageIndex.value = idx,
                    itemBuilder: (context, index) {
                      if (property.images.isEmpty) {
                        return Container(color: AppColors.subtleBg(context));
                      }
                      return Image.network(
                        property.images[index],
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            Container(color: AppColors.subtleBg(context)),
                      );
                    },
                  ),
                  if (property.images.length > 1)
                    Positioned(
                      bottom: 16,
                      right: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withAlpha(150),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Obx(
                          () => Text(
                            '${controller.currentImageIndex.value + 1} / ${property.images.length}',
                            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.flag_outlined, color: Colors.white),
                tooltip: 'Report Property',
                onPressed: () => ReportPropertyDialog.show(context, property),
              ),
              GetBuilder<PropertyDetailsController>(
                builder: (_) => IconButton(
                  icon: Icon(
                    controller.isComparing ? Icons.compare_arrows_rounded : Icons.compare_arrows_outlined,
                    color: controller.isComparing ? AppColors.accentLight : Colors.white,
                  ),
                  tooltip: 'Compare',
                  onPressed: controller.toggleCompare,
                ),
              ),
              GetBuilder<PropertyDetailsController>(
                builder: (_) => IconButton(
                  icon: Icon(
                    controller.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    color: controller.isFavorite ? Colors.red : Colors.white,
                  ),
                  tooltip: 'Favorite',
                  onPressed: controller.toggleFavorite,
                ),
              ),
            ],
          ),

          // Details Body
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Type & Status Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: property.isFlat ? AppColors.accent : AppColors.secondary,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              property.propertyType.toUpperCase(),
                              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                            ),
                          ),
                          if (property.isVerified) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.verified.withAlpha(25),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: AppColors.verified),
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.verified_rounded, color: AppColors.verified, size: 14),
                                  SizedBox(width: 4),
                                  Text(
                                    'Verified Listing',
                                    style: TextStyle(color: AppColors.verified, fontSize: 11, fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                      StatusBadge(status: property.status),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Title
                  Text(
                    property.title,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                      color: AppColors.textPrimary(context),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Location
                  Row(
                    children: [
                      Icon(Icons.location_on_rounded, size: 16, color: accent),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          property.fullLocation,
                          style: TextStyle(color: AppColors.textSecondary(context), fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Price Box
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.subtleBg(context),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border(context)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Asking Price', style: TextStyle(fontSize: 12, color: AppColors.textSecondary(context))),
                            const SizedBox(height: 2),
                            Text(
                              CurrencyFormatter.formatFull(property.price),
                              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary(context)),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('Unit Rate', style: TextStyle(fontSize: 12, color: AppColors.textSecondary(context))),
                            const SizedBox(height: 2),
                            Text(
                              CurrencyFormatter.formatPricePerSqft(property.price, property.size, unit: property.sizeUnit),
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: accent),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Category Specific Details
                  if (property.isFlat && property.flatAttributes != null)
                    _FlatSpecificationsCard(flat: property.flatAttributes!, size: property.size)
                  else if (property.isLand && property.landAttributes != null)
                    _LandSpecificationsCard(land: property.landAttributes!, size: property.size, unit: property.sizeUnit),

                  const SizedBox(height: 20),

                  // Description
                  Text('Property Description', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary(context))),
                  const SizedBox(height: 8),
                  Text(
                    property.description,
                    style: TextStyle(fontSize: 14, height: 1.5, color: AppColors.textSecondary(context)),
                  ),
                  const SizedBox(height: 20),

                  // Verification Shortcuts (Inspections & Legal Docs)
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Trust & Verification Records', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary(context))),
                          const SizedBox(height: 10),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(color: Colors.blue.withAlpha(25), shape: BoxShape.circle),
                              child: const Icon(Icons.fact_check_outlined, color: Colors.blue),
                            ),
                            title: const Text('Property Inspection Report', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                            subtitle: Text(
                              controller.inspectionsCount > 0 ? '${controller.inspectionsCount} Professional report(s) available' : 'Schedule an inspection',
                              style: const TextStyle(fontSize: 12),
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => Get.toNamed(Routes.inspectionReport),
                          ),
                          const Divider(height: 1),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(color: Colors.green.withAlpha(25), shape: BoxShape.circle),
                              child: const Icon(Icons.description_outlined, color: Colors.green),
                            ),
                            title: const Text('Title Deeds & Mutation Documents', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                            subtitle: Text(
                              controller.documentsCount > 0 ? '${controller.documentsCount} Legal document(s) filed' : 'Review ownership records',
                              style: const TextStyle(fontSize: 12),
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => Get.toNamed(Routes.documentManagement),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Seller Profile Card
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.cardBg(context),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border(context)),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: accent.withAlpha(25),
                          child: Icon(Icons.person, color: accent),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(property.sellerName, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.textPrimary(context))),
                              const SizedBox(height: 2),
                              Text('Owner / Seller • Listed ${DateFormatter.timeAgo(property.createdAt)}', style: TextStyle(fontSize: 11, color: AppColors.textSecondary(context))),
                            ],
                          ),
                        ),
                        OutlinedButton(
                          onPressed: () => _showContactDialog(context),
                          child: const Text('Contact'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Report Property Card Action (for Customers, Buyers, Sellers, Agents)
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.flag_outlined, color: AppColors.danger, size: 18),
                      label: const Text('Report Misleading or Problematic Listing', style: TextStyle(color: AppColors.danger, fontSize: 13)),
                      style: OutlinedButton.styleFrom(side: BorderSide(color: AppColors.danger.withAlpha(140))),
                      onPressed: () => ReportPropertyDialog.show(context, property),
                    ),
                  ),

                  // Admin Moderation Action (Visible strictly to authorized Admins)
                  if (controller.isAdmin) ...[
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.delete_forever_rounded, size: 18),
                        label: const Text('Admin: Remove Listing'),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade700),
                        onPressed: () => _confirmAdminRemoval(context),
                      ),
                    ),
                  ],

                  const SizedBox(height: 90),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surfaceBg(context),
          border: Border(top: BorderSide(color: AppColors.border(context))),
          boxShadow: [
            BoxShadow(color: Colors.black.withAlpha(20), blurRadius: 10, offset: const Offset(0, -3)),
          ],
        ),
        child: Row(
          children: [
            GetBuilder<PropertyDetailsController>(
              builder: (_) => OutlinedButton.icon(
                icon: Icon(
                  controller.isComparing ? Icons.check_circle_rounded : Icons.compare_arrows_rounded,
                  size: 18,
                  color: controller.isComparing ? AppColors.success : accent,
                ),
                label: Text(controller.isComparing ? 'Comparing' : 'Compare'),
                onPressed: controller.toggleCompare,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CustomButton(
                text: 'Contact Seller / Agent',
                icon: Icons.chat_rounded,
                onPressed: () => _showContactDialog(context),
                height: 48,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FlatSpecificationsCard extends StatelessWidget {
  final dynamic flat;
  final double size;

  const _FlatSpecificationsCard({required this.flat, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBg(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Flat Specifications', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary(context))),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 3.2,
            children: [
              _SpecTile(label: 'Bedrooms', value: '${flat.bedrooms} Beds', icon: Icons.king_bed_outlined),
              _SpecTile(label: 'Bathrooms', value: '${flat.bathrooms} Baths', icon: Icons.bathtub_outlined),
              _SpecTile(label: 'Floor', value: '${flat.floorNumber} of ${flat.totalFloors}', icon: Icons.layers_outlined),
              _SpecTile(label: 'Size', value: '${size.toInt()} sqft', icon: Icons.square_foot_rounded),
              _SpecTile(label: 'Facing', value: flat.facingDirection, icon: Icons.explore_outlined),
              _SpecTile(label: 'Year Built', value: '${flat.yearBuilt}', icon: Icons.calendar_today_outlined),
              _SpecTile(label: 'Parking', value: flat.parkingAvailable ? 'Available' : 'None', icon: Icons.directions_car_outlined),
              _SpecTile(label: 'Furnishing', value: flat.isFurnished ? 'Furnished' : 'Unfurnished', icon: Icons.chair_outlined),
              _SpecTile(label: 'Lift', value: flat.hasLift ? 'Yes' : 'No', icon: Icons.elevator_outlined),
              _SpecTile(label: 'Backup Gen', value: flat.hasGenerator ? 'Yes' : 'No', icon: Icons.bolt_outlined),
            ],
          ),
        ],
      ),
    );
  }
}

class _LandSpecificationsCard extends StatelessWidget {
  final dynamic land;
  final double size;
  final String unit;

  const _LandSpecificationsCard({required this.land, required this.size, required this.unit});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBg(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Land Plot Specifications', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary(context))),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 3.2,
            children: [
              _SpecTile(label: 'Plot Size', value: '$size $unit', icon: Icons.crop_free_rounded),
              _SpecTile(label: 'Dimensions', value: land.dimensions, icon: Icons.straighten_rounded),
              _SpecTile(label: 'Road Access', value: '${land.roadAccessWidthFeet.toInt()} ft Wide', icon: Icons.alt_route_rounded),
              _SpecTile(label: 'Plot #', value: land.plotNumber, icon: Icons.tag_rounded),
              _SpecTile(label: 'Land Type', value: land.landType, icon: Icons.category_outlined),
              _SpecTile(label: 'Soil Type', value: land.soilType, icon: Icons.landscape_outlined),
              _SpecTile(label: 'Demarcated', value: land.isDemarcated ? 'Demarcated' : 'No', icon: Icons.border_clear_rounded),
              _SpecTile(label: 'Electricity', value: land.hasElectricityConnection ? 'Available' : 'No', icon: Icons.electric_bolt_outlined),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(),
          const SizedBox(height: 6),
          Text('Boundaries:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary(context))),
          const SizedBox(height: 4),
          Text('• North: ${land.boundaryNorth}', style: TextStyle(fontSize: 12, color: AppColors.textPrimary(context))),
          Text('• South: ${land.boundarySouth}', style: TextStyle(fontSize: 12, color: AppColors.textPrimary(context))),
          Text('• East: ${land.boundaryEast}', style: TextStyle(fontSize: 12, color: AppColors.textPrimary(context))),
          Text('• West: ${land.boundaryWest}', style: TextStyle(fontSize: 12, color: AppColors.textPrimary(context))),
        ],
      ),
    );
  }
}

class _SpecTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _SpecTile({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.accentAdaptive(context)),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(label, style: TextStyle(fontSize: 10, color: AppColors.textMuted(context))),
              Text(
                value,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary(context)),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
