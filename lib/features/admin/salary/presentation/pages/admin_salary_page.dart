import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/app_widgets.dart';
import '../../../../../data/dummy/dummy_models.dart';
import '../../../bloc/admin_workflow_cubit.dart';
import '../../../students/presentation/bloc/directory_cubit.dart';

class AdminSalaryPage extends StatefulWidget {
  const AdminSalaryPage({super.key});

  @override
  State<AdminSalaryPage> createState() => _AdminSalaryPageState();
}

class _AdminSalaryPageState extends State<AdminSalaryPage> {
  String _statusFilter = 'All';
  String _searchQuery = '';
  final Set<String> _selectedTeacherIdsForUpcoming = {};
  bool _initializedUpcomingSelection = false;

  String get _upcomingMonth {
    final now = DateTime.now();
    final nextMonth = DateTime(now.year, now.month + 1, 1);
    return DateFormat('MMMM yyyy').format(nextMonth);
  }

  void _syncInitialUpcomingSelection(List<Teacher> teachers, List<TeacherSalary> salaries) {
    if (_initializedUpcomingSelection || teachers.isEmpty) return;
    _initializedUpcomingSelection = true;
    final upcoming = _upcomingMonth.toLowerCase();
    for (final t in teachers) {
      final alreadyExists = salaries.any(
        (s) => s.teacherId == t.id && s.month.toLowerCase() == upcoming,
      );
      if (!alreadyExists) {
        _selectedTeacherIdsForUpcoming.add(t.id);
      }
    }
  }

  void _showUpcomingMonthSheet(
    BuildContext context,
    List<Teacher> teachers,
    List<TeacherSalary> existingSalaries,
  ) {
    if (teachers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No teachers available in directory.')),
      );
      return;
    }

    final upcoming = _upcomingMonth;
    final alreadyProcessedIds = existingSalaries
        .where((s) => s.month.toLowerCase() == upcoming.toLowerCase())
        .map((s) => s.teacherId)
        .toSet();

    final basicCtrl = TextEditingController(text: '45000');
    final allowanceCtrl = TextEditingController(text: '5000');
    final deductionCtrl = TextEditingController(text: '2000');
    String paymentMode = 'Bank Transfer';
    bool generateSlips = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final eligibleTeachers =
                teachers.where((t) => !alreadyProcessedIds.contains(t.id)).toList();
            final selectedCount = eligibleTeachers
                .where((t) => _selectedTeacherIdsForUpcoming.contains(t.id))
                .length;
            final allSelected =
                eligibleTeachers.isNotEmpty && selectedCount == eligibleTeachers.length;

            return Padding(
              padding: EdgeInsets.only(
                left: AppSpacing.md,
                right: AppSpacing.md,
                top: AppSpacing.lg,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.lg,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(ctx).size.height * 0.85,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Upcoming Month: $upcoming',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const Text(
                                'Select teachers to include in payroll processing',
                                style: TextStyle(color: AppColors.textSecondaryLight),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: eligibleTeachers.isEmpty
                              ? null
                              : () {
                                  setState(() {
                                    if (allSelected) {
                                      for (final t in eligibleTeachers) {
                                        _selectedTeacherIdsForUpcoming.remove(t.id);
                                      }
                                    } else {
                                      for (final t in eligibleTeachers) {
                                        _selectedTeacherIdsForUpcoming.add(t.id);
                                      }
                                    }
                                  });
                                  setSheetState(() {});
                                },
                          child: Text(allSelected ? 'Deselect All' : 'Select All'),
                        ),
                      ],
                    ),
                    AppSpacing.verticalSm,
                    Flexible(
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: teachers.length,
                        itemBuilder: (context, idx) {
                          final t = teachers[idx];
                          final alreadyProcessed = alreadyProcessedIds.contains(t.id);
                          final isSelected = !alreadyProcessed &&
                              _selectedTeacherIdsForUpcoming.contains(t.id);
                          return CheckboxListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            value: isSelected,
                            onChanged: alreadyProcessed
                                ? null
                                : (val) {
                                    setState(() {
                                      if (val == true) {
                                        _selectedTeacherIdsForUpcoming.add(t.id);
                                      } else {
                                        _selectedTeacherIdsForUpcoming.remove(t.id);
                                      }
                                    });
                                    setSheetState(() {});
                                  },
                            title: Text(
                              t.name,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(
                              alreadyProcessed
                                  ? '${t.designation} • Already processed for $upcoming'
                                  : '${t.designation} • ${isSelected ? "Included" : "Excluded"}',
                              style: TextStyle(
                                color: alreadyProcessed
                                    ? AppColors.success
                                    : AppColors.textSecondaryLight,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const Divider(),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: basicCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Basic (₹)', isDense: true),
                          ),
                        ),
                        AppSpacing.horizontalSm,
                        Expanded(
                          child: TextFormField(
                            controller: allowanceCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Allowances (₹)', isDense: true),
                          ),
                        ),
                        AppSpacing.horizontalSm,
                        Expanded(
                          child: TextFormField(
                            controller: deductionCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Deductions (₹)', isDense: true),
                          ),
                        ),
                      ],
                    ),
                    AppSpacing.verticalSm,
                    AppDropdown<String>(
                      label: 'Payment Mode',
                      value: paymentMode,
                      items: const [
                        DropdownMenuItem(value: 'Bank Transfer', child: Text('Bank Transfer')),
                        DropdownMenuItem(value: 'UPI', child: Text('UPI')),
                        DropdownMenuItem(value: 'Cheque', child: Text('Cheque')),
                      ],
                      onChanged: (val) {
                        if (val != null) setSheetState(() => paymentMode = val);
                      },
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Generate Salary Slips (Optional)'),
                      subtitle: const Text('Enable to generate payslips immediately'),
                      value: generateSlips,
                      onChanged: (val) => setSheetState(() => generateSlips = val),
                    ),
                    AppSpacing.verticalSm,
                    AppButton(
                      text: 'Process $selectedCount Selected Teacher(s)',
                      onPressed: selectedCount == 0
                          ? null
                          : () async {
                              final selectedTeachers = eligibleTeachers
                                  .where((t) => _selectedTeacherIdsForUpcoming.contains(t.id))
                                  .toList();
                              final basic = double.tryParse(basicCtrl.text.trim()) ?? 45000;
                              final allowance = double.tryParse(allowanceCtrl.text.trim()) ?? 0;
                              final deduction = double.tryParse(deductionCtrl.text.trim()) ?? 0;

                              final count = await context
                                  .read<AdminWorkflowCubit>()
                                  .processUpcomingMonthSalaries(
                                    month: upcoming,
                                    selectedTeachers: selectedTeachers,
                                    basicSalary: basic,
                                    allowances: allowance,
                                    deductions: deduction,
                                    paymentMode: paymentMode,
                                    generateSlips: generateSlips,
                                  );
                              if (ctx.mounted) Navigator.pop(ctx);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Processed $count salary record(s) for $upcoming${generateSlips ? " with slips" : ""}',
                                    ),
                                    backgroundColor: AppColors.success,
                                  ),
                                );
                              }
                            },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showGenerateSalarySheet(BuildContext context, List<Teacher> teachers) {
    if (teachers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No teachers available in directory.')),
      );
      return;
    }

    final formKey = GlobalKey<FormState>();
    Teacher selectedTeacher = teachers.first;
    String selectedMonth = _upcomingMonth;
    String paymentMode = 'Bank Transfer';
    bool generateSlip = false;
    final basicController = TextEditingController(text: '45000');
    final allowanceController = TextEditingController(text: '5000');
    final deductionController = TextEditingController(text: '2000');
    final remarksController = TextEditingController();

    final months = [
      _upcomingMonth,
      DateFormat('MMMM yyyy').format(DateTime.now()),
      'November 2026',
      'October 2026',
    ].toSet().toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final basic = double.tryParse(basicController.text.trim()) ?? 0;
            final allowance = double.tryParse(allowanceController.text.trim()) ?? 0;
            final deduction = double.tryParse(deductionController.text.trim()) ?? 0;
            final net = basic + allowance - deduction;

            return Padding(
              padding: EdgeInsets.only(
                left: AppSpacing.md,
                right: AppSpacing.md,
                top: AppSpacing.lg,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.lg,
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Generate Teacher Salary',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      AppSpacing.verticalMd,
                      AppDropdown<Teacher>(
                        label: 'Select Teacher',
                        value: selectedTeacher,
                        items: teachers
                            .map((t) => DropdownMenuItem(value: t, child: Text('${t.name} (${t.designation})')))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) setSheetState(() => selectedTeacher = val);
                        },
                      ),
                      AppSpacing.verticalSm,
                      AppDropdown<String>(
                        label: 'Salary Month',
                        value: selectedMonth,
                        items: months.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                        onChanged: (val) {
                          if (val != null) setSheetState(() => selectedMonth = val);
                        },
                      ),
                      AppSpacing.verticalSm,
                      TextFormField(
                        controller: basicController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Basic Salary (₹)'),
                        onChanged: (_) => setSheetState(() {}),
                        validator: (val) => (val == null || double.tryParse(val.trim()) == null)
                            ? 'Enter valid basic salary'
                            : null,
                      ),
                      AppSpacing.verticalSm,
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: allowanceController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'Allowances (₹)'),
                              onChanged: (_) => setSheetState(() {}),
                            ),
                          ),
                          AppSpacing.horizontalSm,
                          Expanded(
                            child: TextFormField(
                              controller: deductionController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'Deductions (₹)'),
                              onChanged: (_) => setSheetState(() {}),
                            ),
                          ),
                        ],
                      ),
                      AppSpacing.verticalSm,
                      AppDropdown<String>(
                        label: 'Payment Mode',
                        value: paymentMode,
                        items: const [
                          DropdownMenuItem(value: 'Bank Transfer', child: Text('Bank Transfer')),
                          DropdownMenuItem(value: 'UPI', child: Text('UPI')),
                          DropdownMenuItem(value: 'Cheque', child: Text('Cheque')),
                        ],
                        onChanged: (val) {
                          if (val != null) setSheetState(() => paymentMode = val);
                        },
                      ),
                      AppSpacing.verticalSm,
                      AppTextField(
                        label: 'Remarks (Optional)',
                        controller: remarksController,
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Generate Salary Slip (Optional)'),
                        subtitle: const Text('Admin can also generate slip later'),
                        value: generateSlip,
                        onChanged: (val) => setSheetState(() => generateSlip = val),
                      ),
                      AppSpacing.verticalSm,
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.08),
                          borderRadius: AppRadius.radiusMd,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Net Payable Salary', style: TextStyle(fontWeight: FontWeight.w600)),
                            Text(
                              '₹${net.toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      AppSpacing.verticalLg,
                      AppButton(
                        text: 'Create Salary Record',
                        onPressed: () async {
                          if (formKey.currentState!.validate()) {
                            final salary = TeacherSalary(
                              id: 'SAL${DateTime.now().millisecondsSinceEpoch}',
                              teacherId: selectedTeacher.id,
                              teacherName: selectedTeacher.name,
                              designation: selectedTeacher.designation,
                              month: selectedMonth,
                              basicSalary: basic,
                              allowances: allowance,
                              deductions: deduction,
                              status: 'Pending',
                              paymentMode: paymentMode,
                              slipGenerated: generateSlip,
                              remarks: remarksController.text.trim().isEmpty
                                  ? null
                                  : remarksController.text.trim(),
                            );
                            final created = await context.read<AdminWorkflowCubit>().createTeacherSalary(salary);
                            if (ctx.mounted) Navigator.pop(ctx);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    created
                                        ? 'Salary generated for ${selectedTeacher.name} ($selectedMonth)'
                                        : 'Duplicate blocked: ${selectedTeacher.name} already has a salary record for $selectedMonth.',
                                  ),
                                  backgroundColor: created ? AppColors.success : AppColors.warning,
                                ),
                              );
                            }
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showSalaryDetailsSheet(BuildContext context, TeacherSalary salary) {
    final txnController = TextEditingController(
      text: salary.transactionId ?? 'PAY${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}',
    );
    String mode = salary.paymentMode;
    bool generateSlipOnPay = salary.slipGenerated;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: AppSpacing.md,
                right: AppSpacing.md,
                top: AppSpacing.lg,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.lg,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                salary.teacherName,
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                '${salary.designation} • ${salary.month}',
                                style: const TextStyle(color: AppColors.textSecondaryLight),
                              ),
                            ],
                          ),
                        ),
                        AppStatusBadge(label: salary.status, status: salary.status),
                      ],
                    ),
                    AppSpacing.verticalMd,
                    const Divider(),
                    _buildBreakdownRow('Basic Salary', '₹${salary.basicSalary.toStringAsFixed(0)}'),
                    _buildBreakdownRow('Allowances (+)', '₹${salary.allowances.toStringAsFixed(0)}',
                        valueColor: AppColors.success),
                    _buildBreakdownRow('Deductions (-)', '₹${salary.deductions.toStringAsFixed(0)}',
                        valueColor: AppColors.error),
                    const Divider(),
                    _buildBreakdownRow('Net Salary', '₹${salary.netSalary.toStringAsFixed(0)}', isBold: true),
                    AppSpacing.verticalSm,
                    _buildBreakdownRow('Payment Mode', salary.paymentMode),
                    _buildBreakdownRow('Salary Slip', salary.slipGenerated ? 'Generated' : 'Not Generated',
                        valueColor: salary.slipGenerated ? AppColors.success : AppColors.warning),
                    if (salary.transactionId != null) _buildBreakdownRow('Transaction ID', salary.transactionId!),
                    if (salary.paidDate != null)
                      _buildBreakdownRow('Paid Date', DateFormat('dd MMM yyyy').format(salary.paidDate!)),
                    if (salary.remarks != null && salary.remarks!.isNotEmpty)
                      _buildBreakdownRow('Remarks', salary.remarks!),
                    if (salary.status == 'Pending') ...[
                      AppSpacing.verticalMd,
                      AppDropdown<String>(
                        label: 'Payment Mode',
                        value: mode,
                        items: const [
                          DropdownMenuItem(value: 'Bank Transfer', child: Text('Bank Transfer')),
                          DropdownMenuItem(value: 'UPI', child: Text('UPI')),
                          DropdownMenuItem(value: 'Cheque', child: Text('Cheque')),
                        ],
                        onChanged: (val) {
                          if (val != null) setSheetState(() => mode = val);
                        },
                      ),
                      AppSpacing.verticalSm,
                      AppTextField(
                        label: 'Transaction / Reference ID',
                        controller: txnController,
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Generate Salary Slip'),
                        value: generateSlipOnPay,
                        onChanged: (val) => setSheetState(() => generateSlipOnPay = val),
                      ),
                      AppSpacing.verticalSm,
                      AppButton(
                        text: 'Mark as Paid',
                        icon: Icons.check_circle,
                        onPressed: () async {
                          final updated = salary.copyWith(
                            status: 'Paid',
                            paymentMode: mode,
                            slipGenerated: generateSlipOnPay,
                            transactionId: txnController.text.trim(),
                            paidDate: DateTime.now(),
                          );
                          await context.read<AdminWorkflowCubit>().updateTeacherSalary(updated);
                          if (ctx.mounted) Navigator.pop(ctx);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Salary marked as Paid for ${salary.teacherName}'),
                                backgroundColor: AppColors.success,
                              ),
                            );
                          }
                        },
                      ),
                    ] else if (!salary.slipGenerated) ...[
                      AppSpacing.verticalMd,
                      AppButton(
                        text: 'Generate Salary Slip Now',
                        icon: Icons.receipt_long,
                        isOutlined: true,
                        onPressed: () async {
                          final updated = salary.copyWith(slipGenerated: true);
                          await context.read<AdminWorkflowCubit>().updateTeacherSalary(updated);
                          if (ctx.mounted) Navigator.pop(ctx);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Salary slip generated for ${salary.teacherName}'),
                                backgroundColor: AppColors.success,
                              ),
                            );
                          }
                        },
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildBreakdownRow(String label, String value, {bool isBold = false, Color? valueColor}) {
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
    final dirState = context.watch<DirectoryCubit>().state;
    final teachers = dirState is DirectoryLoaded ? dirState.teachers : <Teacher>[];

    return Scaffold(
      appBar: AppBar(title: const Text('Teacher Salary Management')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        onPressed: () => _showGenerateSalarySheet(context, teachers),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Generate Salary', style: TextStyle(color: Colors.white)),
      ),
      body: BlocBuilder<AdminWorkflowCubit, AdminWorkflowState>(
        builder: (context, state) {
          if (state is AdminWorkflowLoading || state is AdminWorkflowInitial) {
            return const AppLoading();
          }
          if (state is AdminWorkflowFailure) {
            return Center(child: Text('Error: ${state.message}'));
          }

          final loaded = state as AdminWorkflowLoaded;
          final allSalaries = loaded.salaries;
          _syncInitialUpcomingSelection(teachers, allSalaries);

          final totalPaid = allSalaries
              .where((s) => s.status == 'Paid')
              .fold(0.0, (sum, s) => sum + s.netSalary);
          final totalPending = allSalaries
              .where((s) => s.status == 'Pending')
              .fold(0.0, (sum, s) => sum + s.netSalary);

          final filtered = allSalaries.where((s) {
            final matchesStatus = _statusFilter == 'All' || s.status == _statusFilter;
            final q = _searchQuery.toLowerCase();
            final matchesQuery = q.isEmpty ||
                s.teacherName.toLowerCase().contains(q) ||
                s.month.toLowerCase().contains(q);
            return matchesStatus && matchesQuery;
          }).toList();

          return Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: AppStatCard(
                        title: 'Paid Payroll',
                        value: '₹${totalPaid.toStringAsFixed(0)}',
                        icon: Icons.payments,
                        color: AppColors.success,
                      ),
                    ),
                    AppSpacing.horizontalSm,
                    Expanded(
                      child: AppStatCard(
                        title: 'Pending Payroll',
                        value: '₹${totalPending.toStringAsFixed(0)}',
                        icon: Icons.pending_actions,
                        color: AppColors.warning,
                      ),
                    ),
                  ],
                ),
                AppSpacing.verticalSm,
                Card(
                  color: AppColors.primary.withValues(alpha: 0.06),
                  child: ListTile(
                    leading: const Icon(Icons.event_available, color: AppColors.primary),
                    title: Text(
                      'Upcoming Month: $_upcomingMonth',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      '${_selectedTeacherIdsForUpcoming.length} teacher(s) selected for upcoming payroll',
                    ),
                    trailing: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(96, 36),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      onPressed: () => _showUpcomingMonthSheet(context, teachers, allSalaries),
                      child: const Text('Manage'),
                    ),
                  ),
                ),
                AppSpacing.verticalSm,
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Search teacher or month...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(borderRadius: AppRadius.radiusMd),
                    isDense: true,
                  ),
                  onChanged: (val) => setState(() => _searchQuery = val),
                ),
                AppSpacing.verticalSm,
                Row(
                  children: ['All', 'Paid', 'Pending'].map((status) {
                    final selected = _statusFilter == status;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(status),
                        selected: selected,
                        onSelected: (_) => setState(() => _statusFilter = status),
                      ),
                    );
                  }).toList(),
                ),
                AppSpacing.verticalSm,
                Expanded(
                  child: filtered.isEmpty
                      ? const AppEmptyState(
                          title: 'No salary records',
                          message: 'Tap Generate Salary to add a payroll record.',
                        )
                      : ListView.builder(
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final salary = filtered[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                              child: ListTile(
                                onTap: () => _showSalaryDetailsSheet(context, salary),
                                leading: CircleAvatar(
                                  backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                                  child: const Icon(Icons.account_balance_wallet, color: AppColors.primary),
                                ),
                                title: Text(
                                  salary.teacherName,
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                subtitle: Text(
                                  '${salary.month} • ${salary.designation}${salary.slipGenerated ? " • Slip Ready" : ""}',
                                ),
                                trailing: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '₹${salary.netSalary.toStringAsFixed(0)}',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                    ),
                                    const SizedBox(height: 4),
                                    AppStatusBadge(label: salary.status, status: salary.status),
                                  ],
                                ),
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
