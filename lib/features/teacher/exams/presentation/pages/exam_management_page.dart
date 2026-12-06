import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/utils/teacher_access_helper.dart';
import '../../../../../core/widgets/app_widgets.dart';
import '../../../../../data/dummy/dummy_models.dart';
import '../../../bloc/teaching_cubit.dart';

const _examStatusColors = {
  'Upcoming': AppColors.info,
  'Ongoing': AppColors.warning,
  'Completed': AppColors.success,
};

class ExamManagementPage extends StatefulWidget {
  final bool isTeacher;
  final bool isAdmin;
  const ExamManagementPage(
      {Key? key, this.isTeacher = false, this.isAdmin = false})
      : super(key: key);

  @override
  State<ExamManagementPage> createState() => _ExamManagementPageState();
}

class _ExamManagementPageState extends State<ExamManagementPage> {
  String _filterStatus = 'All';

  List<Exam> _filtered(List<Exam> exams) {
    if (_filterStatus == 'All') return exams;
    return exams.where((e) => e.status == _filterStatus).toList();
  }

  void _showScheduleSheet(BuildContext context, TeachingLoaded data) {
    final nameCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final allowedNames = widget.isTeacher ? TeacherAccessHelper.assignedClassNames(context) : <String>{};
    final availableClasses = (widget.isTeacher && allowedNames.isNotEmpty)
        ? data.classes.where((c) => allowedNames.contains(c.name)).toList()
        : data.classes;
    String selClass = availableClasses.isNotEmpty ? availableClasses.first.name : '';
    List<String> selSubjects = [];
    DateTime examDate = DateTime.now().add(const Duration(days: 7));
    String selStatus = 'Upcoming';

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
                          color: AppColors.warning.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.edit_calendar,
                            color: AppColors.warning),
                      ),
                      const SizedBox(width: 12),
                      Text('Schedule Examination',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  AppSpacing.verticalMd,

                  // Exam name
                  TextFormField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Exam Name',
                      hintText: 'e.g. Mid-Term Examination',
                    ),
                    validator: (v) =>
                        (v == null || v.isEmpty) ? 'Required' : null,
                  ),
                  AppSpacing.verticalSm,

                  // Class + Status
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: selClass,
                          decoration: const InputDecoration(labelText: 'Class'),
                          items: availableClasses
                              .map((c) => DropdownMenuItem(
                                    value: c.name,
                                    child: Text(c.name,
                                        overflow: TextOverflow.ellipsis),
                                  ))
                              .toList(),
                          onChanged: (v) => setModal(() => selClass = v!),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: selStatus,
                          decoration: const InputDecoration(labelText: 'Status'),
                          items: const [
                            DropdownMenuItem(
                                value: 'Upcoming', child: Text('Upcoming')),
                            DropdownMenuItem(
                                value: 'Ongoing', child: Text('Ongoing')),
                            DropdownMenuItem(
                                value: 'Completed', child: Text('Completed')),
                          ],
                          onChanged: (v) => setModal(() => selStatus = v!),
                        ),
                      ),
                    ],
                  ),
                  AppSpacing.verticalSm,

                  // Subject selection
                  Text('Subjects',
                      style: Theme.of(context)
                          .textTheme
                          .labelLarge
                          ?.copyWith(color: AppColors.textSecondaryLight)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: data.subjects.map((sub) {
                      final selected = selSubjects.contains(sub.name);
                      return FilterChip(
                        label: Text(sub.name),
                        selected: selected,
                        onSelected: (v) => setModal(() {
                          if (v) {
                            selSubjects.add(sub.name);
                          } else {
                            selSubjects.remove(sub.name);
                          }
                        }),
                        selectedColor: AppColors.primary.withOpacity(0.2),
                      );
                    }).toList(),
                  ),
                  AppSpacing.verticalSm,

                  // Exam date
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: examDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (picked != null) setModal(() => examDate = picked);
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(labelText: 'Exam Date'),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(DateFormat('dd MMM yyyy').format(examDate)),
                          const Icon(Icons.calendar_today,
                              color: AppColors.primary, size: 18),
                        ],
                      ),
                    ),
                  ),
                  AppSpacing.verticalLg,

                  AppButton(
                    text: 'Schedule Exam',
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) return;
                      if (selSubjects.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content:
                                Text('Please select at least one subject'),
                            backgroundColor: AppColors.error,
                          ),
                        );
                        return;
                      }
                      final exam = Exam(
                        id: 'EX_${DateTime.now().millisecondsSinceEpoch}',
                        name: nameCtrl.text.trim(),
                        className: selClass,
                        subjects: selSubjects,
                        date: examDate,
                        status: selStatus,
                      );
                      Navigator.pop(ctx);
                      await context.read<TeachingCubit>().createExam(exam);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Exam scheduled successfully!'),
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
        final allowedNames = widget.isTeacher ? TeacherAccessHelper.assignedClassNames(context) : <String>{};
        final scopedExams = widget.isTeacher
            ? data.exams.where((e) => allowedNames.contains(e.className)).toList()
            : data.exams;
        final filtered = _filtered(scopedExams);

        // Upcoming countdown
        final upcoming = scopedExams
            .where((e) => e.status == 'Upcoming')
            .toList()
          ..sort((a, b) => a.date.compareTo(b.date));

        return Scaffold(
          appBar: AppBar(
            title: const Text('Examinations'),
            actions: [
              PopupMenuButton<String>(
                onSelected: (v) => setState(() => _filterStatus = v),
                itemBuilder: (_) => ['All', 'Upcoming', 'Ongoing', 'Completed']
                    .map((s) => PopupMenuItem(value: s, child: Text(s)))
                    .toList(),
                icon: const Icon(Icons.filter_list),
              ),
            ],
          ),
          floatingActionButton: (widget.isTeacher || widget.isAdmin)
              ? FloatingActionButton.extended(
                  onPressed: () => _showScheduleSheet(context, data),
                  icon: const Icon(Icons.add),
                  label: const Text('Schedule'),
                  backgroundColor: AppColors.warning,
                )
              : null,
          body: RefreshIndicator(
            onRefresh: () => context.read<TeachingCubit>().loadAll(),
            child: CustomScrollView(
              slivers: [
                // ── Next exam banner ──────────────────────────────────
                if (upcoming.isNotEmpty)
                  SliverToBoxAdapter(
                    child: _NextExamBanner(exam: upcoming.first),
                  ),

                // ── Status filter chips ───────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md, vertical: 8),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: ['All', 'Upcoming', 'Ongoing', 'Completed']
                            .map((s) => Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    label: Text(s),
                                    selected: _filterStatus == s,
                                    onSelected: (_) =>
                                        setState(() => _filterStatus = s),
                                    selectedColor:
                                        AppColors.primary.withOpacity(0.2),
                                  ),
                                ))
                            .toList(),
                      ),
                    ),
                  ),
                ),

                // ── Exam list ─────────────────────────────────────────
                filtered.isEmpty
                    ? const SliverFillRemaining(
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.event_busy,
                                  size: 64, color: Colors.grey),
                              SizedBox(height: 12),
                              Text('No exams in this category'),
                            ],
                          ),
                        ),
                      )
                    : SliverPadding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (ctx, i) {
                              final ex = filtered[i];
                              final color =
                                  _examStatusColors[ex.status] ?? AppColors.info;
                              final daysLeft =
                                  ex.date.difference(DateTime.now()).inDays;
                              return Card(
                                margin: const EdgeInsets.only(bottom: 10),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(12),
                                  onTap: () =>
                                      _showExamDetail(context, ex),
                                  child: Padding(
                                    padding: const EdgeInsets.all(AppSpacing.md),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(ex.name,
                                                  style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 15)),
                                            ),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                      vertical: 4),
                                              decoration: BoxDecoration(
                                                color: color.withOpacity(0.15),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Text(ex.status,
                                                  style: TextStyle(
                                                      color: color,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 12)),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Row(
                                          children: [
                                            const Icon(Icons.class_,
                                                size: 14,
                                                color: AppColors.textSecondaryLight),
                                            const SizedBox(width: 4),
                                            Text(ex.className,
                                                style: const TextStyle(
                                                    fontSize: 13,
                                                    color: AppColors
                                                        .textSecondaryLight)),
                                            const SizedBox(width: 16),
                                            const Icon(Icons.calendar_today,
                                                size: 14,
                                                color: AppColors.textSecondaryLight),
                                            const SizedBox(width: 4),
                                            Text(
                                                DateFormat('dd MMM yyyy')
                                                    .format(ex.date),
                                                style: const TextStyle(
                                                    fontSize: 13)),
                                          ],
                                        ),
                                        if (ex.status == 'Upcoming' &&
                                            daysLeft >= 0) ...[
                                          const SizedBox(height: 8),
                                          LinearProgressIndicator(
                                            value: 1 -
                                                (daysLeft / 30).clamp(0.0, 1.0),
                                            color: color,
                                            backgroundColor:
                                                color.withOpacity(0.15),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            daysLeft == 0
                                                ? 'Today!'
                                                : '$daysLeft days left',
                                            style: TextStyle(
                                                fontSize: 11, color: color),
                                          ),
                                        ],
                                        const SizedBox(height: 8),
                                        Wrap(
                                          spacing: 6,
                                          children: ex.subjects
                                              .map((s) => Chip(
                                                    label: Text(s,
                                                        style: const TextStyle(
                                                            fontSize: 11)),
                                                    materialTapTargetSize:
                                                        MaterialTapTargetSize
                                                            .shrinkWrap,
                                                    visualDensity:
                                                        VisualDensity.compact,
                                                  ))
                                              .toList(),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                            childCount: filtered.length,
                          ),
                        ),
                      ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showExamDetail(BuildContext context, Exam ex) {
    showModalBottomSheet(
      context: context,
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
            Text(ex.name,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('Class: ${ex.className}',
                style: const TextStyle(color: AppColors.textSecondaryLight)),
            const Divider(height: 24),
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 16),
                const SizedBox(width: 8),
                Text(DateFormat('EEEE, dd MMMM yyyy').format(ex.date),
                    style: const TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 16),
            const Text('Subjects included:',
                style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: ex.subjects
                  .map((s) => Chip(label: Text(s)))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _NextExamBanner extends StatelessWidget {
  final Exam exam;
  const _NextExamBanner({required this.exam});

  @override
  Widget build(BuildContext context) {
    final daysLeft = exam.date.difference(DateTime.now()).inDays;
    return Container(
      margin: const EdgeInsets.all(AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.warning, Color(0xFFFF8F00)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.notifications_active, color: Colors.white, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Next Exam',
                    style: TextStyle(
                        color: Colors.white70, fontWeight: FontWeight.w500)),
                Text(exam.name,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold)),
                Text(DateFormat('dd MMM yyyy').format(exam.date),
                    style: const TextStyle(color: Colors.white70)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.25),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text('$daysLeft',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold)),
                const Text('days',
                    style: TextStyle(color: Colors.white70, fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
