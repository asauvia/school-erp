import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/app_widgets.dart';
import '../../../../../data/dummy/dummy_models.dart';
import '../../../../../data/dummy/dummy_school_repository.dart';
import '../../../../../data/dummy/school_repository.dart';

class AdminTeachersPage extends StatefulWidget {
  const AdminTeachersPage({Key? key}) : super(key: key);

  @override
  State<AdminTeachersPage> createState() => _AdminTeachersPageState();
}

class _AdminTeachersPageState extends State<AdminTeachersPage> {
  final SchoolRepository _repo = DummySchoolRepository();
  bool _loading = true;
  List<Teacher> _teachers = [];

  @override
  void initState() {
    super.initState();
    _loadTeachers();
  }

  Future<void> _loadTeachers() async {
    final list = await _repo.getTeachers();
    if (mounted) {
      setState(() {
        _teachers = list;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Teachers Directory')),
      body: _loading
          ? const AppLoading()
          : ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: _teachers.length,
              itemBuilder: (context, idx) {
                final teacher = _teachers[idx];
                return Card(
                  child: ListTile(
                    leading: AppAvatar(imageUrl: teacher.profileImage, name: teacher.name, radius: 20),
                    title: Text(teacher.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${teacher.qualification} | ${teacher.experience} Exp'),
                    trailing: AppStatusBadge(label: teacher.status, status: teacher.status),
                  ),
                );
              },
            ),
    );
  }
}
