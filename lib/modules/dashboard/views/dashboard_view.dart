import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/dashboard_controller.dart';
import '../../../data/models/property_model.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../core/widgets/property_card.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/routes/app_routes.dart';

class DashboardView extends GetView<DashboardController> {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.accentAdaptive(context);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: accent.withAlpha(25),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.apartment_rounded, color: accent, size: 20),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppConstants.appName,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary(context),
                  ),
                ),
                Text(
                  'Flats & Land Marketplace',
                  style: TextStyle(fontSize: 11, color: AppColors.textSecondary(context)),
                ),
              ],
            ),
          ],
        ),
        actions: [
          Obx(() {
            final count = controller.propertyRepo.compareIds.length;
            return IconButton(
              tooltip: 'Compare Properties ($count/4)',
              icon: Badge(
                isLabelVisible: count > 0,
                label: Text('$count'),
                child: const Icon(Icons.compare_arrows_rounded),
              ),
              onPressed: () => Get.toNamed(Routes.propertyComparison),
            );
          }),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Get.toNamed(Routes.settings),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Obx(() {
          final user = controller.user;
          if (user == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Please sign in to continue.'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => Get.offAllNamed(Routes.login),
                    child: const Text('Go to Sign In'),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _UserHeaderCard(controller: controller),
                const SizedBox(height: 16),

                if (controller.isAdmin)
                  _AdminDashboard(controller: controller)
                else if (controller.isSeller)
                  _SellerDashboard(controller: controller)
                else if (controller.isAgent)
                  _AgentDashboard(controller: controller)
                else
                  _BuyerDashboard(controller: controller),

                const SizedBox(height: 24),
                _QuickNavigationHub(isAdmin: controller.isAdmin),
                const SizedBox(height: 32),
              ],
            ),
          );
        }),
      ),
      bottomNavigationBar: Obx(
        () => NavigationBar(
          selectedIndex: controller.currentNavIndex.value,
          onDestinationSelected: (idx) {
            controller.currentNavIndex.value = idx;
            switch (idx) {
              case 0:
                break;
              case 1:
                Get.toNamed(Routes.propertyListing);
                break;
              case 2:
                Get.toNamed(Routes.propertySearch);
                break;
              case 3:
                if (controller.isAdmin) {
                  Get.toNamed(Routes.adminManagement);
                } else if (controller.isSeller || controller.isAgent) {
                  Get.toNamed(Routes.manageProperty);
                } else {
                  Get.toNamed(Routes.wishlist);
                }
                break;
              case 4:
                Get.toNamed(Routes.profile);
                break;
            }
          },
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard_rounded),
              label: 'Dashboard',
            ),
            const NavigationDestination(
              icon: Icon(Icons.explore_outlined),
              selectedIcon: Icon(Icons.explore_rounded),
              label: 'Explore',
            ),
            const NavigationDestination(
              icon: Icon(Icons.search_rounded),
              selectedIcon: Icon(Icons.saved_search_rounded),
              label: 'Search',
            ),
            NavigationDestination(
              icon: Icon(
                controller.isAdmin
                    ? Icons.admin_panel_settings_outlined
                    : (controller.isSeller || controller.isAgent)
                        ? Icons.inventory_2_outlined
                        : Icons.favorite_border_rounded,
              ),
              selectedIcon: Icon(
                controller.isAdmin
                    ? Icons.admin_panel_settings_rounded
                    : (controller.isSeller || controller.isAgent)
                        ? Icons.inventory_2_rounded
                        : Icons.favorite_rounded,
              ),
              label: controller.isAdmin
                  ? 'Admin'
                  : (controller.isSeller || controller.isAgent)
                      ? 'Manage'
                      : 'Wishlist',
            ),
            const NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

class _UserHeaderCard extends StatelessWidget {
  final DashboardController controller;

  const _UserHeaderCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    final user = controller.user!;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: Colors.white24,
                backgroundImage: user.avatarUrl != null ? NetworkImage(user.avatarUrl!) : null,
                child: user.avatarUrl == null
                    ? Text(
                        user.name.substring(0, 1).toUpperCase(),
                        style: const TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold),
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            user.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (user.isVerified) ...[
                          const SizedBox(width: 4),
                          const Icon(Icons.verified_rounded, size: 16, color: AppColors.accentLight),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '@${user.username} • ${user.email}',
                      style: const TextStyle(color: Colors.white70, fontSize: 11),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              RoleBadge(role: user.role),
            ],
          ),
          if (!user.isAdmin) ...[
            const SizedBox(height: 14),
            const Divider(color: Colors.white12, height: 1),
            const SizedBox(height: 10),
            // Regular-role switcher ONLY (Customer, Buyer, Seller, Agent; Admin excluded)
            Row(
              children: [
                const Icon(Icons.swap_horiz_rounded, size: 14, color: AppColors.accentLight),
                const SizedBox(width: 6),
                const Text(
                  'Mode:',
                  style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600),
                ),
                const Spacer(),
                _RoleSwitchButton(
                  label: 'Customer',
                  isSelected: user.role == AppConstants.roleCustomer,
                  onTap: () => controller.switchRole(AppConstants.roleCustomer),
                ),
                _RoleSwitchButton(
                  label: 'Buyer',
                  isSelected: user.role == AppConstants.roleBuyer,
                  onTap: () => controller.switchRole(AppConstants.roleBuyer),
                ),
                _RoleSwitchButton(
                  label: 'Seller',
                  isSelected: user.role == AppConstants.roleSeller,
                  onTap: () => controller.switchRole(AppConstants.roleSeller),
                ),
                _RoleSwitchButton(
                  label: 'Agent',
                  isSelected: user.role == AppConstants.roleAgent,
                  onTap: () => controller.switchRole(AppConstants.roleAgent),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _RoleSwitchButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleSwitchButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        margin: const EdgeInsets.only(left: 4),
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.accent : Colors.white12,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: isSelected ? Colors.white : Colors.white70,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

// -------------------- BUYER / CUSTOMER DASHBOARD --------------------
class _BuyerDashboard extends StatelessWidget {
  final DashboardController controller;

  const _BuyerDashboard({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                title: 'Available',
                value: '${controller.availablePropertiesCount}',
                subtitle: 'Flats & Land',
                icon: Icons.holiday_village_outlined,
                color: AppColors.accent,
                onTap: () => Get.toNamed(Routes.propertyListing),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MetricCard(
                title: 'Saved Wishlist',
                value: '${controller.favoritesCount}',
                subtitle: 'Favorite listings',
                icon: Icons.favorite_border_rounded,
                color: Colors.red,
                onTap: () => Get.toNamed(Routes.wishlist),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                title: 'Requirements',
                value: '${controller.propertyRepo.requirements.length}',
                subtitle: 'Active matches',
                icon: Icons.manage_search_rounded,
                color: AppColors.secondary,
                onTap: () => Get.toNamed(Routes.requirementMatching),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MetricCard(
                title: 'Compare (Max 4)',
                value: '${controller.propertyRepo.compareIds.length}',
                subtitle: 'Side by side',
                icon: Icons.compare_arrows_rounded,
                color: Colors.purple,
                onTap: () => Get.toNamed(Routes.propertyComparison),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Featured Properties',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textPrimary(context)),
            ),
            TextButton(
              onPressed: () => Get.toNamed(Routes.propertyListing),
              child: const Text('View All'),
            ),
          ],
        ),
        const SizedBox(height: 8),

        ...controller.recentProperties.map(
          (p) => PropertyCard(
            property: p,
            isFavorite: controller.propertyRepo.isFavorite(p.id),
            isComparing: controller.propertyRepo.isComparing(p.id),
            onTap: () => Get.toNamed('${Routes.propertyDetails}?id=${p.id}', arguments: p),
            onFavoriteTap: () => controller.propertyRepo.toggleFavorite(p.id),
            onCompareTap: () {
              bool ok = controller.propertyRepo.toggleCompare(p.id);
              if (!ok) {
                Get.snackbar('Limit Reached', 'You can compare maximum 4 properties.');
              }
            },
          ),
        ),
      ],
    );
  }
}

// -------------------- SELLER DASHBOARD --------------------
class _SellerDashboard extends StatelessWidget {
  final DashboardController controller;

  const _SellerDashboard({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () => Get.toNamed(Routes.addProperty),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.accent,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(color: AppColors.accent.withAlpha(50), blurRadius: 10, offset: const Offset(0, 3)),
              ],
            ),
            child: const Row(
              children: [
                Icon(Icons.add_circle_outline_rounded, color: Colors.white, size: 24),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '+ Post New Flat or Land',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15),
                      ),
                      Text(
                        'Upload photos, specifications and ownership docs',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward_ios_rounded, color: Colors.white70, size: 14),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        Row(
          children: [
            Expanded(
              child: _MetricCard(
                title: 'My Listings',
                value: '${controller.myPropertiesCount}',
                subtitle: '${controller.myActivePropertiesCount} Active',
                icon: Icons.inventory_2_outlined,
                color: AppColors.accent,
                onTap: () => Get.toNamed(Routes.manageProperty),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MetricCard(
                title: 'Total Views',
                value: '${controller.totalViewsOnMyProperties}',
                subtitle: 'Buyer interest',
                icon: Icons.visibility_outlined,
                color: Colors.teal,
                onTap: () => Get.toNamed(Routes.manageProperty),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                title: 'Under Review',
                value: '${controller.myPendingPropertiesCount}',
                subtitle: 'Admin / Inspector',
                icon: Icons.hourglass_top_rounded,
                color: Colors.amber.shade700,
                onTap: () => Get.toNamed(Routes.manageProperty),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MetricCard(
                title: 'Legal Documents',
                value: '${controller.documentRepo.documents.length}',
                subtitle: 'Deeds & Mutations',
                icon: Icons.description_outlined,
                color: Colors.indigo,
                onTap: () => Get.toNamed(Routes.documentManagement),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'My Property Listings',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textPrimary(context)),
            ),
            TextButton(
              onPressed: () => Get.toNamed(Routes.manageProperty),
              child: const Text('Manage All'),
            ),
          ],
        ),
        const SizedBox(height: 8),

        if (controller.mySellerProperties.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.cardBg(context),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border(context)),
            ),
            child: Center(
              child: Text(
                'No properties listed yet. Tap "+ Post New Flat or Land" to start.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary(context)),
              ),
            ),
          )
        else
          ...controller.mySellerProperties.take(3).map(
            (p) => PropertyCard(
              property: p,
              isFavorite: controller.propertyRepo.isFavorite(p.id),
              onTap: () => Get.toNamed('${Routes.propertyDetails}?id=${p.id}', arguments: p),
              onFavoriteTap: () => controller.propertyRepo.toggleFavorite(p.id),
            ),
          ),
      ],
    );
  }
}

// -------------------- AGENT DASHBOARD --------------------
class _AgentDashboard extends StatelessWidget {
  final DashboardController controller;

  const _AgentDashboard({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                title: 'Authorized Listings',
                value: '${controller.agentAssignedCount}',
                subtitle: 'Under your care',
                icon: Icons.business_center_outlined,
                color: Colors.purple,
                onTap: () => Get.toNamed(Routes.manageProperty),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MetricCard(
                title: 'Inspections',
                value: '${controller.propertyRepo.availableProperties.length}',
                subtitle: 'Verified status',
                icon: Icons.fact_check_outlined,
                color: Colors.blue,
                onTap: () => Get.toNamed(Routes.inspectionReport),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Assigned Listings',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textPrimary(context)),
            ),
            TextButton(
              onPressed: () => Get.toNamed(Routes.manageProperty),
              child: const Text('Manage'),
            ),
          ],
        ),
        const SizedBox(height: 8),

        ...controller.recentProperties.take(3).map(
          (p) => PropertyCard(
            property: p,
            isFavorite: controller.propertyRepo.isFavorite(p.id),
            onTap: () => Get.toNamed('${Routes.propertyDetails}?id=${p.id}', arguments: p),
            onFavoriteTap: () => controller.propertyRepo.toggleFavorite(p.id),
          ),
        ),
      ],
    );
  }
}

// -------------------- ADMIN DASHBOARD --------------------
class _AdminDashboard extends StatelessWidget {
  final DashboardController controller;

  const _AdminDashboard({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                title: 'Pending Listings',
                value: '${controller.pendingApprovalsCount}',
                subtitle: 'Needs Review',
                icon: Icons.rate_review_outlined,
                color: Colors.orange.shade800,
                onTap: () => Get.toNamed(Routes.adminManagement),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MetricCard(
                title: 'Verify Requests',
                value: '${controller.pendingVerificationsCount}',
                subtitle: 'User appeals',
                icon: Icons.verified_user_outlined,
                color: Colors.teal,
                onTap: () => Get.toNamed(Routes.adminManagement),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                title: 'Registered Users',
                value: '${controller.totalUsersCount}',
                subtitle: 'Search & verify',
                icon: Icons.people_outline_rounded,
                color: Colors.indigo,
                onTap: () => Get.toNamed(Routes.adminManagement),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MetricCard(
                title: 'Open Reports',
                value: '${controller.openComplaintsCount}',
                subtitle: 'Property moderation',
                icon: Icons.report_problem_outlined,
                color: Colors.red.shade700,
                onTap: () => Get.toNamed(Routes.adminManagement),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Pending Property Approvals',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textPrimary(context)),
            ),
            TextButton(
              onPressed: () => Get.toNamed(Routes.adminManagement),
              child: const Text('Open Admin Desk'),
            ),
          ],
        ),
        const SizedBox(height: 8),

        if (controller.pendingApprovalProperties.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.subtleBg(context),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                'No listings pending approval right now.',
                style: TextStyle(color: AppColors.textSecondary(context)),
              ),
            ),
          )
        else
          ...controller.pendingApprovalProperties.map((p) => _PendingApprovalTile(property: p, controller: controller)),
      ],
    );
  }
}

class _PendingApprovalTile extends StatelessWidget {
  final PropertyModel property;
  final DashboardController controller;

  const _PendingApprovalTile({required this.property, required this.controller});

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.accentAdaptive(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    width: 70,
                    height: 70,
                    child: property.images.isNotEmpty
                        ? Image.network(property.images.first, fit: BoxFit.cover)
                        : Container(color: AppColors.subtleBg(context)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        property.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.textPrimary(context)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${property.propertyType} • ${CurrencyFormatter.format(property.price)}',
                        style: TextStyle(fontSize: 12, color: AppColors.textSecondary(context)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'By: ${property.sellerName}',
                        style: TextStyle(fontSize: 11, color: accent),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(
                  onPressed: () => controller.rejectProperty(property.id),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  child: const Text('Reject', style: TextStyle(fontSize: 12)),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => controller.approveProperty(property.id),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade700,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  ),
                  child: const Text('Approve & Publish', style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _MetricCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.cardBg(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border(context)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary(context),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: color.withAlpha(30),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 16, color: color),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                color: AppColors.textPrimary(context),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(fontSize: 11, color: AppColors.textMuted(context)),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickNavigationHub extends StatelessWidget {
  final bool isAdmin;

  const _QuickNavigationHub({required this.isAdmin});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Property Operations & Services',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textPrimary(context)),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.05,
          children: [
            const _NavTile(
              title: 'All Listings',
              icon: Icons.list_alt_rounded,
              color: Colors.blue,
              route: Routes.propertyListing,
            ),
            const _NavTile(
              title: 'Search & Filter',
              icon: Icons.search_rounded,
              color: Colors.teal,
              route: Routes.propertySearch,
            ),
            const _NavTile(
              title: 'Post Property',
              icon: Icons.add_business_rounded,
              color: Colors.indigo,
              route: Routes.addProperty,
            ),
            _NavTile(
              title: 'Manage Listings',
              icon: Icons.inventory_2_outlined,
              color: Colors.orange.shade800,
              route: Routes.manageProperty,
            ),
            const _NavTile(
              title: 'Compare',
              icon: Icons.compare_arrows_rounded,
              color: Colors.purple,
              route: Routes.propertyComparison,
            ),
            const _NavTile(
              title: 'Saved Wishlist',
              icon: Icons.favorite_rounded,
              color: Colors.red,
              route: Routes.wishlist,
            ),
            _NavTile(
              title: 'Buyer Matching',
              icon: Icons.psychology_outlined,
              color: Colors.cyan.shade700,
              route: Routes.requirementMatching,
            ),
            _NavTile(
              title: 'Inspections',
              icon: Icons.fact_check_outlined,
              color: Colors.green.shade700,
              route: Routes.inspectionReport,
            ),
            const _NavTile(
              title: 'Documents',
              icon: Icons.folder_shared_outlined,
              color: Colors.brown,
              route: Routes.documentManagement,
            ),
            if (isAdmin)
              _NavTile(
                title: 'Admin Desk',
                icon: Icons.admin_panel_settings_outlined,
                color: Colors.red.shade700,
                route: Routes.adminManagement,
              ),
            const _NavTile(
              title: 'My Profile',
              icon: Icons.account_circle_outlined,
              color: Colors.blueGrey,
              route: Routes.profile,
            ),
            const _NavTile(
              title: 'Settings',
              icon: Icons.tune_rounded,
              color: Colors.grey,
              route: Routes.settings,
            ),
          ],
        ),
      ],
    );
  }
}

class _NavTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final String route;

  const _NavTile({
    required this.title,
    required this.icon,
    required this.color,
    required this.route,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Get.toNamed(route),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.cardBg(context),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border(context)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withAlpha(25),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 20, color: color),
            ),
            const SizedBox(height: 6),
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
