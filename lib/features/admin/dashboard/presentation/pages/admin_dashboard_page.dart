import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../../app/router/route_names.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/app_widgets.dart';
import '../../../../auth/presentation/bloc/auth_cubit.dart';
import '../bloc/dashboard_cubit.dart';
import '../../../../school_screens.dart'; // temporary layout sharing

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({Key? key}) : super(key: key);

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  @override
  Widget build(BuildContext context) {
    final user = (context.read<AuthCubit>().state as AuthAuthenticated).user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('School Overview'),
        actions: [
          IconButton(
            icon: const Icon(Icons.developer_mode),
            onPressed: () => showDevRoleSwitcher(context),
          ),
          IconButton(
            icon: const Icon(Icons.notifications_active),
            onPressed: () => context.go(RouteNames.adminNotifications),
          ),
        ],
      ),
      body: BlocBuilder<DashboardCubit, DashboardState>(
        builder: (context, state) {
          if (state is DashboardLoading) {
            return const AppLoading();
          } else if (state is DashboardFailure) {
            return AppEmptyState(
              title: 'Error loading statistics',
              message: state.error,
              onActionTap: () => context.read<DashboardCubit>().loadDashboardData(),
              actionLabel: 'Retry',
            );
          } else if (state is DashboardLoaded) {
            return RefreshIndicator(
              onRefresh: () => context.read<DashboardCubit>().loadDashboardData(),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.md),
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(radius: 24, backgroundImage: NetworkImage(user.profileImage)),
                        AppSpacing.horizontalMd,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Good Morning, Admin 👋',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                              const Text('Session 2026 - 27 (Active)', style: TextStyle(fontSize: 12, color: AppColors.textSecondaryLight)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    AppSpacing.verticalMd,
                    GridView(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: MediaQuery.of(context).size.width >= 1150 ? 4 : 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        mainAxisExtent: 114,
                      ),
                      children: [
                        AppStatCard(title: 'Students', value: '${state.students.length}', icon: Icons.school, color: AppColors.primary),
                        AppStatCard(title: 'Teachers', value: '${state.teachers.length}', icon: Icons.people, color: AppColors.secondary),
                        AppStatCard(title: 'Pending Fees', value: '₹${state.pendingFees}L', icon: Icons.money, color: AppColors.warning),
                        AppStatCard(title: 'Attendance', value: '${state.todayAttendanceRate}%', icon: Icons.check_circle, color: AppColors.success),
                      ],
                    ),
                    AppSpacing.verticalLg,
                    const AppSectionHeader(title: 'Quick Actions'),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildQuickActionItem(context, Icons.person_add, 'Add Student', () => context.push(RouteNames.adminStudentCreate)),
                          _buildQuickActionItem(context, Icons.assignment_turned_in, 'Attendance', () => context.push(RouteNames.adminAttendance)),
                          _buildQuickActionItem(context, Icons.campaign, 'Notice', () => context.push(RouteNames.adminNotices)),
                          _buildQuickActionItem(context, Icons.account_balance_wallet, 'Salary', () => context.push(RouteNames.adminSalary)),
                          _buildQuickActionItem(context, Icons.book, 'Academics', () => context.push(RouteNames.adminAcademics)),
                        ],
                      ),
                    ),
                    AppSpacing.verticalLg,
                    const AppSectionHeader(title: 'Recent Announcements'),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: state.notices.take(2).length,
                      itemBuilder: (context, idx) {
                        final notice = state.notices[idx];
                        return Card(
                          child: ListTile(
                            title: Text(notice.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text(notice.content, maxLines: 2, overflow: TextOverflow.ellipsis),
                            trailing: AppStatusBadge(label: notice.category, status: notice.category),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildQuickActionItem(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(right: 12),
      width: 100,
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primary, size: 28),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
