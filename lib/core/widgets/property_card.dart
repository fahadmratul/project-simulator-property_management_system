import 'package:flutter/material.dart';
import '../../data/models/property_model.dart';
import '../../core/utils/currency_formatter.dart';
import '../../app/theme/app_colors.dart';
import 'report_property_dialog.dart';
import 'status_badge.dart';

class PropertyCard extends StatelessWidget {
  final PropertyModel property;
  final VoidCallback? onTap;
  final VoidCallback? onFavoriteTap;
  final VoidCallback? onCompareTap;
  final VoidCallback? onReportTap;
  final bool isFavorite;
  final bool isComparing;
  final bool showReportButton;

  const PropertyCard({
    super.key,
    required this.property,
    this.onTap,
    this.onFavoriteTap,
    this.onCompareTap,
    this.onReportTap,
    this.isFavorite = false,
    this.isComparing = false,
    this.showReportButton = true,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: AppColors.cardBg(context),
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.border(context), width: 1),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image with Badges
            Stack(
              children: [
                SizedBox(
                  height: 190,
                  width: double.infinity,
                  child: property.images.isNotEmpty
                      ? Image.network(
                          property.images.first,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Container(
                            color: AppColors.subtleBg(context),
                            child: Center(
                              child: Icon(
                                Icons.apartment_rounded,
                                size: 50,
                                color: AppColors.textMuted(context),
                              ),
                            ),
                          ),
                        )
                      : Container(
                          color: AppColors.subtleBg(context),
                          child: Center(
                            child: Icon(
                              Icons.image_not_supported_rounded,
                              size: 40,
                              color: AppColors.textMuted(context),
                            ),
                          ),
                        ),
                ),
                // Gradient overlay
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withAlpha(70),
                          Colors.transparent,
                          Colors.black.withAlpha(135),
                        ],
                      ),
                    ),
                  ),
                ),
                // Top Left: Property Type Badge & Verification Badge
                Positioned(
                  top: 12,
                  left: 12,
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: property.isFlat ? AppColors.accent : AppColors.secondary,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          property.propertyType.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      if (property.isVerified) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.verified,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.verified_rounded, color: Colors.white, size: 13),
                              SizedBox(width: 4),
                              Text(
                                'Verified',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                // Top Right: Report, Compare & Favorite buttons
                Positioned(
                  top: 12,
                  right: 12,
                  child: Row(
                    children: [
                      if (showReportButton)
                        InkWell(
                          onTap: onReportTap ?? () => ReportPropertyDialog.show(context, property),
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.all(7),
                            decoration: BoxDecoration(
                              color: Colors.black.withAlpha(110),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.flag_outlined,
                              size: 17,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      if (onCompareTap != null)
                        InkWell(
                          onTap: onCompareTap,
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.all(7),
                            decoration: BoxDecoration(
                              color: isComparing ? AppColors.accent : Colors.black.withAlpha(110),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.compare_arrows_rounded,
                              size: 18,
                              color: isComparing ? Colors.white : Colors.white70,
                            ),
                          ),
                        ),
                      if (onFavoriteTap != null)
                        InkWell(
                          onTap: onFavoriteTap,
                          child: Container(
                            padding: const EdgeInsets.all(7),
                            decoration: BoxDecoration(
                              color: isFavorite ? Colors.red : Colors.black.withAlpha(110),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                              size: 18,
                              color: Colors.white,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                // Bottom Price on image
                Positioned(
                  bottom: 12,
                  left: 12,
                  child: Text(
                    CurrencyFormatter.format(property.price),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
                Positioned(
                  bottom: 12,
                  right: 12,
                  child: StatusBadge(status: property.status, compact: true),
                ),
              ],
            ),
            // Info Body
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    property.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary(context),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined, size: 15, color: AppColors.textSecondary(context)),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          property.formattedLocation,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  const SizedBox(height: 12),
                  // Attributes row
                  if (property.isFlat && property.flatAttributes != null) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _FeatureItem(
                          icon: Icons.king_bed_outlined,
                          text: '${property.flatAttributes!.bedrooms} Beds',
                        ),
                        _FeatureItem(
                          icon: Icons.bathtub_outlined,
                          text: '${property.flatAttributes!.bathrooms} Baths',
                        ),
                        _FeatureItem(
                          icon: Icons.square_foot_rounded,
                          text: '${property.size.toInt()} ${property.sizeUnit}',
                        ),
                        _FeatureItem(
                          icon: Icons.layers_outlined,
                          text: 'Fl ${property.flatAttributes!.floorNumber}/${property.flatAttributes!.totalFloors}',
                        ),
                      ],
                    ),
                  ] else if (property.isLand && property.landAttributes != null) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _FeatureItem(
                          icon: Icons.crop_free_rounded,
                          text: '${property.size} ${property.sizeUnit}',
                        ),
                        _FeatureItem(
                          icon: Icons.alt_route_rounded,
                          text: '${property.landAttributes!.roadAccessWidthFeet.toInt()}ft Road',
                        ),
                        _FeatureItem(
                          icon: Icons.category_outlined,
                          text: property.landAttributes!.landType,
                        ),
                        _FeatureItem(
                          icon: Icons.tag_rounded,
                          text: property.landAttributes!.plotNumber,
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const _FeatureItem({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: AppColors.textSecondary(context)),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary(context),
          ),
        ),
      ],
    );
  }
}
