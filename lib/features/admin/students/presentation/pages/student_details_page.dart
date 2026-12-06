import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/app_widgets.dart';
import '../../../../../data/dummy/dummy_models.dart';
import '../../../../../data/dummy/dummy_school_repository.dart';
import '../../../../../data/dummy/school_repository.dart';

class StudentDetailsPage extends StatefulWidget {
  final String studentId;
  const StudentDetailsPage({Key? key, required this.studentId}) : super(key: key);

  @override
  State<StudentDetailsPage> createState() => _StudentDetailsPageState();
}

class _StudentDetailsPageState extends State<StudentDetailsPage> with SingleTickerProviderStateMixin {
  final SchoolRepository _repo = DummySchoolRepository();
  bool _loading = true;
  Student? _student;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadStudent();
  }

  Future<void> _loadStudent() async {
    final list = await _repo.getStudents();
    final found = list.firstWhere((e) => e.id == widget.studentId, orElse: () => list.first);
    if (mounted) {
      setState(() {
        _student = found;
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: AppLoading());
    final st = _student!;
    return Scaffold(
      appBar: AppBar(title: Text(st.name)),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            color: AppColors.primary.withOpacity(0.05),
            child: Row(
              children: [
                CircleAvatar(radius: 40, backgroundImage: NetworkImage(st.profileImage)),
                AppSpacing.horizontalMd,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(st.name, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                      Text('Roll No: ${st.rollNumber} | Adm: ${st.admissionNumber}', style: const TextStyle(color: AppColors.textSecondaryLight)),
                      AppSpacing.verticalSm,
                      Row(
                        children: [
                          AppStatusBadge(label: st.className, status: 'info'),
                          AppSpacing.horizontalSm,
                          AppStatusBadge(label: 'Sec ${st.section}', status: 'info'),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'Overview'),
              Tab(text: 'Academics'),
              Tab(text: 'Guardian'),
              Tab(text: 'Fees'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                ListView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  children: [
                    ListTile(title: const Text('Gender'), subtitle: Text(st.gender)),
                    ListTile(title: const Text('Date of Birth'), subtitle: Text(DateFormat('dd MMMM yyyy').format(st.dob))),
                    ListTile(title: const Text('Address'), subtitle: Text(st.address)),
                  ],
                ),
                ListView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  children: [
                    ListTile(title: const Text('Overall Attendance Rate'), subtitle: Text('${st.attendanceRate}%')),
                    ListTile(title: const Text('Enrolled Academic Session'), subtitle: const Text('2026-2027')),
                    ListTile(title: const Text('Evaluation Marks Status'), subtitle: const Text('Mid-Term (A Grade)')),
                  ],
                ),
                ListView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  children: [
                    ListTile(title: const Text('Parent/Guardian Name'), subtitle: Text(st.parentName)),
                    ListTile(title: const Text('Primary Contact'), subtitle: Text(st.parentPhone)),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.phone),
                      label: const Text('Call Parent'),
                      onPressed: () {},
                    ),
                  ],
                ),
                ListView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  children: const [
                    ListTile(title: Text('Quarter 1 Tuition Fee'), subtitle: Text('₹15,000 (Paid)')),
                    ListTile(title: Text('Quarter 2 Tuition Fee'), subtitle: Text('₹15,000 (Pending)')),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
