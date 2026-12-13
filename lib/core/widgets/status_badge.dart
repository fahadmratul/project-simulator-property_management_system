import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  final bool compact;

  const StatusBadge({
    super.key,
    required this.status,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppColors.getStatusColor(status);
    final isDark = AppColors.isDark(context);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: isDark ? color.withAlpha(45) : color.withAlpha(25),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withAlpha(110), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            status,
            style: TextStyle(
              color: isDark ? color.withAlpha(255) : color,
              fontWeight: FontWeight.w700,
              fontSize: compact ? 11 : 12,
            ),
          ),
        ],
      ),
    );
  }
}

class RoleBadge extends StatelessWidget {
  final String role;

  const RoleBadge({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    Color bg;
    Color fg;
    IconData icon;

    switch (role.toLowerCase()) {
      case 'admin':
        bg = isDark ? const Color(0xFF7F1D1D) : const Color(0xFFFEE2E2);
        fg = isDark ? const Color(0xFFFCA5A5) : const Color(0xFFDC2626);
        icon = Icons.admin_panel_settings_rounded;
        break;
      case 'seller':
        bg = isDark ? const Color(0xFF78350F) : const Color(0xFFFEF3C7);
        fg = isDark ? const Color(0xFFFDE68A) : const Color(0xFFD97706);
        icon = Icons.real_estate_agent_rounded;
        break;
      case 'agent':
        bg = isDark ? const Color(0xFF4C1D95) : const Color(0xFFEDE9FE);
        fg = isDark ? const Color(0xFFDDD6FE) : const Color(0xFF7C3AED);
        icon = Icons.business_center_rounded;
        break;
      case 'customer':
        bg = isDark ? const Color(0xFF134E4A) : const Color(0xFFCCFBF1);
        fg = isDark ? const Color(0xFF99F6E4) : const Color(0xFF0F766E);
        icon = Icons.person_outline_rounded;
        break;
      case 'buyer':
      default:
        bg = isDark ? const Color(0xFF0C4A6E) : const Color(0xFFE0F2FE);
        fg = isDark ? const Color(0xFF7DD3FC) : const Color(0xFF0284C7);
        icon = Icons.person_rounded;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 4),
          Text(
            role,
            style: TextStyle(
              color: fg,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
