import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../../app/router/route_names.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/app_widgets.dart';
import '../../../../auth/presentation/bloc/auth_cubit.dart';
import '../../../../school_screens.dart'; // sharing layouts

class StaffDashboardPage extends StatefulWidget {
  const StaffDashboardPage({Key? key}) : super(key: key);

  @override
  State<StaffDashboardPage> createState() => _StaffDashboardPageState();
}

class _StaffDashboardPageState extends State<StaffDashboardPage> {
  @override
  Widget build(BuildContext context) {
    final user = (context.read<AuthCubit>().state as AuthAuthenticated).user;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Staff Dashboard'),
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
                      Text('Good Morning, Raj 👋',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                      const Text('Department: Accounts | Accountant', style: TextStyle(fontSize: 12, color: AppColors.textSecondaryLight)),
                    ],
                  ),
                ),
              ],
            ),
            AppSpacing.verticalMd,
            const Card(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: Column(
                  children: [
                    Text('Accounts Ledger Today', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    AppSpacing.verticalMd,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Column(
                          children: [
                            Text('₹85,000', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.success)),
                            Text('Today\'s Collection'),
                          ],
                        ),
                        Column(
                          children: [
                            Text('₹12.4L', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.warning)),
                            Text('Pending Dues'),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            AppSpacing.verticalLg,
            const AppSectionHeader(title: 'Quick Actions'),
            Row(
              children: [
                Expanded(
                  child: AppCard(
                    onTap: () => context.push(RouteNames.staffFees),
                    child: const Column(
                      children: [
                        Icon(Icons.payment, color: AppColors.primary, size: 28),
                        SizedBox(height: 8),
                        Text('Collect Fees', style: TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
                AppSpacing.horizontalSm,
                Expanded(
                  child: AppCard(
                    onTap: () => context.push(RouteNames.staffAdmissions),
                    child: const Column(
                      children: [
                        Icon(Icons.person_add_alt_1, color: AppColors.secondary, size: 28),
                        SizedBox(height: 8),
                        Text('New Admission', style: TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
