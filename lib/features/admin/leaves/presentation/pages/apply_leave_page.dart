import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/app_widgets.dart';
import '../../../../../data/dummy/dummy_models.dart';
import '../../../bloc/admin_workflow_cubit.dart';

class ApplyLeavePage extends StatefulWidget {
  final bool isStaff;
  const ApplyLeavePage({Key? key, this.isStaff = false}) : super(key: key);

  @override
  State<ApplyLeavePage> createState() => _ApplyLeavePageState();
}

class _ApplyLeavePageState extends State<ApplyLeavePage> {
  final _reasonController = TextEditingController();
  String _leaveType = 'Sick Leave';

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _apply(BuildContext context) async {
    if (_reasonController.text.trim().isEmpty) return;
    final lv = Leave(
      id: 'LV${DateTime.now().millisecondsSinceEpoch}',
      userId: widget.isStaff ? 'STF9082' : 'TCH01',
      userName: widget.isStaff ? 'Raj Kumar' : 'Amit Sharma',
      role: widget.isStaff ? 'Staff' : 'Teacher',
      leaveType: _leaveType,
      startDate: DateTime.now().add(const Duration(days: 1)),
      endDate: DateTime.now().add(const Duration(days: 2)),
      reason: _reasonController.text.trim(),
      status: 'Pending',
    );
    await context.read<AdminWorkflowCubit>().applyLeave(lv);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Leave applied successfully!'),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Request Leave')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            AppDropdown<String>(
              label: 'Leave Category',
              value: _leaveType,
              items: const [
                DropdownMenuItem(
                  value: 'Sick Leave',
                  child: Text('Sick Leave'),
                ),
                DropdownMenuItem(
                  value: 'Casual Leave',
                  child: Text('Casual Leave'),
                ),
              ],
              onChanged: (val) => setState(() => _leaveType = val!),
            ),
            AppSpacing.verticalMd,
            AppTextField(
              label: 'Reason for absence',
              controller: _reasonController,
            ),
            AppSpacing.verticalLg,
            AppButton(
              text: 'Submit Application',
              onPressed: () => _apply(context),
            ),
          ],
        ),
      ),
    );
  }
}
