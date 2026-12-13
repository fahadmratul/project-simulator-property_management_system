import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';

class PrivacyPolicyView extends StatelessWidget {
  const PrivacyPolicyView({super.key});

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.accentAdaptive(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy Policy'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: accent.withAlpha(20),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: accent.withAlpha(60)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.privacy_tip_rounded, color: accent, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${AppConstants.appName} Privacy Policy',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                              color: AppColors.textPrimary(context),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Effective Date: December 2026 • Version ${AppConstants.appVersion}',
                            style: TextStyle(fontSize: 12, color: AppColors.textSecondary(context)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _PolicySection(
                title: '1. Information We Collect',
                body:
                    'We collect account registration details (name, username, email address, phone number, and selected role such as Customer, Buyer, Seller, or Agent), property listing specifications for flats and land, saved wishlists, buyer requirements, and optional verification documents submitted for account verification.',
              ),
              _PolicySection(
                title: '2. Identity & Verification Documents Security',
                body:
                    'Identity documents (NID, Passport, Driving License, or Brokerage License) uploaded through the Request Verification workflow are stored in private, non-public storage buckets. Access is strictly restricted by Row Level Security (RLS) to the document owner and explicitly authorized Administrators.',
              ),
              _PolicySection(
                title: '3. Role-Based Access Control (RBAC)',
                body:
                    'Account roles and permissions are enforced at the database and backend level. Regular users cannot elevate their privileges to Administrator. Only verified Administrators authenticated through the dedicated Admin Portal can review verification appeals, moderate reported properties, and remove problematic listings.',
              ),
              _PolicySection(
                title: '4. Property Reports & Moderation',
                body:
                    'When users report misleading or problematic property listings, their report reason, description, and account identifier are forwarded to Administrators for moderation. Admins may mark reports as Pending, Under Review, Fixed, or Rejected and provide direct feedback.',
              ),
              _PolicySection(
                title: '5. Password Security & Account Control',
                body:
                    'Passwords are managed securely through Supabase Authentication. Users may update their password or request a password reset link at any time from Account Settings or the Login screen. You may also request account deactivation from Settings.',
              ),
              _PolicySection(
                title: '6. Contact & Data Requests',
                body:
                    'For privacy inquiries, data correction requests, or verification appeals, contact the Property Management System administration team through in-app support or your registered account email.',
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _PolicySection extends StatelessWidget {
  final String title;
  final String body;

  const _PolicySection({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBg(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary(context),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: TextStyle(
              fontSize: 13,
              height: 1.5,
              color: AppColors.textSecondary(context),
            ),
          ),
        ],
      ),
    );
  }
}
