import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy Policy'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                borderRadius: AppRadius.radiusLg,
                border: Border.all(
                  color: isDark ? AppColors.borderDark : AppColors.borderLight,
                ),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Vidyasphere — Privacy Policy',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Effective Date: December 12, 2026 • Operated by Asauvia',
                    style: TextStyle(color: AppColors.textSecondaryLight),
                  ),
                  Divider(height: 32),
                  _PolicySection(
                    title: '1. Overview',
                    body:
                        'Vidyasphere ("we", "our", or "us") provides a School ERP & Parent Portal platform for educational institutions, administrators, principals, teachers, staff, students, and parents. This Privacy Policy explains how we collect, use, store, and protect information within the Vidyasphere applications and web portals.',
                  ),
                  _PolicySection(
                    title: '2. Information We Collect',
                    body:
                        '• Account & Profile Information: Name, email address, phone number, role (Admin, Principal, Teacher, Staff, Parent), and profile photo.\n'
                        '• Academic & Attendance Records: Student class/section assignments, attendance logs, homework, exam schedules, marks, and report cards.\n'
                        '• Administrative & Payroll Records: Fee invoices, payment receipts, leave requests, and teacher salary/payslip records.\n'
                        '• Technical & Audit Data: System audit logs (actions and timestamps) and local session preferences required to keep you signed in securely.',
                  ),
                  _PolicySection(
                    title: '3. How We Use Information',
                    body:
                        '• To operate core school management workflows including attendance, academics, homework, examinations, fee collection, leave approvals, and payroll.\n'
                        '• To enforce strict role-based access control so teachers only access their assigned classes and parents only access their own children\'s records.\n'
                        '• To send school notices, academic updates, and administrative alerts.\n'
                        '• To maintain security and accountability through audit logs.',
                  ),
                  _PolicySection(
                    title: '4. Data Sharing & Third Parties',
                    body:
                        'We do not sell, rent, or trade personal data to third parties. Data is shared only with authorized school personnel according to their assigned role, or with payment/infrastructure providers strictly required to deliver the service.',
                  ),
                  _PolicySection(
                    title: '5. Data Security & Retention',
                    body:
                        'We use encrypted transport (HTTPS), secure local token storage, and role-based authorization guards. School records are retained for as long as the institution maintains an active account or as required by applicable education regulations.',
                  ),
                  _PolicySection(
                    title: '6. Children\'s Privacy',
                    body:
                        'Student records are managed exclusively by authorized school administrators and teachers, and viewed by verified parents/guardians. Children do not create independent public accounts on Vidyasphere.',
                  ),
                  _PolicySection(
                    title: '7. Your Rights & Contact Us',
                    body:
                        'Parents, teachers, and school staff may request correction or deletion of their personal data through their school administrator or by contacting our support team:\n\n'
                        'Email: support@asauvia.com\n'
                        'Website: https://portal.vidyasphere.asauvia.com',
                  ),
                ],
              ),
            ),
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
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: const TextStyle(height: 1.5),
          ),
        ],
      ),
    );
  }
}
