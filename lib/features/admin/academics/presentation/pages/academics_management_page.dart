import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/app_widgets.dart';
import '../../../../../data/dummy/dummy_models.dart';
import '../../../../../data/dummy/dummy_school_repository.dart';
import '../../../../../data/dummy/school_repository.dart';

class AcademicsManagementPage extends StatefulWidget {
  final bool isTeacher;
  const AcademicsManagementPage({Key? key, this.isTeacher = false}) : super(key: key);

  @override
  State<AcademicsManagementPage> createState() => _AcademicsManagementPageState();
}

class _AcademicsManagementPageState extends State<AcademicsManagementPage> with SingleTickerProviderStateMixin {
  final SchoolRepository _repo = DummySchoolRepository();
  bool _loading = true;
  List<ClassEntity> _classes = [];
  List<SubjectEntity> _subjects = [];
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadAcademics();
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

  @override
  Widget build(BuildContext context) {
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
      body: _loading
          ? const AppLoading()
          : TabBarView(
              controller: _tabController,
              children: [
                ListView.builder(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: _classes.length,
                  itemBuilder: (context, idx) {
                    final item = _classes[idx];
                    return Card(
                      child: ListTile(
                        title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('Sections: ${item.sections.join(", ")}'),
                        trailing: Text('${item.subjects.length} Subjects'),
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
                        title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('Code: ${item.code}'),
                      ),
                    );
                  },
                ),
              ],
            ),
    );
  }
}
