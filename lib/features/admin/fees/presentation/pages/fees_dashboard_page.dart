import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/app_widgets.dart';
import '../../../../../data/dummy/dummy_models.dart';
import '../../../bloc/admin_workflow_cubit.dart';

class FeesDashboardPage extends StatefulWidget {
  final bool isAdmin;
  final bool isStaff;
  const FeesDashboardPage({Key? key, this.isAdmin = false, this.isStaff = false}) : super(key: key);

  @override
  State<FeesDashboardPage> createState() => _FeesDashboardPageState();
}

class _FeesDashboardPageState extends State<FeesDashboardPage> {
  final _amountController = TextEditingController();
  final _txnController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String _feeType = 'Tution Fee';
  String _paymentMode = 'UPI';

  @override
  void dispose() {
    _amountController.dispose();
    _txnController.dispose();
    super.dispose();
  }

  void _recordPayment(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg))),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: AppSpacing.md,
            right: AppSpacing.md,
            top: AppSpacing.lg,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.lg,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Record Payment Collection', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                AppSpacing.verticalMd,
                AppDropdown<String>(
                  label: 'Fee Type',
                  value: _feeType,
                  items: const [
                    DropdownMenuItem(value: 'Tution Fee', child: Text('Tution Fee')),
                    DropdownMenuItem(value: 'Exam Fee', child: Text('Exam Fee')),
                    DropdownMenuItem(value: 'Transport Fee', child: Text('Transport Fee')),
                  ],
                  onChanged: (val) => setState(() => _feeType = val!),
                ),
                AppSpacing.verticalSm,
                AppTextField(
                  label: 'Payment Amount (₹)',
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  validator: (val) => (val == null || val.isEmpty) ? 'Please enter amount' : null,
                ),
                AppSpacing.verticalSm,
                AppDropdown<String>(
                  label: 'Payment Mode',
                  value: _paymentMode,
                  items: const [
                    DropdownMenuItem(value: 'UPI', child: Text('UPI')),
                    DropdownMenuItem(value: 'Cash', child: Text('Cash')),
                    DropdownMenuItem(value: 'Card', child: Text('Card')),
                  ],
                  onChanged: (val) => setState(() => _paymentMode = val!),
                ),
                AppSpacing.verticalSm,
                AppTextField(
                  label: 'Transaction ID / Receipt No',
                  controller: _txnController,
                  validator: (val) => (val == null || val.isEmpty) ? 'Please enter transaction ID' : null,
                ),
                AppSpacing.verticalLg,
                AppButton(
                  text: 'Save Payment & Print Receipt',
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      final f = Fee(
                        id: 'FEE${DateTime.now().millisecondsSinceEpoch}',
                        studentId: 'STU1021',
                        type: _feeType,
                        amount: double.tryParse(_amountController.text.trim()) ?? 0.0,
                        paymentMode: _paymentMode,
                        transactionId: _txnController.text.trim(),
                        date: DateTime.now(),
                        status: 'Paid',
                      );
                      await context.read<AdminWorkflowCubit>().recordPayment(f);
                      if (context.mounted) {
                        Navigator.pop(ctx);
                        _amountController.clear();
                        _txnController.clear();
                        showDialog(
                          context: context,
                          builder: (diagCtx) => AlertDialog(
                            title: const Text('Receipt Generated'),
                            content: Text('Payment recorded successfully.\nReceipt ID: ${f.transactionId}\nAmount: ₹${f.amount}'),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(diagCtx), child: const Text('Close')),
                            ],
                          ),
                        );
                      }
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Fees Administration')),
      floatingActionButton: (widget.isStaff || widget.isAdmin)
          ? FloatingActionButton(
              backgroundColor: AppColors.primary,
              onPressed: () => _recordPayment(context),
              child: const Icon(Icons.add_card, color: Colors.white),
            )
          : null,
      body: BlocBuilder<AdminWorkflowCubit, AdminWorkflowState>(
        builder: (context, state) {
          if (state is AdminWorkflowLoading || state is AdminWorkflowInitial) {
            return const AppLoading();
          }
          if (state is AdminWorkflowFailure) {
            return Center(child: Text('Error: ${state.message}'));
          }
          final loaded = state as AdminWorkflowLoaded;
          final totalCollected = loaded.fees.where((f) => f.status == 'Paid').fold(0.0, (sum, item) => sum + item.amount);

          return Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              children: [
                AppStatCard(
                  title: 'Collected this session',
                  value: '₹${totalCollected.toStringAsFixed(0)}',
                  icon: Icons.verified,
                  color: AppColors.success,
                ),
                AppSpacing.verticalMd,
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () => context.read<AdminWorkflowCubit>().loadAll(),
                    child: ListView.builder(
                      itemCount: loaded.fees.length,
                      itemBuilder: (context, idx) {
                        final fee = loaded.fees[idx];
                        return Card(
                          child: ListTile(
                            leading: const CircleAvatar(child: Icon(Icons.payment)),
                            title: Text('Txn ID: ${fee.transactionId}', style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('${fee.type} | Mode: ${fee.paymentMode}\nDate: ${DateFormat('dd MMM yyyy').format(fee.date)}'),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('₹${fee.amount.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                const SizedBox(height: 4),
                                AppStatusBadge(label: fee.status, status: fee.status),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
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
