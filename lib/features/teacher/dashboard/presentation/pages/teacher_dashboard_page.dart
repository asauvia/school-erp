import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../../app/router/route_names.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/app_widgets.dart';
import '../../../../auth/presentation/bloc/auth_cubit.dart';
import '../../../../school_screens.dart'; // sharing layouts

class TeacherDashboardPage extends StatefulWidget {
  const TeacherDashboardPage({Key? key}) : super(key: key);

  @override
  State<TeacherDashboardPage> createState() => _TeacherDashboardPageState();
}

class _TeacherDashboardPageState extends State<TeacherDashboardPage> {
  @override
  Widget build(BuildContext context) {
    final user = (context.read<AuthCubit>().state as AuthAuthenticated).user;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Teacher Portal'),
        actions: [
          IconButton(icon: const Icon(Icons.developer_mode), onPressed: () => showDevRoleSwitcher(context)),
          IconButton(icon: const Icon(Icons.person_outline), onPressed: () => showProfileSheetFromLegacy(context)),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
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
                      Text('Good Morning, Amit 👋',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                      const Text('Mathematics Teacher | Academics', style: TextStyle(fontSize: 12, color: AppColors.textSecondaryLight)),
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
              children: const [
                AppStatCard(title: 'My Classes', value: '4', icon: Icons.class_, color: AppColors.primary),
                AppStatCard(title: 'Total Students', value: '148', icon: Icons.people, color: AppColors.secondary),
                AppStatCard(title: 'Attendance today', value: '94%', icon: Icons.check_circle, color: AppColors.success),
                AppStatCard(title: 'Pending Homework', value: '7', icon: Icons.pending_actions, color: AppColors.warning),
              ],
            ),
            AppSpacing.verticalLg,
            const AppSectionHeader(title: 'Quick Actions'),
            Row(
              children: [
                Expanded(
                  child: AppCard(
                    onTap: () => context.push(RouteNames.teacherAttendance),
                    child: const Column(
                      children: [
                        Icon(Icons.check_circle_outline, color: AppColors.primary, size: 28),
                        SizedBox(height: 8),
                        Text('Mark Attendance', style: TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
                AppSpacing.horizontalSm,
                Expanded(
                  child: AppCard(
                    onTap: () => context.push(RouteNames.teacherMarks),
                    child: const Column(
                      children: [
                        Icon(Icons.edit_note, color: AppColors.secondary, size: 28),
                        SizedBox(height: 8),
                        Text('Enter Marks', style: TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
                AppSpacing.horizontalSm,
                Expanded(
                  child: AppCard(
                    onTap: () => context.push(RouteNames.teacherSalary),
                    child: const Column(
                      children: [
                        Icon(Icons.account_balance_wallet, color: AppColors.success, size: 28),
                        SizedBox(height: 8),
                        Text('My Salary', style: TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            AppSpacing.verticalLg,
            const AppSectionHeader(title: 'My Schedule Today'),
            const Card(
              child: ListTile(
                leading: CircleAvatar(child: Text('1')),
                title: Text('Period 1: Mathematics (8-A)'),
                subtitle: Text('09:00 AM - 09:45 AM'),
              ),
            ),
            const Card(
              child: ListTile(
                leading: CircleAvatar(child: Text('2')),
                title: Text('Period 3: Physics (11-A)'),
                subtitle: Text('11:00 AM - 11:45 AM'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
