import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../app/router/route_names.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/app_widgets.dart';
import '../core/widgets/app_confirmation_dialog.dart';
import '../data/dummy/dummy_models.dart';
import '../data/dummy/dummy_school_repository.dart';
import '../data/dummy/school_repository.dart';
import 'auth/presentation/bloc/auth_cubit.dart';

// Dev role selector sheet helper
void showDevRoleSwitcher(BuildContext context) {
  if (!kDebugMode) return;
  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
    ),
    builder: (ctx) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Developer Demo Mode 🛠️',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              AppSpacing.verticalSm,
              Text(
                'Instantly switch active role to test dashboards.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondaryLight),
              ),
              AppSpacing.verticalMd,
              ListTile(
                leading: const Icon(Icons.admin_panel_settings, color: AppColors.primary),
                title: const Text('Switch to Admin'),
                onTap: () {
                  Navigator.pop(ctx);
                  context.read<AuthCubit>().switchRole('admin');
                },
              ),
              ListTile(
                leading: const Icon(Icons.menu_book, color: AppColors.secondary),
                title: const Text('Switch to Teacher'),
                onTap: () {
                  Navigator.pop(ctx);
                  context.read<AuthCubit>().switchRole('teacher');
                },
              ),
              ListTile(
                leading: const Icon(Icons.engineering, color: AppColors.accent),
                title: const Text('Switch to Staff'),
                onTap: () {
                  Navigator.pop(ctx);
                  context.read<AuthCubit>().switchRole('staff');
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}

// ----------------------------------------------------
// Navigation Shells (For admin, teacher, staff)
// ----------------------------------------------------
class AdminNavigationShell extends StatelessWidget {
  final Widget child;
  const AdminNavigationShell({Key? key, required this.child}) : super(key: key);

  int _getSelectedIndex(String location) {
    if (location.startsWith(RouteNames.adminStudents)) return 1;
    if (location.startsWith(RouteNames.adminTeachers) ||
        location.startsWith(RouteNames.adminStaff) ||
        location.startsWith(RouteNames.adminAcademics)) return 2;
    if (location.startsWith(RouteNames.adminNotifications)) return 3;
    if (location.startsWith('/profile') || location.endsWith('/profile')) return 4;
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go(RouteNames.adminDashboard);
        break;
      case 1:
        context.go(RouteNames.adminStudents);
        break;
      case 2:
        // Operations sheet
        _showOperationsSheet(context);
        break;
      case 3:
        context.go(RouteNames.adminNotifications);
        break;
      case 4:
        _showProfileSheet(context);
        break;
    }
  }

  void _showOperationsSheet(BuildContext context) {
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
                Text('Admin Modules', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                AppSpacing.verticalMd,
                GridView.count(
                  shrinkWrap: true,
                  crossAxisCount: 3,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  children: [
                    _buildOpIcon(context, Icons.people, 'Teachers', () {
                      Navigator.pop(ctx);
                      context.go(RouteNames.adminTeachers);
                    }),
                    _buildOpIcon(context, Icons.badge, 'Staff', () {
                      Navigator.pop(ctx);
                      context.go(RouteNames.adminStaff);
                    }),
                    _buildOpIcon(context, Icons.collections_bookmark, 'Academics', () {
                      Navigator.pop(ctx);
                      context.go(RouteNames.adminAcademics);
                    }),
                    _buildOpIcon(context, Icons.calendar_month, 'Calendar', () {
                      Navigator.pop(ctx);
                      context.go(RouteNames.adminCalendar);
                    }),
                    _buildOpIcon(context, Icons.analytics, 'Reports', () {
                      Navigator.pop(ctx);
                      context.go(RouteNames.adminReports);
                    }),
                    _buildOpIcon(context, Icons.security, 'Audit Logs', () {
                      Navigator.pop(ctx);
                      context.go(RouteNames.adminAuditLogs);
                    }),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildOpIcon(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.radiusMd,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(icon, color: AppColors.primary),
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    return Scaffold(
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _getSelectedIndex(location),
        onTap: (index) => _onItemTapped(index, context),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.school), label: 'Students'),
          BottomNavigationBarItem(icon: Icon(Icons.grid_view), label: 'Operations'),
          BottomNavigationBarItem(icon: Icon(Icons.notifications), label: 'Alerts'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

class TeacherNavigationShell extends StatelessWidget {
  final Widget child;
  const TeacherNavigationShell({Key? key, required this.child}) : super(key: key);

  int _getSelectedIndex(String location) {
    if (location.startsWith(RouteNames.teacherAttendance)) return 1;
    if (location.startsWith(RouteNames.teacherHomework)) return 2;
    if (location.startsWith(RouteNames.teacherNotices)) return 3;
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go(RouteNames.teacherDashboard);
        break;
      case 1:
        context.go(RouteNames.teacherAttendance);
        break;
      case 2:
        context.go(RouteNames.teacherHomework);
        break;
      case 3:
        context.go(RouteNames.teacherNotices);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    return Scaffold(
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _getSelectedIndex(location),
        onTap: (index) => _onItemTapped(index, context),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.check_circle_outline), label: 'Attendance'),
          BottomNavigationBarItem(icon: Icon(Icons.assignment), label: 'Homework'),
          BottomNavigationBarItem(icon: Icon(Icons.campaign), label: 'Notices'),
        ],
      ),
    );
  }
}

class StaffNavigationShell extends StatelessWidget {
  final Widget child;
  const StaffNavigationShell({Key? key, required this.child}) : super(key: key);

  int _getSelectedIndex(String location) {
    if (location.startsWith(RouteNames.staffStudents)) return 1;
    if (location.startsWith(RouteNames.staffFees)) return 2;
    if (location.startsWith(RouteNames.staffReports)) return 3;
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go(RouteNames.staffDashboard);
        break;
      case 1:
        context.go(RouteNames.staffStudents);
        break;
      case 2:
        context.go(RouteNames.staffFees);
        break;
      case 3:
        context.go(RouteNames.staffReports);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    return Scaffold(
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _getSelectedIndex(location),
        onTap: (index) => _onItemTapped(index, context),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Students'),
          BottomNavigationBarItem(icon: Icon(Icons.payment), label: 'Fees'),
          BottomNavigationBarItem(icon: Icon(Icons.analytics), label: 'Reports'),
        ],
      ),
    );
  }
}

// Global Profile Bottom Sheet with toggle dark mode, logout & dev switcher
void _showProfileSheet(BuildContext context) {
  final authState = context.read<AuthCubit>().state;
  final user = authState is AuthAuthenticated ? authState.user : null;
  
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg))),
    builder: (ctx) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundImage: user != null ? NetworkImage(user.profileImage) : null,
                ),
                AppSpacing.horizontalMd,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user?.name ?? 'Admin Profile', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                      Text(user?.email ?? 'admin@school.com', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondaryLight)),
                      AppSpacing.verticalXs,
                      AppStatusBadge(label: user?.role.toUpperCase() ?? 'ADMIN', status: 'active'),
                    ],
                  ),
                ),
              ],
            ),
            AppSpacing.verticalLg,
            if (kDebugMode) ...[
              ListTile(
                leading: const Icon(Icons.developer_mode, color: AppColors.primary),
                title: const Text('Developer Options'),
                subtitle: const Text('Switch developer mock role'),
                onTap: () {
                  Navigator.pop(ctx);
                  showDevRoleSwitcher(context);
                },
              ),
              const Divider(),
            ],
            ListTile(
              leading: const Icon(Icons.dark_mode_outlined),
              title: const Text('Dark Mode Toggle'),
              subtitle: const Text('Change display appearance'),
              onTap: () {
                // Future theme controller trigger, currently placeholder
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Appearance updated successfully')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: AppColors.error),
              title: const Text('Sign Out', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.bold)),
              onTap: () {
                Navigator.pop(ctx);
                context.read<AuthCubit>().logout().then((value) {
                  context.go(RouteNames.login);
                });
              },
            ),
          ],
        ),
      );
    },
  );
}

// ----------------------------------------------------
// 1. ADMIN DASHBOARD PAGE
// ----------------------------------------------------
class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({Key? key}) : super(key: key);

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  @override
  Widget build(BuildContext context) {
    final user = (context.read<AuthCubit>().state as AuthAuthenticated).user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('School Overview'),
        actions: [
          IconButton(
            icon: const Icon(Icons.developer_mode),
            onPressed: () => showDevRoleSwitcher(context),
          ),
          IconButton(
            icon: const Icon(Icons.notifications_active),
            onPressed: () => context.go(RouteNames.adminNotifications),
          ),
        ],
      ),
      body: BlocBuilder<DashboardCubit, DashboardState>(
        builder: (context, state) {
          if (state is DashboardLoading) {
            return const AppLoading();
          } else if (state is DashboardFailure) {
            return AppEmptyState(
              title: 'Error loading statistics',
              message: state.error,
              onActionTap: () => context.read<DashboardCubit>().loadDashboardData(),
              actionLabel: 'Retry',
            );
          } else if (state is DashboardLoaded) {
            return RefreshIndicator(
              onRefresh: () => context.read<DashboardCubit>().loadDashboardData(),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.md),
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(radius: 24, backgroundImage: NetworkImage(user.profileImage)),
                        AppSpacing.horizontalMd,
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Good Morning, Admin 👋', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                            const Text('Session 2026 - 27 (Active)', style: TextStyle(fontSize: 12, color: AppColors.textSecondaryLight)),
                          ],
                        ),
                      ],
                    ),
                    AppSpacing.verticalMd,
                    // Overview Stats Grid
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.4,
                      children: [
                        AppStatCard(title: 'Students', value: '${state.students.length}', icon: Icons.school, color: AppColors.primary),
                        AppStatCard(title: 'Teachers', value: '${state.teachers.length}', icon: Icons.people, color: AppColors.secondary),
                        AppStatCard(title: 'Pending Fees', value: '₹${state.pendingFees}L', icon: Icons.money, color: AppColors.warning),
                        AppStatCard(title: 'Attendance', value: '${state.todayAttendanceRate}%', icon: Icons.check_circle, color: AppColors.success),
                      ],
                    ),
                    AppSpacing.verticalLg,
                    const AppSectionHeader(title: 'Quick Actions'),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildQuickActionItem(context, Icons.person_add, 'Add Student', () => context.push(RouteNames.adminStudentCreate)),
                          _buildQuickActionItem(context, Icons.assignment_turned_in, 'Attendance', () => context.push(RouteNames.adminAttendance)),
                          _buildQuickActionItem(context, Icons.campaign, 'Notice', () => context.push(RouteNames.adminNotices)),
                          _buildQuickActionItem(context, Icons.book, 'Academics', () => context.push(RouteNames.adminAcademics)),
                        ],
                      ),
                    ),
                    AppSpacing.verticalLg,
                    const AppSectionHeader(title: 'Recent Announcements'),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: state.notices.take(2).length,
                      itemBuilder: (context, idx) {
                        final notice = state.notices[idx];
                        return Card(
                          child: ListTile(
                            title: Text(notice.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text(notice.content, maxLines: 2, overflow: TextOverflow.ellipsis),
                            trailing: AppStatusBadge(label: notice.category, status: notice.category),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  Widget _buildQuickActionItem(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(right: 12),
      width: 100,
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primary, size: 28),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

// ----------------------------------------------------
// 2. STUDENTS LISTING & CRUD (ADMIN / TEACHER / STAFF)
// ----------------------------------------------------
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
    if (mounted) {
      setState(() {
        _allStudents = res;
        _filteredStudents = res;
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
                                  leading: CircleAvatar(backgroundImage: NetworkImage(student.profileImage)),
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

// ----------------------------------------------------
// 3. STUDENT DETAILED PROFILE VIEW
// ----------------------------------------------------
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
                // Overview
                ListView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  children: [
                    ListTile(title: const Text('Gender'), subtitle: Text(st.gender)),
                    ListTile(title: const Text('Date of Birth'), subtitle: Text(DateFormat('dd MMMM yyyy').format(st.dob))),
                    ListTile(title: const Text('Address'), subtitle: Text(st.address)),
                  ],
                ),
                // Academics
                ListView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  children: [
                    ListTile(title: const Text('Overall Attendance Rate'), subtitle: Text('${st.attendanceRate}%')),
                    ListTile(title: const Text('Enrolled Academic Session'), subtitle: const Text('2026-2027')),
                    ListTile(title: const Text('Evaluation Marks Status'), subtitle: const Text('Mid-Term (A Grade)')),
                  ],
                ),
                // Guardian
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
                // Fees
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

// ----------------------------------------------------
// 4. ADD STUDENT (MULTI-STEP FORM)
// ----------------------------------------------------
class AdminAddStudentPage extends StatefulWidget {
  final bool isStaff;
  const AdminAddStudentPage({Key? key, this.isStaff = false}) : super(key: key);

  @override
  State<AdminAddStudentPage> createState() => _AdminAddStudentPageState();
}

class _AdminAddStudentPageState extends State<AdminAddStudentPage> {
  final SchoolRepository _repo = DummySchoolRepository();
  int _currentStep = 0;
  final _formKey1 = GlobalKey<FormState>();
  final _formKey2 = GlobalKey<FormState>();
  final _formKey3 = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _parentController = TextEditingController();
  final _phoneController = TextEditingController();
  String _gender = 'Male';
  String _className = 'Class 8';
  String _section = 'A';
  String _rollNo = '12';

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _parentController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    final st = Student(
      id: 'STU102${DateTime.now().millisecondsSinceEpoch % 1000}',
      admissionNumber: 'ADM2026${DateTime.now().millisecondsSinceEpoch % 1000}',
      name: _nameController.text.trim(),
      dob: DateTime.now().subtract(const Duration(days: 3650)),
      gender: _gender,
      className: _className,
      section: _section,
      rollNumber: _rollNo,
      parentName: _parentController.text.trim(),
      parentPhone: _phoneController.text.trim(),
      address: _addressController.text.trim(),
      status: 'Active',
      profileImage: 'https://i.pravatar.cc/150?img=22',
    );

    await _repo.createStudent(st);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Student created successfully'), backgroundColor: AppColors.success),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register Student')),
      body: Stepper(
        currentStep: _currentStep,
        onStepContinue: () {
          if (_currentStep == 0 && _formKey1.currentState!.validate()) {
            setState(() => _currentStep++);
          } else if (_currentStep == 1 && _formKey2.currentState!.validate()) {
            setState(() => _currentStep++);
          } else if (_currentStep == 2) {
            if (_formKey3.currentState!.validate()) {
              _submitForm();
            }
          }
        },
        onStepCancel: () {
          if (_currentStep > 0) {
            setState(() => _currentStep--);
          } else {
            Navigator.pop(context);
          }
        },
        steps: [
          Step(
            title: const Text('Basic Information'),
            isActive: _currentStep >= 0,
            content: Form(
              key: _formKey1,
              child: Column(
                children: [
                  AppTextField(
                    label: 'Student Full Name',
                    controller: _nameController,
                    validator: (val) => (val == null || val.isEmpty) ? 'Please enter student name' : null,
                  ),
                  AppSpacing.verticalSm,
                  AppDropdown<String>(
                    label: 'Gender',
                    value: _gender,
                    items: const [
                      DropdownMenuItem(value: 'Male', child: Text('Male')),
                      DropdownMenuItem(value: 'Female', child: Text('Female')),
                    ],
                    onChanged: (val) => setState(() => _gender = val!),
                  ),
                ],
              ),
            ),
          ),
          Step(
            title: const Text('Academics'),
            isActive: _currentStep >= 1,
            content: Form(
              key: _formKey2,
              child: Column(
                children: [
                  AppDropdown<String>(
                    label: 'Class',
                    value: _className,
                    items: List.generate(12, (index) {
                      final str = 'Class ${index + 1}';
                      return DropdownMenuItem(value: str, child: Text(str));
                    }),
                    onChanged: (val) => setState(() => _className = val!),
                  ),
                  AppSpacing.verticalSm,
                  AppDropdown<String>(
                    label: 'Section',
                    value: _section,
                    items: const [
                      DropdownMenuItem(value: 'A', child: Text('A')),
                      DropdownMenuItem(value: 'B', child: Text('B')),
                      DropdownMenuItem(value: 'C', child: Text('C')),
                    ],
                    onChanged: (val) => setState(() => _section = val!),
                  ),
                ],
              ),
            ),
          ),
          Step(
            title: const Text('Guardian & Address'),
            isActive: _currentStep >= 2,
            content: Form(
              key: _formKey3,
              child: Column(
                children: [
                  AppTextField(
                    label: 'Guardian Name',
                    controller: _parentController,
                    validator: (val) => (val == null || val.isEmpty) ? 'Enter guardian name' : null,
                  ),
                  AppSpacing.verticalSm,
                  AppTextField(
                    label: 'Guardian Phone Number',
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    validator: (val) => (val == null || val.length < 10) ? 'Enter valid phone number' : null,
                  ),
                  AppSpacing.verticalSm,
                  AppTextField(
                    label: 'Residential Address',
                    controller: _addressController,
                    validator: (val) => (val == null || val.isEmpty) ? 'Enter home address' : null,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------
// 5. TEACHERS PAGE (ADMIN ONLY)
// ----------------------------------------------------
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
                    leading: CircleAvatar(backgroundImage: NetworkImage(teacher.profileImage)),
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

// ----------------------------------------------------
// 6. STAFF PAGE & PERMISSION MANAGEMENT (ADMIN ONLY)
// ----------------------------------------------------
class AdminStaffPage extends StatefulWidget {
  const AdminStaffPage({Key? key}) : super(key: key);

  @override
  State<AdminStaffPage> createState() => _AdminStaffPageState();
}

class _AdminStaffPageState extends State<AdminStaffPage> {
  final SchoolRepository _repo = DummySchoolRepository();
  bool _loading = true;
  List<Staff> _staffList = [];

  @override
  void initState() {
    super.initState();
    _loadStaff();
  }

  Future<void> _loadStaff() async {
    final list = await _repo.getStaffList();
    if (mounted) {
      setState(() {
        _staffList = list;
        _loading = false;
      });
    }
  }

  void _managePermissions(Staff staff) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg))),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Manage Permissions', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                  Text(staff.name, style: const TextStyle(color: AppColors.textSecondaryLight)),
                  const Divider(),
                  ...staff.permissions.keys.map((perm) {
                    final value = staff.permissions[perm] ?? false;
                    return CheckboxListTile(
                      title: Text(perm),
                      value: value,
                      onChanged: (val) async {
                        final updatedPerms = Map<String, bool>.from(staff.permissions);
                        updatedPerms[perm] = val ?? false;
                        final updatedStaff = staff.copyWith(permissions: updatedPerms);
                        
                        // Update locally
                        await _repo.updateStaff(updatedStaff);
                        setModalState(() {
                          staff = updatedStaff;
                        });
                        _loadStaff();
                      },
                    );
                  }).toList(),
                  AppSpacing.verticalMd,
                  AppButton(text: 'Close', onPressed: () => Navigator.pop(context)),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Staff Directory')),
      body: _loading
          ? const AppLoading()
          : ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: _staffList.length,
              itemBuilder: (context, idx) {
                final staff = _staffList[idx];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(backgroundImage: NetworkImage(staff.profileImage)),
                    title: Text(staff.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${staff.department} - ${staff.designation}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppStatusBadge(label: staff.status, status: staff.status),
                        IconButton(
                          icon: const Icon(Icons.security, color: AppColors.primary),
                          onPressed: () => _managePermissions(staff),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

// ----------------------------------------------------
// 7. ACADEMICS MANAGEMENT PAGE (ADMIN / TEACHER ASSIGN)
// ----------------------------------------------------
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

// ----------------------------------------------------
// 8. ATTENDANCE MANAGEMENT (TEACHER PRIMARY WORKFLOW)
// ----------------------------------------------------
class MarkAttendancePage extends StatefulWidget {
  const MarkAttendancePage({Key? key}) : super(key: key);

  @override
  State<MarkAttendancePage> createState() => _MarkAttendancePageState();
}

class _MarkAttendancePageState extends State<MarkAttendancePage> {
  final SchoolRepository _repo = DummySchoolRepository();
  bool _loading = true;
  List<Student> _students = [];
  Map<String, String> _attendanceStatus = {}; // studentId -> status ('P', 'A', 'L', 'E')

  @override
  void initState() {
    super.initState();
    _loadStudents();
  }

  Future<void> _loadStudents() async {
    final list = await _repo.getStudents();
    final class8Students = list.where((element) => element.className == 'Class 8').toList();
    if (mounted) {
      setState(() {
        _students = class8Students;
        for (var st in class8Students) {
          _attendanceStatus[st.id] = 'P'; // Default is Present
        }
        _loading = false;
      });
    }
  }

  void _markAllPresent() {
    setState(() {
      for (var st in _students) {
        _attendanceStatus[st.id] = 'P';
      }
    });
  }

  Future<void> _submitAttendance() async {
    setState(() => _loading = true);
    final records = _attendanceStatus.entries.map((e) => Attendance(
      id: 'ATT${DateTime.now().millisecondsSinceEpoch}',
      studentId: e.key,
      date: DateTime.now(),
      status: e.value,
    )).toList();

    await _repo.submitAttendance(records);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Attendance submitted successfully!'), backgroundColor: AppColors.success),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mark Attendance (Class 8-A)'),
        actions: [
          TextButton(
            onPressed: _markAllPresent,
            child: const Text('All Present', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: _loading
          ? const AppLoading()
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: _students.length,
                    itemBuilder: (context, idx) {
                      final student = _students[idx];
                      final currentStatus = _attendanceStatus[student.id] ?? 'P';
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: ListTile(
                          title: Text(student.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('Roll No: ${student.rollNumber}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: ['P', 'A', 'L', 'E'].map((status) {
                              final isSelected = currentStatus == status;
                              Color btnColor = Colors.grey;
                              if (isSelected) {
                                if (status == 'P') btnColor = AppColors.success;
                                if (status == 'A') btnColor = AppColors.error;
                                if (status == 'L') btnColor = AppColors.warning;
                                if (status == 'E') btnColor = AppColors.info;
                              }
                              return Container(
                                margin: const EdgeInsets.symmetric(horizontal: 2),
                                child: InkWell(
                                  onTap: () {
                                    setState(() {
                                      _attendanceStatus[student.id] = status;
                                    });
                                  },
                                  child: CircleAvatar(
                                    radius: 16,
                                    backgroundColor: isSelected ? btnColor : Colors.grey.shade200,
                                    child: Text(
                                      status,
                                      style: TextStyle(
                                        color: isSelected ? Colors.white : Colors.black87,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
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
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: AppButton(
                    text: 'Submit Attendance',
                    onPressed: _submitAttendance,
                  ),
                ),
              ],
            ),
    );
  }
}

// ----------------------------------------------------
// 9. ATTENDANCE SUMMARY PAGE
// ----------------------------------------------------
class AttendanceSummaryPage extends StatelessWidget {
  final bool isStaff;
  const AttendanceSummaryPage({Key? key, this.isStaff = false}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Attendance Overview")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            const Card(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: Column(
                  children: [
                    Text('Today\'s Attendance Rates', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    AppSpacing.verticalMd,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Column(
                          children: [
                            Text('94.2%', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.success)),
                            Text('Overall Present'),
                          ],
                        ),
                        Column(
                          children: [
                            Text('4.1%', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.error)),
                            Text('Absent rate'),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            AppSpacing.verticalLg,
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 5,
              itemBuilder: (context, idx) {
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.class_, color: AppColors.primary),
                    title: Text('Class ${8 + idx}-A'),
                    subtitle: const Text('Total Strength: 40 Students'),
                    trailing: const Text('92% Attendance', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ----------------------------------------------------
// 10. HOMEWORK MODULE (CREATE & MANAGE)
// ----------------------------------------------------
class HomeworkManagementPage extends StatefulWidget {
  final bool isTeacher;
  final bool isAdmin;
  const HomeworkManagementPage({Key? key, this.isTeacher = false, this.isAdmin = false}) : super(key: key);

  @override
  State<HomeworkManagementPage> createState() => _HomeworkManagementPageState();
}

class _HomeworkManagementPageState extends State<HomeworkManagementPage> {
  final SchoolRepository _repo = DummySchoolRepository();
  bool _loading = true;
  List<Homework> _homeworks = [];

  @override
  void initState() {
    super.initState();
    _loadHomeworks();
  }

  Future<void> _loadHomeworks() async {
    final list = await _repo.getHomeworks();
    if (mounted) {
      setState(() {
        _homeworks = list;
        _loading = false;
      });
    }
  }

  void _publishHomework() {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    final formKey = GlobalKey<FormState>();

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
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Create Homework Task', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                AppSpacing.verticalMd,
                AppTextField(
                  label: 'Assignment Title',
                  controller: titleController,
                  validator: (val) => (val == null || val.isEmpty) ? 'Please enter a title' : null,
                ),
                AppSpacing.verticalSm,
                AppTextField(
                  label: 'Detailed Instructions',
                  controller: descController,
                  validator: (val) => (val == null || val.isEmpty) ? 'Please enter instructions' : null,
                ),
                AppSpacing.verticalLg,
                AppButton(
                  text: 'Publish Assignment',
                  onPressed: () async {
                    if (formKey.currentState!.validate()) {
                      final hw = Homework(
                        id: 'HW${DateTime.now().millisecondsSinceEpoch}',
                        title: titleController.text.trim(),
                        description: descController.text.trim(),
                        subject: 'Mathematics',
                        className: 'Class 8',
                        section: 'A',
                        dueDate: DateTime.now().add(const Duration(days: 2)),
                        status: 'Active',
                      );
                      await _repo.createHomework(hw);
                      Navigator.pop(ctx);
                      _loadHomeworks();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Homework published successfully!'), backgroundColor: AppColors.success),
                      );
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
      appBar: AppBar(title: const Text('Homework Assignments')),
      floatingActionButton: (widget.isTeacher)
          ? FloatingActionButton(
              backgroundColor: AppColors.primary,
              onPressed: _publishHomework,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
      body: _loading
          ? const AppLoading()
          : ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: _homeworks.length,
              itemBuilder: (context, idx) {
                final hw = _homeworks[idx];
                return Card(
                  child: ListTile(
                    title: Text(hw.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(hw.description),
                    trailing: AppStatusBadge(label: hw.status, status: hw.status),
                  ),
                );
              },
            ),
    );
  }
}

// ----------------------------------------------------
// 11. EXAM SCHEDULES
// ----------------------------------------------------
class ExamManagementPage extends StatefulWidget {
  final bool isTeacher;
  final bool isAdmin;
  const ExamManagementPage({Key? key, this.isTeacher = false, this.isAdmin = false}) : super(key: key);

  @override
  State<ExamManagementPage> createState() => _ExamManagementPageState();
}

class _ExamManagementPageState extends State<ExamManagementPage> {
  final SchoolRepository _repo = DummySchoolRepository();
  bool _loading = true;
  List<Exam> _exams = [];

  @override
  void initState() {
    super.initState();
    _loadExams();
  }

  Future<void> _loadExams() async {
    final list = await _repo.getExams();
    if (mounted) {
      setState(() {
        _exams = list;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Examinations Schedule')),
      body: _loading
          ? const AppLoading()
          : ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: _exams.length,
              itemBuilder: (context, idx) {
                final ex = _exams[idx];
                return Card(
                  child: ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.edit_calendar)),
                    title: Text(ex.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('Target: ${ex.className} | Date: ${DateFormat('dd MMM yyyy').format(ex.date)}'),
                    trailing: AppStatusBadge(label: ex.status, status: ex.status),
                  ),
                );
              },
            ),
    );
  }
}

// ----------------------------------------------------
// 12. MARKS ENTRY WORKFLOW
// ----------------------------------------------------
class MarksManagementPage extends StatefulWidget {
  final bool isTeacher;
  final bool isAdmin;
  const MarksManagementPage({Key? key, this.isTeacher = false, this.isAdmin = false}) : super(key: key);

  @override
  State<MarksManagementPage> createState() => _MarksManagementPageState();
}

class _MarksManagementPageState extends State<MarksManagementPage> {
  final SchoolRepository _repo = DummySchoolRepository();
  bool _loading = true;
  List<Student> _students = [];
  final Map<String, TextEditingController> _marksControllers = {};

  @override
  void initState() {
    super.initState();
    _loadStudents();
  }

  Future<void> _loadStudents() async {
    final list = await _repo.getStudents();
    final target = list.where((element) => element.className == 'Class 8').toList();
    if (mounted) {
      setState(() {
        _students = target;
        for (var st in target) {
          _marksControllers[st.id] = TextEditingController(text: '80');
        }
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _marksControllers.values.forEach((e) => e.dispose());
    super.dispose();
  }

  Future<void> _saveMarks() async {
    setState(() => _loading = true);
    final list = _marksControllers.entries.map((e) => Mark(
      id: 'MRK${DateTime.now().millisecondsSinceEpoch}',
      studentId: e.key,
      examId: 'EX01',
      subject: 'Mathematics',
      marksObtained: double.tryParse(e.value.text) ?? 0.0,
      maxMarks: 100.0,
    )).toList();

    await _repo.saveMarks(list);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Marks updated successfully!'), backgroundColor: AppColors.success),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Enter Marks - Class 8-A (Maths)')),
      body: _loading
          ? const AppLoading()
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: _students.length,
                    itemBuilder: (context, idx) {
                      final st = _students[idx];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: ListTile(
                          title: Text(st.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: const Text('Max Marks: 100'),
                          trailing: SizedBox(
                            width: 80,
                            child: TextField(
                              controller: _marksControllers[st.id],
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(vertical: 8)),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: AppButton(
                    text: 'Save Marks',
                    onPressed: _saveMarks,
                  ),
                ),
              ],
            ),
    );
  }
}

// ----------------------------------------------------
// 13. FEES LEDGER & COLLECTION
// ----------------------------------------------------
class FeesDashboardPage extends StatefulWidget {
  final bool isAdmin;
  final bool isStaff;
  const FeesDashboardPage({Key? key, this.isAdmin = false, this.isStaff = false}) : super(key: key);

  @override
  State<FeesDashboardPage> createState() => _FeesDashboardPageState();
}

class _FeesDashboardPageState extends State<FeesDashboardPage> {
  final SchoolRepository _repo = DummySchoolRepository();
  bool _loading = true;
  List<Fee> _fees = [];

  @override
  void initState() {
    super.initState();
    _loadFees();
  }

  Future<void> _loadFees() async {
    final list = await _repo.getFees();
    if (mounted) {
      setState(() {
        _fees = list;
        _loading = false;
      });
    }
  }

  void _recordPayment() {
    final amountController = TextEditingController();
    final txnController = TextEditingController();
    final formKey = GlobalKey<FormState>();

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
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Record Payment Collection', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                AppSpacing.verticalMd,
                AppTextField(
                  label: 'Payment Amount (₹)',
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  validator: (val) => (val == null || val.isEmpty) ? 'Please enter amount' : null,
                ),
                AppSpacing.verticalSm,
                AppTextField(
                  label: 'Transaction ID / Receipt No',
                  controller: txnController,
                  validator: (val) => (val == null || val.isEmpty) ? 'Please enter transaction ID' : null,
                ),
                AppSpacing.verticalLg,
                AppButton(
                  text: 'Save Payment & Print Receipt',
                  onPressed: () async {
                    if (formKey.currentState!.validate()) {
                      final f = Fee(
                        id: 'FEE${DateTime.now().millisecondsSinceEpoch}',
                        studentId: 'STU1021',
                        type: 'Tution Fee',
                        amount: double.tryParse(amountController.text.trim()) ?? 0.0,
                        paymentMode: 'UPI',
                        transactionId: txnController.text.trim(),
                        date: DateTime.now(),
                        status: 'Paid',
                      );
                      await _repo.recordPayment(f);
                      Navigator.pop(ctx);
                      _loadFees();
                      
                      // Show mockup receipt
                      showDialog(
                        context: context,
                        builder: (diagCtx) => AlertDialog(
                          title: const Text('Dummy Receipt'),
                          content: Text('Payment recorded successfully.\nReceipt ID: ${f.transactionId}\nAmount: ₹${f.amount}'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(diagCtx), child: const Text('Close')),
                          ],
                        ),
                      );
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
      appBar: AppBar(title: const Text('Fees Administration')),
      floatingActionButton: (widget.isStaff)
          ? FloatingActionButton(
              backgroundColor: AppColors.primary,
              onPressed: _recordPayment,
              child: const Icon(Icons.add_card, color: Colors.white),
            )
          : null,
      body: _loading
          ? const AppLoading()
          : Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                children: [
                  const AppStatCard(title: 'Collected this session', value: '₹37,50,000', icon: Icons.verified, color: AppColors.success),
                  AppSpacing.verticalMd,
                  Expanded(
                    child: ListView.builder(
                      itemCount: _fees.length,
                      itemBuilder: (context, idx) {
                        final fee = _fees[idx];
                        return Card(
                          child: ListTile(
                            leading: const CircleAvatar(child: Icon(Icons.payment)),
                            title: Text('Txn ID: ${fee.transactionId}', style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('Amount: ₹${fee.amount} | Date: ${DateFormat('dd MMM').format(fee.date)}'),
                            trailing: AppStatusBadge(label: fee.status, status: fee.status),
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

// ----------------------------------------------------
// 14. NOTICE FEED
// ----------------------------------------------------
class NoticeBoardPage extends StatefulWidget {
  final bool isTeacher;
  final bool isStaff;
  final bool isAdmin;
  const NoticeBoardPage({Key? key, this.isTeacher = false, this.isStaff = false, this.isAdmin = false}) : super(key: key);

  @override
  State<NoticeBoardPage> createState() => _NoticeBoardPageState();
}

class _NoticeBoardPageState extends State<NoticeBoardPage> {
  final SchoolRepository _repo = DummySchoolRepository();
  bool _loading = true;
  List<Notice> _notices = [];

  @override
  void initState() {
    super.initState();
    _loadNotices();
  }

  Future<void> _loadNotices() async {
    final list = await _repo.getNotices();
    if (mounted) {
      setState(() {
        _notices = list;
        _loading = false;
      });
    }
  }

  void _createNotice() {
    final titleController = TextEditingController();
    final contentController = TextEditingController();
    final formKey = GlobalKey<FormState>();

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
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Broadcast Notice', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                AppSpacing.verticalMd,
                AppTextField(
                  label: 'Notice Title',
                  controller: titleController,
                  validator: (val) => (val == null || val.isEmpty) ? 'Please enter a title' : null,
                ),
                AppSpacing.verticalSm,
                AppTextField(
                  label: 'Notice Announcement Details',
                  controller: contentController,
                  validator: (val) => (val == null || val.isEmpty) ? 'Please enter details' : null,
                ),
                AppSpacing.verticalLg,
                AppButton(
                  text: 'Publish Announcement',
                  onPressed: () async {
                    if (formKey.currentState!.validate()) {
                      final nt = Notice(
                        id: 'NT${DateTime.now().millisecondsSinceEpoch}',
                        title: titleController.text.trim(),
                        content: contentController.text.trim(),
                        category: 'General',
                        targetRole: 'all',
                        date: DateTime.now(),
                      );
                      await _repo.createNotice(nt);
                      Navigator.pop(ctx);
                      _loadNotices();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Notice broadcasted successfully!'), backgroundColor: AppColors.success),
                      );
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
              onPressed: _createNotice,
              child: const Icon(Icons.campaign, color: Colors.white),
            )
          : null,
      body: _loading
          ? const AppLoading()
          : ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: _notices.length,
              itemBuilder: (context, idx) {
                final nt = _notices[idx];
                return Card(
                  child: ListTile(
                    title: Text(nt.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(nt.content),
                        const SizedBox(height: 8),
                        Text(DateFormat('dd MMM yyyy, hh:mm a').format(nt.date), style: const TextStyle(fontSize: 10, color: AppColors.textSecondaryLight)),
                      ],
                    ),
                    trailing: AppStatusBadge(label: nt.category, status: nt.category),
                  ),
                );
              },
            ),
    );
  }
}

// ----------------------------------------------------
// 15. NOTIFICATION CENTER
// ----------------------------------------------------
class NotificationCenterPage extends StatelessWidget {
  const NotificationCenterPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alerts Center'),
        actions: [
          TextButton(
            onPressed: () {},
            child: const Text('Mark all read', style: TextStyle(color: AppColors.primary)),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(AppSpacing.md),
        itemCount: 4,
        itemBuilder: (context, idx) {
          return Card(
            child: ListTile(
              leading: const CircleAvatar(backgroundColor: AppColors.primaryLight, child: Icon(Icons.notifications, color: AppColors.primary)),
              title: Text('Notification Event $idx'),
              subtitle: const Text('Detailed system notification alert summary logs.'),
              trailing: const CircleAvatar(radius: 4, backgroundColor: AppColors.primary),
            ),
          );
        },
      ),
    );
  }
}

// ----------------------------------------------------
// 16. LEAVE REQUESTS (TEACHER APPLY / ADMIN APPROVE)
// ----------------------------------------------------
class LeaveApprovalPage extends StatefulWidget {
  const LeaveApprovalPage({Key? key}) : super(key: key);

  @override
  State<LeaveApprovalPage> createState() => _LeaveApprovalPageState();
}

class _LeaveApprovalPageState extends State<LeaveApprovalPage> {
  final SchoolRepository _repo = DummySchoolRepository();
  bool _loading = true;
  List<Leave> _leaves = [];

  @override
  void initState() {
    super.initState();
    _loadLeaves();
  }

  Future<void> _loadLeaves() async {
    final list = await _repo.getLeaves();
    if (mounted) {
      setState(() {
        _leaves = list;
        _loading = false;
      });
    }
  }

  Future<void> _updateStatus(String id, String status) async {
    setState(() => _loading = true);
    await _repo.updateLeaveStatus(id, status);
    await _loadLeaves();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Leave status updated to: $status'), backgroundColor: AppColors.success),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Leave Requests Ledger')),
      body: _loading
          ? const AppLoading()
          : ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: _leaves.length,
              itemBuilder: (context, idx) {
                final lv = _leaves[idx];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ListTile(
                          title: Text(lv.userName, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('Role: ${lv.role} | Type: ${lv.leaveType}'),
                          trailing: AppStatusBadge(label: lv.status, status: lv.status),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(lv.reason, style: const TextStyle(fontStyle: FontStyle.italic)),
                        ),
                        if (lv.status == 'Pending') ...[
                          AppSpacing.verticalSm,
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                onPressed: () => _updateStatus(lv.id, 'Rejected'),
                                child: const Text('Reject', style: TextStyle(color: AppColors.error)),
                              ),
                              ElevatedButton(
                                onPressed: () => _updateStatus(lv.id, 'Approved'),
                                child: const Text('Approve'),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class ApplyLeavePage extends StatefulWidget {
  final bool isStaff;
  const ApplyLeavePage({Key? key, this.isStaff = false}) : super(key: key);

  @override
  State<ApplyLeavePage> createState() => _ApplyLeavePageState();
}

class _ApplyLeavePageState extends State<ApplyLeavePage> {
  final SchoolRepository _repo = DummySchoolRepository();
  final _reasonController = TextEditingController();
  String _leaveType = 'Sick Leave';

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _apply() async {
    if (_reasonController.text.trim().isEmpty) return;
    final lv = Leave(
      id: 'LV${DateTime.now().millisecondsSinceEpoch}',
      userId: 'TCH01',
      userName: 'Amit Sharma',
      role: widget.isStaff ? 'Staff' : 'Teacher',
      leaveType: _leaveType,
      startDate: DateTime.now().add(const Duration(days: 1)),
      endDate: DateTime.now().add(const Duration(days: 2)),
      reason: _reasonController.text.trim(),
      status: 'Pending',
    );
    await _repo.applyLeave(lv);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Leave applied successfully!'), backgroundColor: AppColors.success),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Request Leave')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            AppDropdown<String>(
              label: 'Leave Category',
              value: _leaveType,
              items: const [
                DropdownMenuItem(value: 'Sick Leave', child: Text('Sick Leave')),
                DropdownMenuItem(value: 'Casual Leave', child: Text('Casual Leave')),
              ],
              onChanged: (val) => setState(() => _leaveType = val!),
            ),
            AppSpacing.verticalMd,
            AppTextField(
              label: 'Reason for absence',
              controller: _reasonController,
            ),
            AppSpacing.verticalLg,
            AppButton(text: 'Submit Application', onPressed: _apply),
          ],
        ),
      ),
    );
  }
}

// ----------------------------------------------------
// 17. SCHOOL CALENDAR PAGE
// ----------------------------------------------------
class SchoolCalendarPage extends StatelessWidget {
  const SchoolCalendarPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('School Calendar')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Text('August 2026', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          AppSpacing.verticalMd,
          const Card(
            child: ListTile(
              leading: CircleAvatar(backgroundColor: AppColors.warning, child: Icon(Icons.school, color: Colors.white)),
              title: Text('Independence Day Celebration'),
              subtitle: Text('August 15 | Special Assembly at 8:00 AM'),
            ),
          ),
          const Card(
            child: ListTile(
              leading: CircleAvatar(backgroundColor: AppColors.error, child: Icon(Icons.celebration, color: Colors.white)),
              title: Text('Raksha Bandhan (Holiday)'),
              subtitle: Text('August 28 | School closed'),
            ),
          ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------
// 18. REPORTS PAGE (MOBILE CHARTS SUPPORT)
// ----------------------------------------------------
class MobileReportsPage extends StatelessWidget {
  final bool isStaff;
  const MobileReportsPage({Key? key, this.isStaff = false}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Performance & Audits')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            const Card(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: Column(
                  children: [
                    Text('Average Class Performance', style: TextStyle(fontWeight: FontWeight.bold)),
                    SizedBox(height: 12),
                    SizedBox(
                      height: 180,
                      child: LineChartMock(),
                    ),
                  ],
                ),
              ),
            ),
            AppSpacing.verticalLg,
            ElevatedButton.icon(
              icon: const Icon(Icons.download),
              label: const Text('Export PDF Report'),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Report generated successfully'), backgroundColor: AppColors.success),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class LineChartMock extends StatelessWidget {
  const LineChartMock({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: false),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: const [
              FlSpot(0, 75),
              FlSpot(1, 80),
              FlSpot(2, 78),
              FlSpot(3, 85),
              FlSpot(4, 91),
            ],
            isCurved: true,
            color: AppColors.primary,
            barWidth: 4,
            dotData: const FlDotData(show: true),
          ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------
// 19. AUDIT LOGS (ADMIN ONLY)
// ----------------------------------------------------
class AuditLogsPage extends StatefulWidget {
  const AuditLogsPage({Key? key}) : super(key: key);

  @override
  State<AuditLogsPage> createState() => _AuditLogsPageState();
}

class _AuditLogsPageState extends State<AuditLogsPage> {
  final SchoolRepository _repo = DummySchoolRepository();
  bool _loading = true;
  List<AuditLog> _logs = [];

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    final list = await _repo.getAuditLogs();
    if (mounted) {
      setState(() {
        _logs = list;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('System Audit Logs')),
      body: _loading
          ? const AppLoading()
          : ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: _logs.length,
              itemBuilder: (context, idx) {
                final log = _logs[idx];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.lock_person, color: AppColors.warning),
                    title: Text(log.action),
                    subtitle: Text('By: ${log.user} | ${DateFormat('dd MMM hh:mm a').format(log.timestamp)}'),
                  ),
                );
              },
            ),
    );
  }
}

// ----------------------------------------------------
// 20. TEACHER DASHBOARD PAGE
// ----------------------------------------------------
class TeacherDashboardPage extends StatefulWidget {
  const TeacherDashboardPage({Key? key}) : super(key: key);

  @override
  State<TeacherDashboardPage> createState() => _TeacherDashboardPageState();
}

class _TeacherDashboardPageState extends State<TeacherDashboardPage> {
  @override
  Widget build(BuildContext context) {
    final user = (context.read<AuthCubit>().state as AuthAuthenticated).user;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Teacher Portal'),
        actions: [
          IconButton(icon: const Icon(Icons.developer_mode), onPressed: () => showDevRoleSwitcher(context)),
          IconButton(icon: const Icon(Icons.person_outline), onPressed: () => _showProfileSheet(context)),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(radius: 24, backgroundImage: NetworkImage(user.profileImage)),
                AppSpacing.horizontalMd,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Good Morning, Amit 👋', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                    const Text('Mathematics Teacher | Academics', style: TextStyle(fontSize: 12, color: AppColors.textSecondaryLight)),
                  ],
                ),
              ],
            ),
            AppSpacing.verticalMd,
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.4,
              children: const [
                AppStatCard(title: 'My Classes', value: '4', icon: Icons.class_, color: AppColors.primary),
                AppStatCard(title: 'Total Students', value: '148', icon: Icons.people, color: AppColors.secondary),
                AppStatCard(title: 'Attendance today', value: '94%', icon: Icons.check_circle, color: AppColors.success),
                AppStatCard(title: 'Pending Homework', value: '7', icon: Icons.pending_actions, color: AppColors.warning),
              ],
            ),
            AppSpacing.verticalLg,
            const AppSectionHeader(title: 'Quick Actions'),
            Row(
              children: [
                Expanded(
                  child: AppCard(
                    onTap: () => context.push(RouteNames.teacherAttendance),
                    child: const Column(
                      children: [
                        Icon(Icons.check_circle_outline, color: AppColors.primary, size: 28),
                        SizedBox(height: 8),
                        Text('Mark Attendance', style: TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
                AppSpacing.horizontalSm,
                Expanded(
                  child: AppCard(
                    onTap: () => context.push(RouteNames.teacherMarks),
                    child: const Column(
                      children: [
                        Icon(Icons.edit_note, color: AppColors.secondary, size: 28),
                        SizedBox(height: 8),
                        Text('Enter Marks', style: TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            AppSpacing.verticalLg,
            const AppSectionHeader(title: 'My Schedule Today'),
            const Card(
              child: ListTile(
                leading: CircleAvatar(child: Text('1')),
                title: Text('Period 1: Mathematics (8-A)'),
                subtitle: Text('09:00 AM - 09:45 AM'),
              ),
            ),
            const Card(
              child: ListTile(
                leading: CircleAvatar(child: Text('2')),
                title: Text('Period 3: Physics (11-A)'),
                subtitle: Text('11:00 AM - 11:45 AM'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ----------------------------------------------------
// 21. STAFF DASHBOARD PAGE
// ----------------------------------------------------
class StaffDashboardPage extends StatefulWidget {
  const StaffDashboardPage({Key? key}) : super(key: key);

  @override
  State<StaffDashboardPage> createState() => _StaffDashboardPageState();
}

class _StaffDashboardPageState extends State<StaffDashboardPage> {
  @override
  Widget build(BuildContext context) {
    final user = (context.read<AuthCubit>().state as AuthAuthenticated).user;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Staff Dashboard'),
        actions: [
          IconButton(icon: const Icon(Icons.developer_mode), onPressed: () => showDevRoleSwitcher(context)),
          IconButton(icon: const Icon(Icons.person_outline), onPressed: () => _showProfileSheet(context)),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(radius: 24, backgroundImage: NetworkImage(user.profileImage)),
                AppSpacing.horizontalMd,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Good Morning, Raj 👋', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                    const Text('Department: Accounts | Accountant', style: TextStyle(fontSize: 12, color: AppColors.textSecondaryLight)),
                  ],
                ),
              ],
            ),
            AppSpacing.verticalMd,
            const Card(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: Column(
                  children: [
                    Text('Accounts Ledger Today', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    AppSpacing.verticalMd,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Column(
                          children: [
                            Text('₹85,000', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.success)),
                            Text('Today\'s Collection'),
                          ],
                        ),
                        Column(
                          children: [
                            Text('₹12.4L', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.warning)),
                            Text('Pending Dues'),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            AppSpacing.verticalLg,
            const AppSectionHeader(title: 'Quick Actions'),
            Row(
              children: [
                Expanded(
                  child: AppCard(
                    onTap: () => context.push(RouteNames.staffFees),
                    child: const Column(
                      children: [
                        Icon(Icons.payment, color: AppColors.primary, size: 28),
                        SizedBox(height: 8),
                        Text('Collect Fees', style: TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
                AppSpacing.horizontalSm,
                Expanded(
                  child: AppCard(
                    onTap: () => context.push(RouteNames.staffAdmissions),
                    child: const Column(
                      children: [
                        Icon(Icons.person_add_alt_1, color: AppColors.secondary, size: 28),
                        SizedBox(height: 8),
                        Text('New Admission', style: TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
