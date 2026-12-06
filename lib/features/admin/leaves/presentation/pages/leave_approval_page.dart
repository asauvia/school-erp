import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/app_widgets.dart';
import '../../../../../data/dummy/dummy_models.dart';
import '../../../bloc/admin_workflow_cubit.dart';

class LeaveApprovalPage extends StatefulWidget {
  const LeaveApprovalPage({Key? key}) : super(key: key);

  @override
  State<LeaveApprovalPage> createState() => _LeaveApprovalPageState();
}

class _LeaveApprovalPageState extends State<LeaveApprovalPage> {
  Future<void> _updateStatus(BuildContext context, String id, String status) async {
    await context.read<AdminWorkflowCubit>().updateLeaveStatus(id, status);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Leave status updated to: $status'), backgroundColor: AppColors.success),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Leave Requests Ledger')),
      body: BlocBuilder<AdminWorkflowCubit, AdminWorkflowState>(
        builder: (context, state) {
          if (state is AdminWorkflowLoading || state is AdminWorkflowInitial) {
            return const AppLoading();
          }
          if (state is AdminWorkflowFailure) {
            return Center(child: Text('Error: ${state.message}'));
          }
          final loaded = state as AdminWorkflowLoaded;

          return RefreshIndicator(
            onRefresh: () => context.read<AdminWorkflowCubit>().loadAll(),
            child: ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: loaded.leaves.length,
              itemBuilder: (context, idx) {
                final lv = loaded.leaves[idx];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ListTile(
                          title: Text(lv.userName, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('Role: ${lv.role} | Type: ${lv.leaveType}\nDuration: ${DateFormat('dd MMM').format(lv.startDate)} - ${DateFormat('dd MMM yyyy').format(lv.endDate)}'),
                          trailing: AppStatusBadge(label: lv.status, status: lv.status),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(lv.reason, style: const TextStyle(fontStyle: FontStyle.italic)),
                        ),
                        if (lv.status == 'Pending') ...[
                          AppSpacing.verticalSm,
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                onPressed: () => _updateStatus(context, lv.id, 'Rejected'),
                                child: const Text('Reject', style: TextStyle(color: AppColors.error)),
                              ),
                              ElevatedButton(
                                onPressed: () => _updateStatus(context, lv.id, 'Approved'),
                                child: const Text('Approve'),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
