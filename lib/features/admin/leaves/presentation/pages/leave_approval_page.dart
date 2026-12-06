import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/app_widgets.dart';
import '../../../bloc/admin_workflow_cubit.dart';

class LeaveApprovalPage extends StatefulWidget {
  const LeaveApprovalPage({super.key});

  @override
  State<LeaveApprovalPage> createState() => _LeaveApprovalPageState();
}

class _LeaveApprovalPageState extends State<LeaveApprovalPage> {
  String _statusFilter = 'All';

  Future<void> _updateStatus(BuildContext context, String id, String status) async {
    await context.read<AdminWorkflowCubit>().updateLeaveStatus(id, status);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Leave status updated to: $status'),
          backgroundColor: status == 'Approved' ? AppColors.success : AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Leave Requests & History')),
      body: BlocBuilder<AdminWorkflowCubit, AdminWorkflowState>(
        builder: (context, state) {
          if (state is AdminWorkflowLoading || state is AdminWorkflowInitial) {
            return const AppLoading();
          }
          if (state is AdminWorkflowFailure) {
            return Center(child: Text('Error: ${state.message}'));
          }
          final loaded = state as AdminWorkflowLoaded;
          final allLeaves = loaded.leaves;

          final pendingCount = allLeaves.where((l) => l.status == 'Pending').length;
          final approvedCount = allLeaves.where((l) => l.status == 'Approved').length;
          final rejectedCount = allLeaves.where((l) => l.status == 'Rejected').length;

          final filteredLeaves = _statusFilter == 'All'
              ? allLeaves
              : allLeaves.where((l) => l.status == _statusFilter).toList();

          return RefreshIndicator(
            onRefresh: () => context.read<AdminWorkflowCubit>().loadAll(),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilterChip('All', allLeaves.length),
                        _buildFilterChip('Pending', pendingCount),
                        _buildFilterChip('Approved', approvedCount),
                        _buildFilterChip('Rejected', rejectedCount),
                      ],
                    ),
                  ),
                  AppSpacing.verticalSm,
                  Expanded(
                    child: filteredLeaves.isEmpty
                        ? AppEmptyState(
                            title: 'No $_statusFilter leaves',
                            message: 'Leave requests matching this filter will appear here.',
                          )
                        : ListView.builder(
                            itemCount: filteredLeaves.length,
                            itemBuilder: (context, idx) {
                              final lv = filteredLeaves[idx];
                              return Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(AppSpacing.sm),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      ListTile(
                                        title: Text(
                                          lv.userName,
                                          style: const TextStyle(fontWeight: FontWeight.bold),
                                        ),
                                        subtitle: Text(
                                          'Role: ${lv.role} | Type: ${lv.leaveType}\n'
                                          'Duration: ${DateFormat('dd MMM yyyy').format(lv.startDate)} - ${DateFormat('dd MMM yyyy').format(lv.endDate)}',
                                        ),
                                        trailing: AppStatusBadge(
                                          label: lv.status,
                                          status: lv.status,
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 16),
                                        child: Text(
                                          'Reason: ${lv.reason}',
                                          style: const TextStyle(fontStyle: FontStyle.italic),
                                        ),
                                      ),
                                      if (lv.status == 'Pending') ...[
                                        AppSpacing.verticalSm,
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.end,
                                          children: [
                                            TextButton(
                                              onPressed: () =>
                                                  _updateStatus(context, lv.id, 'Rejected'),
                                              child: const Text(
                                                'Reject',
                                                style: TextStyle(color: AppColors.error),
                                              ),
                                            ),
                                            AppSpacing.horizontalSm,
                                            ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                minimumSize: const Size(100, 38),
                                              ),
                                              onPressed: () =>
                                                  _updateStatus(context, lv.id, 'Approved'),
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
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFilterChip(String label, int count) {
    final selected = _statusFilter == label;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text('$label ($count)'),
        selected: selected,
        onSelected: (_) => setState(() => _statusFilter = label),
      ),
    );
  }
}
