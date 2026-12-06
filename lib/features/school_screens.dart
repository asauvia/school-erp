import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../app/router/route_names.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/erp_web_responsive_shell.dart';
import '../core/widgets/app_widgets.dart';
import '../core/widgets/app_confirmation_dialog.dart';
import '../data/dummy/dummy_models.dart';
import '../data/dummy/dummy_school_repository.dart';
import '../data/dummy/school_repository.dart';
import 'auth/presentation/bloc/auth_cubit.dart';

// Dev role selector sheet helper
void showDevRoleSwitcher(BuildContext context) {
  if (!kDebugMode) return;
  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
    ),
    builder: (ctx) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Developer Demo Mode 🛠️',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              AppSpacing.verticalSm,
              Text(
                'Instantly switch active role to test dashboards.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondaryLight),
              ),
              AppSpacing.verticalMd,
              ListTile(
                leading: const Icon(Icons.admin_panel_settings, color: AppColors.primary),
                title: const Text('Switch to Admin'),
                onTap: () {
                  Navigator.pop(ctx);
                  context.read<AuthCubit>().switchRole('admin');
                },
              ),
              ListTile(
                leading: const Icon(Icons.menu_book, color: AppColors.secondary),
                title: const Text('Switch to Teacher'),
                onTap: () {
                  Navigator.pop(ctx);
                  context.read<AuthCubit>().switchRole('teacher');
                },
              ),
              ListTile(
                leading: const Icon(Icons.engineering, color: AppColors.accent),
                title: const Text('Switch to Staff'),
                onTap: () {
                  Navigator.pop(ctx);
                  context.read<AuthCubit>().switchRole('staff');
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}

// Global Profile Bottom Sheet with toggle dark mode, logout & dev switcher
void showProfileSheetFromLegacy(BuildContext context) {
  final authState = context.read<AuthCubit>().state;
  final user = authState is AuthAuthenticated ? authState.user : null;
  
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg))),
    builder: (ctx) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundImage: user != null ? NetworkImage(user.profileImage) : null,
                ),
                AppSpacing.horizontalMd,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user?.name ?? 'Admin Profile', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                      Text(user?.email ?? 'admin@school.com', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondaryLight)),
                      AppStatusBadge(label: user?.role.toUpperCase() ?? 'ADMIN', status: 'active'),
                    ],
                  ),
                ),
              ],
            ),
            AppSpacing.verticalLg,
            if (kDebugMode) ...[
              ListTile(
                leading: const Icon(Icons.developer_mode, color: AppColors.primary),
                title: const Text('Developer Options'),
                subtitle: const Text('Switch developer mock role'),
                onTap: () {
                  Navigator.pop(ctx);
                  showDevRoleSwitcher(context);
                },
              ),
              const Divider(),
            ],
            ListTile(
              leading: const Icon(Icons.dark_mode_outlined),
              title: const Text('Dark Mode Toggle'),
              subtitle: const Text('Change display appearance'),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Appearance updated successfully')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: AppColors.error),
              title: const Text('Sign Out', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.bold)),
              onTap: () {
                Navigator.pop(ctx);
                context.read<AuthCubit>().logout().then((value) {
                  context.go(RouteNames.login);
                });
              },
            ),
          ],
        ),
      );
    },
  );
}

// ----------------------------------------------------
// Navigation Shells (For admin, teacher, staff)
// ----------------------------------------------------
class AdminNavigationShell extends StatelessWidget {
  final Widget child;
  const AdminNavigationShell({Key? key, required this.child}) : super(key: key);

  int _getSelectedIndex(String location) {
    if (location.startsWith(RouteNames.adminStudents)) return 1;
    if (location.startsWith(RouteNames.adminTeachers) ||
        location.startsWith(RouteNames.adminStaff) ||
        location.startsWith(RouteNames.adminSalary) ||
        location.startsWith(RouteNames.adminAcademics)) return 2;
    if (location.startsWith(RouteNames.adminNotifications)) return 3;
    if (location.startsWith('/profile') || location.endsWith('/profile')) return 4;
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go(RouteNames.adminDashboard);
        break;
      case 1:
        context.go(RouteNames.adminStudents);
        break;
      case 2:
        _showOperationsSheet(context);
        break;
      case 3:
        context.go(RouteNames.adminNotifications);
        break;
      case 4:
        showProfileSheetFromLegacy(context);
        break;
    }
  }

  void _showOperationsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg))),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Admin Modules', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                AppSpacing.verticalMd,
                GridView.count(
                  shrinkWrap: true,
                  crossAxisCount: 3,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  children: [
                    _buildOpIcon(context, Icons.people, 'Teachers', () {
                      Navigator.pop(ctx);
                      context.go(RouteNames.adminTeachers);
                    }),
                    _buildOpIcon(context, Icons.badge, 'Staff', () {
                      Navigator.pop(ctx);
                      context.go(RouteNames.adminStaff);
                    }),
                    _buildOpIcon(context, Icons.collections_bookmark, 'Academics', () {
                      Navigator.pop(ctx);
                      context.go(RouteNames.adminAcademics);
                    }),
                    _buildOpIcon(context, Icons.calendar_month, 'Calendar', () {
                      Navigator.pop(ctx);
                      context.go(RouteNames.adminCalendar);
                    }),
                    _buildOpIcon(context, Icons.analytics, 'Reports', () {
                      Navigator.pop(ctx);
                      context.go(RouteNames.adminReports);
                    }),
                    _buildOpIcon(context, Icons.security, 'Audit Logs', () {
                      Navigator.pop(ctx);
                      context.go(RouteNames.adminAuditLogs);
                    }),
                    _buildOpIcon(context, Icons.account_balance_wallet, 'Salary', () {
                      Navigator.pop(ctx);
                      context.go(RouteNames.adminSalary);
                    }),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildOpIcon(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.radiusMd,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(icon, color: AppColors.primary),
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final mobileScaffold = Scaffold(
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _getSelectedIndex(location),
        onTap: (index) => _onItemTapped(index, context),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.school), label: 'Students'),
          BottomNavigationBarItem(icon: Icon(Icons.grid_view), label: 'Operations'),
          BottomNavigationBarItem(icon: Icon(Icons.notifications), label: 'Alerts'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );

    return ErpWebResponsiveShell(
      roleLabel: 'Admin Portal',
      mobileScaffold: mobileScaffold,
      navItems: const [
        ErpNavItem(label: 'Dashboard', icon: Icons.dashboard, path: RouteNames.adminDashboard),
        ErpNavItem(label: 'Students', icon: Icons.school, path: RouteNames.adminStudents),
        ErpNavItem(label: 'Teachers', icon: Icons.people, path: RouteNames.adminTeachers),
        ErpNavItem(label: 'Staff', icon: Icons.badge, path: RouteNames.adminStaff),
        ErpNavItem(label: 'Teacher Salary', icon: Icons.account_balance_wallet, path: RouteNames.adminSalary),
        ErpNavItem(label: 'Fees', icon: Icons.payment, path: RouteNames.adminFees),
        ErpNavItem(label: 'Academics', icon: Icons.collections_bookmark, path: RouteNames.adminAcademics),
        ErpNavItem(label: 'Attendance', icon: Icons.check_circle_outline, path: RouteNames.adminAttendance),
        ErpNavItem(label: 'Leaves', icon: Icons.event_busy, path: RouteNames.adminLeaves),
        ErpNavItem(label: 'Notices', icon: Icons.campaign, path: RouteNames.adminNotices),
        ErpNavItem(label: 'Calendar', icon: Icons.calendar_month, path: RouteNames.adminCalendar),
        ErpNavItem(label: 'Reports', icon: Icons.analytics, path: RouteNames.adminReports),
        ErpNavItem(label: 'Audit Logs', icon: Icons.security, path: RouteNames.adminAuditLogs),
        ErpNavItem(label: 'Notifications', icon: Icons.notifications, path: RouteNames.adminNotifications),
      ],
      child: child,
    );
  }
}

class TeacherNavigationShell extends StatelessWidget {
  final Widget child;
  const TeacherNavigationShell({Key? key, required this.child}) : super(key: key);

  int _getSelectedIndex(String location) {
    if (location.startsWith(RouteNames.teacherAttendance)) return 1;
    if (location.startsWith(RouteNames.teacherHomework)) return 2;
    if (location.startsWith(RouteNames.teacherNotices)) return 3;
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go(RouteNames.teacherDashboard);
        break;
      case 1:
        context.go(RouteNames.teacherAttendance);
        break;
      case 2:
        context.go(RouteNames.teacherHomework);
        break;
      case 3:
        context.go(RouteNames.teacherNotices);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final mobileScaffold = Scaffold(
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _getSelectedIndex(location),
        onTap: (index) => _onItemTapped(index, context),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.check_circle_outline), label: 'Attendance'),
          BottomNavigationBarItem(icon: Icon(Icons.assignment), label: 'Homework'),
          BottomNavigationBarItem(icon: Icon(Icons.campaign), label: 'Notices'),
        ],
      ),
    );

    return ErpWebResponsiveShell(
      roleLabel: 'Teacher Portal',
      mobileScaffold: mobileScaffold,
      navItems: const [
        ErpNavItem(label: 'Dashboard', icon: Icons.dashboard, path: RouteNames.teacherDashboard),
        ErpNavItem(label: 'My Classes', icon: Icons.class_, path: RouteNames.teacherClasses),
        ErpNavItem(label: 'Students', icon: Icons.people, path: RouteNames.teacherStudents),
        ErpNavItem(label: 'Attendance', icon: Icons.check_circle_outline, path: RouteNames.teacherAttendance),
        ErpNavItem(label: 'Homework', icon: Icons.assignment, path: RouteNames.teacherHomework),
        ErpNavItem(label: 'Exams', icon: Icons.quiz, path: RouteNames.teacherExams),
        ErpNavItem(label: 'Marks', icon: Icons.edit_note, path: RouteNames.teacherMarks),
        ErpNavItem(label: 'My Salary', icon: Icons.account_balance_wallet, path: RouteNames.teacherSalary),
        ErpNavItem(label: 'Leaves', icon: Icons.event_busy, path: RouteNames.teacherLeaves),
        ErpNavItem(label: 'Notices', icon: Icons.campaign, path: RouteNames.teacherNotices),
        ErpNavItem(label: 'Notifications', icon: Icons.notifications, path: RouteNames.teacherNotifications),
      ],
      child: child,
    );
  }
}

class StaffNavigationShell extends StatelessWidget {
  final Widget child;
  const StaffNavigationShell({Key? key, required this.child}) : super(key: key);

  int _getSelectedIndex(String location) {
    if (location.startsWith(RouteNames.staffStudents)) return 1;
    if (location.startsWith(RouteNames.staffFees)) return 2;
    if (location.startsWith(RouteNames.staffReports)) return 3;
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go(RouteNames.staffDashboard);
        break;
      case 1:
        context.go(RouteNames.staffStudents);
        break;
      case 2:
        context.go(RouteNames.staffFees);
        break;
      case 3:
        context.go(RouteNames.staffReports);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final mobileScaffold = Scaffold(
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _getSelectedIndex(location),
        onTap: (index) => _onItemTapped(index, context),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Students'),
          BottomNavigationBarItem(icon: Icon(Icons.payment), label: 'Fees'),
          BottomNavigationBarItem(icon: Icon(Icons.analytics), label: 'Reports'),
        ],
      ),
    );

    return ErpWebResponsiveShell(
      roleLabel: 'Staff Portal',
      mobileScaffold: mobileScaffold,
      navItems: const [
        ErpNavItem(label: 'Dashboard', icon: Icons.dashboard, path: RouteNames.staffDashboard),
        ErpNavItem(label: 'Students', icon: Icons.people, path: RouteNames.staffStudents),
        ErpNavItem(label: 'Admissions', icon: Icons.person_add, path: RouteNames.staffAdmissions),
        ErpNavItem(label: 'Fees', icon: Icons.payment, path: RouteNames.staffFees),
        ErpNavItem(label: 'Attendance', icon: Icons.check_circle_outline, path: RouteNames.staffAttendance),
        ErpNavItem(label: 'Leaves', icon: Icons.event_busy, path: RouteNames.staffLeaves),
        ErpNavItem(label: 'Notices', icon: Icons.campaign, path: RouteNames.staffNotices),
        ErpNavItem(label: 'Reports', icon: Icons.analytics, path: RouteNames.staffReports),
        ErpNavItem(label: 'Notifications', icon: Icons.notifications, path: RouteNames.staffNotifications),
      ],
      child: child,
    );
  }
}
