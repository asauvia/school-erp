import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/app_widgets.dart';
import '../../../../../data/dummy/dummy_models.dart';
import '../../../../admin/bloc/admin_workflow_cubit.dart';
import '../../../../admin/students/presentation/bloc/directory_cubit.dart';
import '../../../../auth/presentation/bloc/auth_cubit.dart';

class TeacherSalaryPage extends StatelessWidget {
  const TeacherSalaryPage({Key? key}) : super(key: key);

  String _resolveTeacherId(BuildContext context) {
    final authState = context.read<AuthCubit>().state;
    final dirState = context.read<DirectoryCubit>().state;
    if (authState is AuthAuthenticated && dirState is DirectoryLoaded) {
      final match = dirState.teachers.where(
        (t) => t.email.toLowerCase() == authState.user.email.toLowerCase(),
      );
      if (match.isNotEmpty) {
        return match.first.id;
      }
    }
    return 'TCH01';
  }

  void _showPayslipSheet(BuildContext context, TeacherSalary salary) {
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Payslip • ${salary.month}',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '${salary.teacherName} (${salary.designation})',
                          style: const TextStyle(color: AppColors.textSecondaryLight),
                        ),
                      ],
                    ),
                    AppStatusBadge(label: salary.status, status: salary.status),
                  ],
                ),
                AppSpacing.verticalMd,
                const Divider(),
                _buildRow('Basic Salary', '₹${salary.basicSalary.toStringAsFixed(0)}'),
                _buildRow('Allowances (+)', '₹${salary.allowances.toStringAsFixed(0)}', valueColor: AppColors.success),
                _buildRow('Deductions (-)', '₹${salary.deductions.toStringAsFixed(0)}', valueColor: AppColors.error),
                const Divider(),
                _buildRow('Net Salary', '₹${salary.netSalary.toStringAsFixed(0)}', isBold: true),
                AppSpacing.verticalSm,
                _buildRow('Payment Mode', salary.paymentMode),
                if (salary.transactionId != null) _buildRow('Transaction ID', salary.transactionId!),
                if (salary.paidDate != null)
                  _buildRow('Paid Date', DateFormat('dd MMM yyyy').format(salary.paidDate!)),
                if (salary.remarks != null && salary.remarks!.isNotEmpty) _buildRow('Remarks', salary.remarks!),
                AppSpacing.verticalMd,
                AppButton(
                  text: 'Close',
                  isOutlined: true,
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRow(String label, String value, {bool isBold = false, Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
              color: isBold ? null : AppColors.textSecondaryLight,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              fontSize: isBold ? 16 : 14,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final teacherId = _resolveTeacherId(context);

    return Scaffold(
      appBar: AppBar(title: const Text('My Salary & Payslips')),
      body: BlocBuilder<AdminWorkflowCubit, AdminWorkflowState>(
        builder: (context, state) {
          if (state is AdminWorkflowLoading || state is AdminWorkflowInitial) {
            return const AppLoading();
          }
          if (state is AdminWorkflowFailure) {
            return Center(child: Text('Error: ${state.message}'));
          }

          final loaded = state as AdminWorkflowLoaded;
          final mySalaries = loaded.salaries.where((s) => s.teacherId == teacherId).toList();

          final totalCredited = mySalaries
              .where((s) => s.status == 'Paid')
              .fold(0.0, (sum, s) => sum + s.netSalary);
          final pendingAmount = mySalaries
              .where((s) => s.status == 'Pending')
              .fold(0.0, (sum, s) => sum + s.netSalary);

          return Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: AppStatCard(
                        title: 'Total Credited',
                        value: '₹${totalCredited.toStringAsFixed(0)}',
                        icon: Icons.verified,
                        color: AppColors.success,
                      ),
                    ),
                    AppSpacing.horizontalSm,
                    Expanded(
                      child: AppStatCard(
                        title: 'Pending',
                        value: '₹${pendingAmount.toStringAsFixed(0)}',
                        icon: Icons.schedule,
                        color: AppColors.warning,
                      ),
                    ),
                  ],
                ),
                AppSpacing.verticalLg,
                const AppSectionHeader(title: 'Monthly Payslips'),
                Expanded(
                  child: mySalaries.isEmpty
                      ? const AppEmptyState(
                          title: 'No salary records found',
                          message: 'Your monthly payslips will appear here once generated by Admin.',
                        )
                      : ListView.builder(
                          itemCount: mySalaries.length,
                          itemBuilder: (context, index) {
                            final salary = mySalaries[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                              child: ListTile(
                                onTap: () => _showPayslipSheet(context, salary),
                                leading: CircleAvatar(
                                  backgroundColor: (salary.status == 'Paid'
                                          ? AppColors.success
                                          : AppColors.warning)
                                      .withOpacity(0.12),
                                  child: Icon(
                                    salary.status == 'Paid' ? Icons.receipt_long : Icons.hourglass_bottom,
                                    color: salary.status == 'Paid' ? AppColors.success : AppColors.warning,
                                  ),
                                ),
                                title: Text(
                                  salary.month,
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                subtitle: Text(
                                  'Basic: ₹${salary.basicSalary.toStringAsFixed(0)} • Net: ₹${salary.netSalary.toStringAsFixed(0)}',
                                ),
                                trailing: AppStatusBadge(label: salary.status, status: salary.status),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
