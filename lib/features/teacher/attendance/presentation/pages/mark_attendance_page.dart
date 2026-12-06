import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/utils/teacher_access_helper.dart';
import '../../../../../core/widgets/app_widgets.dart';
import '../../../../../data/dummy/dummy_models.dart';
import '../../../bloc/teaching_cubit.dart';

// Status config
const _statusColors = {
  'P': AppColors.success,
  'A': AppColors.error,
  'L': AppColors.warning,
  'E': AppColors.info,
};
const _statusLabels = {
  'P': 'Present',
  'A': 'Absent',
  'L': 'Leave',
  'E': 'Excused',
};

class MarkAttendancePage extends StatefulWidget {
  const MarkAttendancePage({Key? key}) : super(key: key);

  @override
  State<MarkAttendancePage> createState() => _MarkAttendancePageState();
}

class _MarkAttendancePageState extends State<MarkAttendancePage> {
  // Filters
  String _selectedClass = 'Class 8';
  String _selectedSection = 'A';
  DateTime _date = DateTime.now();

  // Per-student status map
  final Map<String, String> _status = {};

  // Derived filtered list
  List<Student> _filtered = [];

  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _syncFilter();
  }

  void _syncFilter() {
    final loaded = context.read<TeachingCubit>().state;
    if (loaded is TeachingLoaded) {
      final allowedClasses = TeacherAccessHelper.assignedClassNames(context);
      if (allowedClasses.isNotEmpty && !allowedClasses.contains(_selectedClass)) {
        _selectedClass = allowedClasses.first;
      }
      final allowedSections = TeacherAccessHelper.sectionsForClass(context, _selectedClass);
      if (allowedSections.isNotEmpty && !allowedSections.contains(_selectedSection)) {
        _selectedSection = allowedSections.first;
      }
      _applyFilter(loaded.students);
    }
  }

  void _applyFilter(List<Student> all) {
    final list = all
        .where((s) => s.className == _selectedClass && s.section == _selectedSection)
        .toList();
    setState(() {
      _filtered = list;
      for (final s in list) {
        _status.putIfAbsent(s.id, () => 'P');
      }
    });
  }

  void _markAll(String status) {
    setState(() {
      for (final s in _filtered) {
        _status[s.id] = status;
      }
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _submit() async {
    setState(() => _submitting = true);
    final records = _filtered
        .map((s) => Attendance(
              id: 'ATT_${s.id}_${_date.millisecondsSinceEpoch}',
              studentId: s.id,
              date: _date,
              status: _status[s.id] ?? 'P',
            ))
        .toList();

    await context.read<TeachingCubit>().submitAttendance(records);

    if (mounted) {
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Attendance saved for ${records.length} students'),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.pop(context);
    }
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

        // Sync filter when state changes
        if (_filtered.isEmpty) {
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => _applyFilter(data.students),
          );
        }

        // Stats
        final present = _status.values.where((v) => v == 'P').length;
        final absent = _status.values.where((v) => v == 'A').length;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Mark Attendance'),
            actions: [
              IconButton(
                icon: const Icon(Icons.calendar_today),
                onPressed: _pickDate,
                tooltip: 'Pick date',
              ),
            ],
          ),
          body: Column(
            children: [
              // ── Filters ──────────────────────────────────────────
              Container(
                color: Theme.of(context).colorScheme.surfaceVariant,
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                child: Row(
                  children: [
                    Expanded(
                      child: Builder(builder: (context) {
                        final allowedNames = TeacherAccessHelper.assignedClassNames(context);
                        final availableClasses = allowedNames.isNotEmpty
                            ? data.classes.where((c) => allowedNames.contains(c.name)).toList()
                            : data.classes;
                        final currentClass = availableClasses.any((c) => c.name == _selectedClass)
                            ? _selectedClass
                            : (availableClasses.isNotEmpty ? availableClasses.first.name : _selectedClass);
                        return DropdownButtonFormField<String>(
                          value: currentClass,
                          decoration: const InputDecoration(labelText: 'Class'),
                          items: availableClasses
                              .map((c) => DropdownMenuItem(
                                    value: c.name,
                                    child: Text(c.name),
                                  ))
                              .toList(),
                          onChanged: (v) {
                            final secs = TeacherAccessHelper.sectionsForClass(context, v!);
                            setState(() {
                              _selectedClass = v;
                              if (secs.isNotEmpty && !secs.contains(_selectedSection)) {
                                _selectedSection = secs.first;
                              }
                            });
                            _applyFilter(data.students);
                          },
                        );
                      }),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Builder(builder: (context) {
                        final allowedSections = TeacherAccessHelper.sectionsForClass(context, _selectedClass);
                        final sections = allowedSections.isNotEmpty ? allowedSections : const ['A', 'B', 'C'];
                        final currentSection = sections.contains(_selectedSection) ? _selectedSection : sections.first;
                        return DropdownButtonFormField<String>(
                          value: currentSection,
                          decoration: const InputDecoration(labelText: 'Section'),
                          items: sections
                              .map((sec) => DropdownMenuItem(value: sec, child: Text('Section $sec')))
                              .toList(),
                          onChanged: (v) {
                            setState(() => _selectedSection = v!);
                            _applyFilter(data.students);
                          },
                        );
                      }),
                    ),
                  ],
                ),
              ),

              // ── Date + Summary bar ────────────────────────────────
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md, vertical: 8),
                color: Theme.of(context).colorScheme.surface,
                child: Row(
                  children: [
                    const Icon(Icons.event, size: 16, color: AppColors.primary),
                    const SizedBox(width: 6),
                    Text(DateFormat('EEEE, dd MMMM yyyy').format(_date),
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    const Spacer(),
                    _chip('P $present', AppColors.success),
                    const SizedBox(width: 6),
                    _chip('A $absent', AppColors.error),
                    const SizedBox(width: 6),
                    _chip(
                        'L ${_status.values.where((v) => v == 'L').length}',
                        AppColors.warning),
                  ],
                ),
              ),

              // ── Quick actions ─────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md, vertical: 4),
                child: Row(
                  children: [
                    TextButton.icon(
                      onPressed: () => _markAll('P'),
                      icon: const Icon(Icons.check_circle_outline,
                          color: AppColors.success),
                      label: const Text('All Present'),
                    ),
                    TextButton.icon(
                      onPressed: () => _markAll('A'),
                      icon:
                          const Icon(Icons.cancel_outlined, color: AppColors.error),
                      label: const Text('All Absent'),
                    ),
                  ],
                ),
              ),

              // ── Student list ──────────────────────────────────────
              Expanded(
                child: _filtered.isEmpty
                    ? const Center(
                        child: Text('No students found for this class/section'))
                    : ListView.builder(
                        padding:
                            const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                        itemCount: _filtered.length,
                        itemBuilder: (ctx, i) {
                          final s = _filtered[i];
                          final cur = _status[s.id] ?? 'P';
                          return Card(
                            margin: const EdgeInsets.symmetric(
                                vertical: 5, horizontal: 8),
                            child: ListTile(
                              leading: AppAvatar(
                                imageUrl: s.profileImage,
                                name: s.name,
                                radius: 20,
                              ),
                              title: Text(s.name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)),
                              subtitle: Text('Roll: ${s.rollNumber}'),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: ['P', 'A', 'L', 'E'].map((code) {
                                  final selected = cur == code;
                                  final color = _statusColors[code]!;
                                  return Padding(
                                    padding:
                                        const EdgeInsets.symmetric(horizontal: 2),
                                    child: GestureDetector(
                                      onTap: () =>
                                          setState(() => _status[s.id] = code),
                                      child: AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 180),
                                        width: 32,
                                        height: 32,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: selected
                                              ? color
                                              : color.withOpacity(0.12),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          code,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: selected
                                                ? Colors.white
                                                : color,
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          );
                        },
                      ),
              ),

              // ── Submit ─────────────────────────────────────────────
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: AppButton(
                    text: _submitting
                        ? 'Saving...'
                        : 'Submit Attendance (${_filtered.length} students)',
                    onPressed: _submitting ? null : _submit,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _chip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(12)),
      child: Text(label,
          style: TextStyle(
              color: color, fontWeight: FontWeight.bold, fontSize: 12)),
    );
  }
}
