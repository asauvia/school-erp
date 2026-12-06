import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/app_widgets.dart';
import '../../../../../data/dummy/dummy_models.dart';
import '../../../bloc/admin_workflow_cubit.dart';

class NoticeBoardPage extends StatefulWidget {
  final bool isTeacher;
  final bool isStaff;
  final bool isAdmin;
  const NoticeBoardPage({Key? key, this.isTeacher = false, this.isStaff = false, this.isAdmin = false}) : super(key: key);

  @override
  State<NoticeBoardPage> createState() => _NoticeBoardPageState();
}

class _NoticeBoardPageState extends State<NoticeBoardPage> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String _category = 'General';
  String _targetRole = 'all';

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _createNotice(BuildContext context) {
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
                Text('Broadcast Notice', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                AppSpacing.verticalMd,
                AppTextField(
                  label: 'Notice Title',
                  controller: _titleController,
                  validator: (val) => (val == null || val.isEmpty) ? 'Please enter a title' : null,
                ),
                AppSpacing.verticalSm,
                AppTextField(
                  label: 'Notice Announcement Details',
                  controller: _contentController,
                  validator: (val) => (val == null || val.isEmpty) ? 'Please enter details' : null,
                ),
                AppSpacing.verticalSm,
                AppDropdown<String>(
                  label: 'Category',
                  value: _category,
                  items: const [
                    DropdownMenuItem(value: 'General', child: Text('General')),
                    DropdownMenuItem(value: 'Holiday', child: Text('Holiday')),
                    DropdownMenuItem(value: 'Exam', child: Text('Exam')),
                    DropdownMenuItem(value: 'Event', child: Text('Event')),
                  ],
                  onChanged: (val) => setState(() => _category = val!),
                ),
                AppSpacing.verticalSm,
                AppDropdown<String>(
                  label: 'Target Audience',
                  value: _targetRole,
                  items: const [
                    DropdownMenuItem(value: 'all', child: Text('Everyone')),
                    DropdownMenuItem(value: 'teachers', child: Text('Teachers Only')),
                    DropdownMenuItem(value: 'staff', child: Text('Staff Only')),
                  ],
                  onChanged: (val) => setState(() => _targetRole = val!),
                ),
                AppSpacing.verticalLg,
                AppButton(
                  text: 'Publish Announcement',
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      final nt = Notice(
                        id: 'NT${DateTime.now().millisecondsSinceEpoch}',
                        title: _titleController.text.trim(),
                        content: _contentController.text.trim(),
                        category: _category,
                        targetRole: _targetRole,
                        date: DateTime.now(),
                      );
                      await context.read<AdminWorkflowCubit>().createNotice(nt);
                      if (context.mounted) {
                        Navigator.pop(ctx);
                        _titleController.clear();
                        _contentController.clear();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Notice broadcasted successfully!'), backgroundColor: AppColors.success),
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
      appBar: AppBar(title: const Text('Notices & Announcements')),
      floatingActionButton: (widget.isAdmin)
          ? FloatingActionButton(
              backgroundColor: AppColors.primary,
              onPressed: () => _createNotice(context),
              child: const Icon(Icons.campaign, color: Colors.white),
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

          return RefreshIndicator(
            onRefresh: () => context.read<AdminWorkflowCubit>().loadAll(),
            child: ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: loaded.notices.length,
              itemBuilder: (context, idx) {
                final nt = loaded.notices[idx];
                return Card(
                  child: ListTile(
                    title: Text(nt.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(nt.content),
                        const SizedBox(height: 8),
                        Text(
                          'Target: ${nt.targetRole.toUpperCase()} | Date: ${DateFormat('dd MMM yyyy, hh:mm a').format(nt.date)}',
                          style: const TextStyle(fontSize: 10, color: AppColors.textSecondaryLight),
                        ),
                      ],
                    ),
                    trailing: AppStatusBadge(label: nt.category, status: nt.category),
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
