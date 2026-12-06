import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../../app/router/route_names.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/utils/teacher_access_helper.dart';
import '../../../../../core/widgets/app_widgets.dart';
import '../../../../../core/widgets/app_confirmation_dialog.dart';
import '../../../../../data/dummy/dummy_models.dart';
import '../../../../../data/dummy/dummy_school_repository.dart';
import '../../../../../data/dummy/school_repository.dart';

class AdminStudentsPage extends StatefulWidget {
  final bool isTeacher;
  final bool isStaff;
  const AdminStudentsPage({Key? key, this.isTeacher = false, this.isStaff = false}) : super(key: key);

  @override
  State<AdminStudentsPage> createState() => _AdminStudentsPageState();
}

class _AdminStudentsPageState extends State<AdminStudentsPage> {
  final SchoolRepository _repo = DummySchoolRepository();
  bool _loading = true;
  List<Student> _allStudents = [];
  List<Student> _filteredStudents = [];
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadStudents();
  }

  Future<void> _loadStudents() async {
    final res = await _repo.getStudents();
    final scoped = widget.isTeacher
        ? res.where((s) => TeacherAccessHelper.canAccessStudent(context, s)).toList()
        : res;
    if (mounted) {
      setState(() {
        _allStudents = scoped;
        _filteredStudents = scoped;
        _loading = false;
      });
    }
  }

  void _onSearchChanged(String val) {
    setState(() {
      _searchQuery = val.trim().toLowerCase();
      _filteredStudents = _allStudents.where((st) {
        return st.name.toLowerCase().contains(_searchQuery) ||
            st.id.toLowerCase().contains(_searchQuery) ||
            st.className.toLowerCase().contains(_searchQuery);
      }).toList();
    });
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg))),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Filter Students', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                AppSpacing.verticalMd,
                ListTile(
                  title: const Text('Show Active Only'),
                  trailing: const Icon(Icons.check_box_outline_blank),
                  onTap: () {
                    setState(() {
                      _filteredStudents = _allStudents.where((element) => element.status == 'Active').toList();
                    });
                    Navigator.pop(ctx);
                  },
                ),
                ListTile(
                  title: const Text('Reset Filters'),
                  onTap: () {
                    setState(() {
                      _filteredStudents = _allStudents;
                    });
                    Navigator.pop(ctx);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _deleteStudent(String id, String name) async {
    showDialog(
      context: context,
      builder: (ctx) {
        return CustomConfirmationDialog(
          title: 'Delete Student',
          content: 'Are you sure you want to delete student $name ($id)?',
          onConfirm: () async {
            setState(() => _loading = true);
            await _repo.deleteStudent(id);
            await _loadStudents();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Student deleted successfully'), backgroundColor: AppColors.error),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Students Directory'),
        actions: [
          if (!widget.isTeacher && !widget.isStaff)
            IconButton(
              icon: const Icon(Icons.person_add),
              onPressed: () => context.push(RouteNames.adminStudentCreate).then((value) => _loadStudents()),
            ),
        ],
      ),
      body: _loading
          ? const AppLoading()
          : Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                children: [
                  AppSearchField(
                    hintText: 'Search by student name or ID...',
                    onChanged: _onSearchChanged,
                    onFilterTap: _showFilterSheet,
                  ),
                  AppSpacing.verticalMd,
                  Expanded(
                    child: _filteredStudents.isEmpty
                        ? const AppEmptyState(title: 'No Students Found', message: 'Try resetting filters or changing search query.')
                        : ListView.builder(
                            itemCount: _filteredStudents.length,
                            itemBuilder: (context, idx) {
                              final student = _filteredStudents[idx];
                              return Card(
                                margin: const EdgeInsets.only(bottom: 12),
                                child: ListTile(
                                  leading: AppAvatar(imageUrl: student.profileImage, name: student.name, radius: 20),
                                  title: Text(student.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  subtitle: Text('${student.className}-${student.section} | Roll: ${student.rollNumber}'),
                                  trailing: Wrap(
                                    spacing: 8,
                                    children: [
                                      AppStatusBadge(label: student.status, status: student.status),
                                      if (!widget.isTeacher && !widget.isStaff)
                                        IconButton(
                                          icon: const Icon(Icons.delete, color: AppColors.error),
                                          onPressed: () => _deleteStudent(student.id, student.name),
                                        ),
                                    ],
                                  ),
                                  onTap: () {
                                    context.push('/admin/students/${student.id}');
                                  },
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
    );
  }
}
