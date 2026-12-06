import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/utils/teacher_access_helper.dart';
import '../../../../../core/widgets/app_widgets.dart';
import '../../../../../data/dummy/dummy_models.dart';
import '../../../bloc/teaching_cubit.dart';

// Homework status tags
const _hwStatusColors = {
  'Active': AppColors.primary,
  'Completed': AppColors.success,
  'Overdue': AppColors.error,
};

class HomeworkManagementPage extends StatefulWidget {
  final bool isTeacher;
  final bool isAdmin;
  const HomeworkManagementPage(
      {Key? key, this.isTeacher = false, this.isAdmin = false})
      : super(key: key);

  @override
  State<HomeworkManagementPage> createState() => _HomeworkManagementPageState();
}

class _HomeworkManagementPageState extends State<HomeworkManagementPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  String _filterStatus = 'All';

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  List<Homework> _filtered(List<Homework> all) {
    if (_filterStatus == 'All') return all;
    return all.where((h) => h.status == _filterStatus).toList();
  }

  void _showCreateSheet(BuildContext context, TeachingLoaded data) {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final allowedNames = widget.isTeacher ? TeacherAccessHelper.assignedClassNames(context) : <String>{};
    final availableClasses = (widget.isTeacher && allowedNames.isNotEmpty)
        ? data.classes.where((c) => allowedNames.contains(c.name)).toList()
        : data.classes;
    String selClass = availableClasses.isNotEmpty ? availableClasses.first.name : '';
    final initialSections = widget.isTeacher
        ? TeacherAccessHelper.sectionsForClass(context, selClass)
        : const ['A', 'B', 'C'];
    String selSection = initialSections.isNotEmpty ? initialSections.first : 'A';
    String selSubject =
        data.subjects.isNotEmpty ? data.subjects.first.name : '';
    DateTime dueDate = DateTime.now().add(const Duration(days: 2));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
          ),
          padding: EdgeInsets.only(
            left: AppSpacing.md,
            right: AppSpacing.md,
            top: AppSpacing.lg,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.lg,
          ),
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.assignment_add,
                            color: AppColors.primary),
                      ),
                      const SizedBox(width: 12),
                      Text('Assign Homework',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  AppSpacing.verticalMd,

                  // Target class / section / subject row
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: selClass,
                          decoration:
                              const InputDecoration(labelText: 'Class'),
                          items: availableClasses
                              .map((c) => DropdownMenuItem(
                                    value: c.name,
                                    child: Text(c.name,
                                        overflow: TextOverflow.ellipsis),
                                  ))
                              .toList(),
                          onChanged: (v) {
                            final secs = widget.isTeacher
                                ? TeacherAccessHelper.sectionsForClass(context, v!)
                                : const ['A', 'B', 'C'];
                            setModal(() {
                              selClass = v!;
                              if (secs.isNotEmpty && !secs.contains(selSection)) {
                                selSection = secs.first;
                              }
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Builder(builder: (context) {
                          final secs = widget.isTeacher
                              ? TeacherAccessHelper.sectionsForClass(context, selClass)
                              : const ['A', 'B', 'C'];
                          final sectionList = secs.isNotEmpty ? secs : const ['A', 'B', 'C'];
                          final currentSec = sectionList.contains(selSection) ? selSection : sectionList.first;
                          return DropdownButtonFormField<String>(
                            value: currentSec,
                            decoration:
                                const InputDecoration(labelText: 'Section'),
                            items: sectionList
                                .map((s) => DropdownMenuItem(
                                      value: s,
                                      child: Text('Sec $s'),
                                    ))
                                .toList(),
                            onChanged: (v) => setModal(() => selSection = v!),
                          );
                        }),
                      ),
                    ],
                  ),
                  AppSpacing.verticalSm,
                  DropdownButtonFormField<String>(
                    value: selSubject,
                    decoration: const InputDecoration(labelText: 'Subject'),
                    items: data.subjects
                        .map((s) =>
                            DropdownMenuItem(value: s.name, child: Text(s.name)))
                        .toList(),
                    onChanged: (v) => setModal(() => selSubject = v!),
                  ),
                  AppSpacing.verticalSm,

                  // Title
                  TextFormField(
                    controller: titleCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Assignment Title'),
                    validator: (v) =>
                        (v == null || v.isEmpty) ? 'Required' : null,
                  ),
                  AppSpacing.verticalSm,

                  // Description
                  TextFormField(
                    controller: descCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Detailed Instructions'),
                    maxLines: 3,
                    validator: (v) =>
                        (v == null || v.isEmpty) ? 'Required' : null,
                  ),
                  AppSpacing.verticalSm,

                  // Due date row
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: dueDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 90)),
                      );
                      if (picked != null) setModal(() => dueDate = picked);
                    },
                    child: InputDecorator(
                      decoration:
                          const InputDecoration(labelText: 'Due Date'),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(DateFormat('dd MMM yyyy').format(dueDate)),
                          const Icon(Icons.calendar_today,
                              color: AppColors.primary, size: 18),
                        ],
                      ),
                    ),
                  ),
                  AppSpacing.verticalLg,

                  AppButton(
                    text: 'Publish Assignment',
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) return;
                      final hw = Homework(
                        id: 'HW_${DateTime.now().millisecondsSinceEpoch}',
                        title: titleCtrl.text.trim(),
                        description: descCtrl.text.trim(),
                        subject: selSubject,
                        className: selClass,
                        section: selSection,
                        dueDate: dueDate,
                        status: 'Active',
                      );
                      Navigator.pop(ctx);
                      await context.read<TeachingCubit>().createHomework(hw);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Homework published!'),
                            backgroundColor: AppColors.success,
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TeachingCubit, TeachingState>(
      builder: (context, state) {
        if (state is TeachingLoading || state is TeachingInitial) {
          return const Scaffold(body: AppLoading());
        }
        if (state is TeachingFailure) {
          return Scaffold(body: Center(child: Text(state.message)));
        }
        final data = state as TeachingLoaded;
        final scopedHomeworks = widget.isTeacher
            ? data.homeworks
                .where((h) => TeacherAccessHelper.canAccessClassSection(context, h.className, h.section))
                .toList()
            : data.homeworks;
        final filtered = _filtered(scopedHomeworks);

        // Stats
        final active = scopedHomeworks.where((h) => h.status == 'Active').length;
        final completed =
            scopedHomeworks.where((h) => h.status == 'Completed').length;
        final overdue =
            scopedHomeworks.where((h) => h.status == 'Overdue').length;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Homework Assignments'),
            bottom: TabBar(
              controller: _tabs,
              tabs: const [
                Tab(text: 'All'),
                Tab(text: 'Active'),
                Tab(text: 'Overdue'),
              ],
              onTap: (i) => setState(() {
                _filterStatus = ['All', 'Active', 'Overdue'][i];
              }),
            ),
          ),
          floatingActionButton: widget.isTeacher
              ? FloatingActionButton.extended(
                  onPressed: () => _showCreateSheet(context, data),
                  icon: const Icon(Icons.add),
                  label: const Text('Assign'),
                  backgroundColor: AppColors.primary,
                )
              : null,
          body: Column(
            children: [
              // Summary row
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    _stat('Active', active, AppColors.primary),
                    _stat('Done', completed, AppColors.success),
                    _stat('Overdue', overdue, AppColors.error),
                  ],
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.assignment_outlined,
                                size: 64, color: Colors.grey),
                            SizedBox(height: 12),
                            Text('No homework in this category'),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md),
                        itemCount: filtered.length,
                        itemBuilder: (ctx, i) {
                          final hw = filtered[i];
                          final color = _hwStatusColors[hw.status] ??
                              AppColors.primary;
                          final isOverdue = hw.dueDate.isBefore(DateTime.now()) &&
                              hw.status == 'Active';
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              leading: Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: color.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(Icons.assignment,
                                    color: color, size: 22),
                              ),
                              title: Text(hw.title,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                      '${hw.subject} • ${hw.className}-${hw.section}'),
                                  Row(
                                    children: [
                                      Icon(
                                        isOverdue
                                            ? Icons.warning_amber_rounded
                                            : Icons.schedule,
                                        size: 12,
                                        color: isOverdue
                                            ? AppColors.error
                                            : Colors.grey,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Due: ${DateFormat('dd MMM').format(hw.dueDate)}',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: isOverdue
                                              ? AppColors.error
                                              : Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: color.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(hw.status,
                                    style: TextStyle(
                                        color: color,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12)),
                              ),
                              onTap: () =>
                                  _showDetailSheet(context, hw, data),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showDetailSheet(
      BuildContext context, Homework hw, TeachingLoaded data) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius:
              const BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
        ),
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(hw.title,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('${hw.subject} • ${hw.className}-${hw.section}',
                style: const TextStyle(color: AppColors.textSecondaryLight)),
            const Divider(height: 24),
            Text(hw.description),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.schedule, size: 16, color: AppColors.warning),
                const SizedBox(width: 6),
                Text('Due: ${DateFormat('EEEE, dd MMM yyyy').format(hw.dueDate)}',
                    style: const TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 24),
            if (widget.isTeacher)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        Navigator.pop(ctx);
                        final updated = hw.copyWith(status: 'Completed');
                        await context
                            .read<TeachingCubit>()
                            .updateHomework(updated);
                      },
                      child: const Text('Mark Completed'),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _stat(String label, int value, Color color) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text('$value',
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: color)),
            Text(label,
                style: TextStyle(fontSize: 12, color: color)),
          ],
        ),
      ),
    );
  }
}
