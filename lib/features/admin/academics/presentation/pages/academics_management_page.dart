import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/utils/teacher_access_helper.dart';
import '../../../../../core/widgets/app_widgets.dart';
import '../../../../../data/dummy/dummy_models.dart';
import '../../../../../data/dummy/dummy_school_repository.dart';
import '../../../../../data/dummy/school_repository.dart';
import '../../../../auth/presentation/bloc/auth_cubit.dart';

class AcademicsManagementPage extends StatefulWidget {
  final bool isTeacher;
  const AcademicsManagementPage({super.key, this.isTeacher = false});

  @override
  State<AcademicsManagementPage> createState() => _AcademicsManagementPageState();
}

class _AcademicsManagementPageState extends State<AcademicsManagementPage>
    with SingleTickerProviderStateMixin {
  final SchoolRepository _repo = DummySchoolRepository();
  bool _loading = true;
  List<ClassEntity> _classes = [];
  List<SubjectEntity> _subjects = [];
  late TabController _tabController;

  bool get _canEdit {
    if (widget.isTeacher) return false;
    final authState = context.read<AuthCubit>().state;
    if (authState is AuthAuthenticated) {
      return authState.user.role == 'admin' || authState.user.role == 'principal';
    }
    return false;
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
    _loadAcademics();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadAcademics() async {
    final cl = await _repo.getClasses();
    final sb = await _repo.getSubjects();
    if (mounted) {
      setState(() {
        _classes = cl;
        _subjects = sb;
        _loading = false;
      });
    }
  }

  void _showClassEditor({ClassEntity? existing}) {
    if (!_canEdit) return;
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final sectionsCtrl = TextEditingController(
      text: existing != null ? existing.sections.join(', ') : 'A, B, C',
    );
    final selectedSubjects = Set<String>.from(existing?.subjects ?? []);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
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
                    existing == null ? 'Add New Class' : 'Edit ${existing.name}',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  AppSpacing.verticalMd,
                  AppTextField(
                    label: 'Class Name',
                    hint: 'e.g. Class 12',
                    controller: nameCtrl,
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Enter class name' : null,
                  ),
                  AppSpacing.verticalSm,
                  AppTextField(
                    label: 'Sections (comma separated)',
                    hint: 'e.g. A, B, C',
                    controller: sectionsCtrl,
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Enter at least one section' : null,
                  ),
                  AppSpacing.verticalMd,
                  const Text('Assign Subjects', style: TextStyle(fontWeight: FontWeight.w600)),
                  AppSpacing.verticalXs,
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: _subjects.map((sub) {
                      final isSelected = selectedSubjects.contains(sub.name);
                      return FilterChip(
                        label: Text(sub.name),
                        selected: isSelected,
                        onSelected: (val) {
                          setSheetState(() {
                            if (val) {
                              selectedSubjects.add(sub.name);
                            } else {
                              selectedSubjects.remove(sub.name);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  AppSpacing.verticalLg,
                  AppButton(
                    text: existing == null ? 'Create Class' : 'Save Changes',
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) return;
                      final sections = sectionsCtrl.text
                          .split(',')
                          .map((s) => s.trim())
                          .where((s) => s.isNotEmpty)
                          .toList();
                      final entity = ClassEntity(
                        id: existing?.id ?? 'CLS${DateTime.now().millisecondsSinceEpoch}',
                        name: nameCtrl.text.trim(),
                        sections: sections,
                        subjects: selectedSubjects.toList(),
                      );
                      if (existing == null) {
                        await _repo.createClass(entity);
                      } else {
                        await _repo.updateClass(entity);
                      }
                      await _loadAcademics();
                      if (ctx.mounted) Navigator.pop(ctx);
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(existing == null
                                ? 'Class added successfully'
                                : 'Class updated successfully'),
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

  void _showSubjectEditor({SubjectEntity? existing}) {
    if (!_canEdit) return;
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final codeCtrl = TextEditingController(text: existing?.code ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: AppSpacing.md,
          right: AppSpacing.md,
          top: AppSpacing.lg,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.lg,
        ),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                existing == null ? 'Add New Subject' : 'Edit Subject',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              AppSpacing.verticalMd,
              AppTextField(
                label: 'Subject Name',
                hint: 'e.g. Economics',
                controller: nameCtrl,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter subject name' : null,
              ),
              AppSpacing.verticalSm,
              AppTextField(
                label: 'Subject Code',
                hint: 'e.g. ECO101',
                controller: codeCtrl,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter subject code' : null,
              ),
              AppSpacing.verticalLg,
              AppButton(
                text: existing == null ? 'Create Subject' : 'Save Changes',
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  final entity = SubjectEntity(
                    id: existing?.id ?? 'SUB${DateTime.now().millisecondsSinceEpoch}',
                    name: nameCtrl.text.trim(),
                    code: codeCtrl.text.trim().toUpperCase(),
                  );
                  if (existing == null) {
                    await _repo.createSubject(entity);
                  } else {
                    await _repo.updateSubject(entity);
                  }
                  await _loadAcademics();
                  if (ctx.mounted) Navigator.pop(ctx);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(existing == null
                            ? 'Subject added successfully'
                            : 'Subject updated successfully'),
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final allowedClassNames = widget.isTeacher
        ? TeacherAccessHelper.assignedClassNames(context)
        : <String>{};
    final visibleClasses = widget.isTeacher
        ? _classes.where((c) => allowedClassNames.contains(c.name)).toList()
        : _classes;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Academics Division'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Classes & Sections'),
            Tab(text: 'School Subjects'),
          ],
        ),
      ),
      floatingActionButton: _canEdit
          ? FloatingActionButton.extended(
              backgroundColor: AppColors.primary,
              onPressed: () {
                if (_tabController.index == 0) {
                  _showClassEditor();
                } else {
                  _showSubjectEditor();
                }
              },
              icon: const Icon(Icons.add, color: Colors.white),
              label: Text(
                _tabController.index == 0 ? 'Add Class' : 'Add Subject',
                style: const TextStyle(color: Colors.white),
              ),
            )
          : null,
      body: _loading
          ? const AppLoading()
          : TabBarView(
              controller: _tabController,
              children: [
                visibleClasses.isEmpty
                    ? const AppEmptyState(
                        title: 'No classes assigned',
                        message: 'Only classes assigned to you are visible here.',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        itemCount: visibleClasses.length,
                        itemBuilder: (context, idx) {
                          final item = visibleClasses[idx];
                          return Card(
                            child: ListTile(
                              title: Text(item.name,
                                  style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text(
                                'Sections: ${item.sections.join(", ")} • ${item.subjects.length} Subjects',
                              ),
                              trailing: _canEdit
                                  ? IconButton(
                                      tooltip: 'Edit Class',
                                      icon: const Icon(Icons.edit, color: AppColors.primary),
                                      onPressed: () => _showClassEditor(existing: item),
                                    )
                                  : Text('${item.subjects.length} Subjects'),
                            ),
                          );
                        },
                      ),
                ListView.builder(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: _subjects.length,
                  itemBuilder: (context, idx) {
                    final item = _subjects[idx];
                    return Card(
                      child: ListTile(
                        leading: const CircleAvatar(child: Icon(Icons.book)),
                        title: Text(item.name,
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('Code: ${item.code}'),
                        trailing: _canEdit
                            ? IconButton(
                                tooltip: 'Edit Subject',
                                icon: const Icon(Icons.edit, color: AppColors.primary),
                                onPressed: () => _showSubjectEditor(existing: item),
                              )
                            : null,
                      ),
                    );
                  },
                ),
              ],
            ),
    );
  }
}
