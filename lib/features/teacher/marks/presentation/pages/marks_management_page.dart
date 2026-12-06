import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/utils/teacher_access_helper.dart';
import '../../../../../core/widgets/app_widgets.dart';
import '../../../../../data/dummy/dummy_models.dart';
import '../../../bloc/teaching_cubit.dart';

class MarksManagementPage extends StatefulWidget {
  final bool isTeacher;
  final bool isAdmin;
  const MarksManagementPage(
      {Key? key, this.isTeacher = false, this.isAdmin = false})
      : super(key: key);

  @override
  State<MarksManagementPage> createState() => _MarksManagementPageState();
}

class _MarksManagementPageState extends State<MarksManagementPage> {
  String _selectedExamId = '';
  String _selectedSubject = '';
  final Map<String, TextEditingController> _controllers = {};
  bool _saving = false;

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _initControllers(List<Student> students, List<Mark> existing) {
    for (final s in students) {
      if (!_controllers.containsKey(s.id)) {
        final existing_ = existing
            .where((m) =>
                m.studentId == s.id &&
                m.examId == _selectedExamId &&
                m.subject == _selectedSubject)
            .firstOrNull;
        _controllers[s.id] =
            TextEditingController(text: existing_ != null ? '${existing_.marksObtained.toInt()}' : '');
      }
    }
  }

  String _grade(double pct) {
    if (pct >= 90) return 'A+';
    if (pct >= 80) return 'A';
    if (pct >= 70) return 'B+';
    if (pct >= 60) return 'B';
    if (pct >= 50) return 'C';
    if (pct >= 35) return 'D';
    return 'F';
  }

  Color _gradeColor(String grade) {
    switch (grade) {
      case 'A+':
      case 'A':
        return AppColors.success;
      case 'B+':
      case 'B':
        return AppColors.info;
      case 'C':
        return AppColors.warning;
      default:
        return AppColors.error;
    }
  }

  Future<void> _save(List<Student> students, TeachingLoaded data) async {
    final filtered = students.where((s) {
      final c = _controllers[s.id];
      return c != null && c.text.isNotEmpty;
    }).toList();

    if (filtered.isEmpty) return;

    setState(() => _saving = true);

    final marks = filtered.map((s) {
      final raw = double.tryParse(_controllers[s.id]!.text) ?? 0;
      return Mark(
        id: 'MRK_${s.id}_${_selectedExamId}_$_selectedSubject',
        studentId: s.id,
        examId: _selectedExamId,
        subject: _selectedSubject,
        marksObtained: raw.clamp(0, 100),
        maxMarks: 100,
      );
    }).toList();

    await context.read<TeachingCubit>().saveMarks(marks);

    if (mounted) {
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Saved marks for ${marks.length} students'),
          backgroundColor: AppColors.success,
        ),
      );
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

        final allowedNames = widget.isTeacher ? TeacherAccessHelper.assignedClassNames(context) : <String>{};
        final visibleExams = widget.isTeacher
            ? data.exams.where((e) => allowedNames.contains(e.className)).toList()
            : data.exams;

        // Auto-select defaults
        if ((_selectedExamId.isEmpty || !visibleExams.any((e) => e.id == _selectedExamId)) &&
            visibleExams.isNotEmpty) {
          _selectedExamId = visibleExams.first.id;
        }
        if (_selectedSubject.isEmpty && data.subjects.isNotEmpty) {
          _selectedSubject = data.subjects.first.name;
        }

        final selectedExam = visibleExams.where((e) => e.id == _selectedExamId).firstOrNull;
        final students = data.students.where((s) {
          final matchesExamClass = selectedExam == null || s.className == selectedExam.className;
          if (!matchesExamClass) return false;
          if (widget.isTeacher) {
            return TeacherAccessHelper.canAccessStudent(context, s);
          }
          return true;
        }).toList()
          ..sort((a, b) => a.rollNumber.compareTo(b.rollNumber));

        _initControllers(students, data.marks);

        // Compute live stats
        double totalPct = 0;
        int gradedCount = 0;
        for (final s in students) {
          final raw = double.tryParse(_controllers[s.id]?.text ?? '');
          if (raw != null) {
            totalPct += raw;
            gradedCount++;
          }
        }
        final avg = gradedCount > 0 ? (totalPct / gradedCount) : 0.0;

        return Scaffold(
          appBar: AppBar(title: const Text('Marks Entry Sheet')),
          body: Column(
            children: [
              // ── Selector bar ─────────────────────────────────────
              Container(
                color: Theme.of(context).colorScheme.surfaceVariant,
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                child: Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedExamId,
                        decoration: const InputDecoration(labelText: 'Exam'),
                        isExpanded: true,
                        items: visibleExams
                            .map((e) => DropdownMenuItem(
                                  value: e.id,
                                  child: Text(e.name,
                                      overflow: TextOverflow.ellipsis),
                                ))
                            .toList(),
                        onChanged: (v) {
                          setState(() {
                            _selectedExamId = v!;
                            _controllers.clear();
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedSubject,
                        decoration: const InputDecoration(labelText: 'Subject'),
                        isExpanded: true,
                        items: data.subjects
                            .map((s) => DropdownMenuItem(
                                  value: s.name,
                                  child: Text(s.name,
                                      overflow: TextOverflow.ellipsis),
                                ))
                            .toList(),
                        onChanged: (v) {
                          setState(() {
                            _selectedSubject = v!;
                            _controllers.clear();
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),

              // ── Summary strip ─────────────────────────────────────
              Container(
                color: Theme.of(context).colorScheme.surface,
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md, vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: _stripStat(
                          'Students', '${students.length}', AppColors.primary),
                    ),
                    Expanded(
                      child: _stripStat(
                          'Graded', '$gradedCount', AppColors.info),
                    ),
                    Expanded(
                      child: _stripStat(
                          'Class Avg', '${avg.toStringAsFixed(1)}%',
                          avg >= 60 ? AppColors.success : AppColors.error),
                    ),
                  ],
                ),
              ),

              // ── Student rows ──────────────────────────────────────
              Expanded(
                child: students.isEmpty
                    ? const Center(child: Text('No students found'))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm, vertical: 4),
                        itemCount: students.length,
                        itemBuilder: (ctx, i) {
                          final s = students[i];
                          final ctrl = _controllers[s.id];
                          final raw = double.tryParse(ctrl?.text ?? '');
                          final grade = raw != null ? _grade(raw) : '—';
                          final gradeColor = raw != null
                              ? _gradeColor(grade)
                              : Colors.grey;

                          return Card(
                            margin: const EdgeInsets.symmetric(
                                vertical: 4, horizontal: 8),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              child: Row(
                                children: [
                                  // Avatar
                                  AppAvatar(
                                    imageUrl: s.profileImage,
                                    name: s.name,
                                    radius: 18,
                                  ),
                                  const SizedBox(width: 10),

                                  // Name + roll
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(s.name,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 14)),
                                        Text('Roll: ${s.rollNumber}',
                                            style: const TextStyle(
                                                fontSize: 12,
                                                color: AppColors
                                                    .textSecondaryLight)),
                                      ],
                                    ),
                                  ),

                                  // Marks input
                                  SizedBox(
                                    width: 72,
                                    child: TextField(
                                      controller: ctrl,
                                      keyboardType: TextInputType.number,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16),
                                      decoration: InputDecoration(
                                        hintText: '—',
                                        suffixText: '/100',
                                        suffixStyle: const TextStyle(
                                            fontSize: 11,
                                            color: AppColors.textSecondaryLight),
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                                vertical: 8),
                                      ),
                                      onChanged: (_) => setState(() {}),
                                    ),
                                  ),

                                  const SizedBox(width: 10),

                                  // Grade badge
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      color: gradeColor.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(grade,
                                        style: TextStyle(
                                            color: gradeColor,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14)),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),

              // ── Save bar ──────────────────────────────────────────
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: AppButton(
                    text: _saving ? 'Saving...' : 'Save All Marks',
                    onPressed:
                        _saving ? null : () => _save(students, data),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _stripStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(value,
            style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold, color: color)),
        Text(label,
            style: const TextStyle(
                fontSize: 11, color: AppColors.textSecondaryLight)),
      ],
    );
  }
}
