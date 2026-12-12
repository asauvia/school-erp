import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../features/admin/dashboard/presentation/pages/admin_dashboard_page.dart';
import '../../features/auth/presentation/bloc/auth_cubit.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/legal/presentation/pages/privacy_policy_page.dart';
import '../../features/school_screens.dart'; 
import '../../features/admin/dashboard/presentation/pages/admin_dashboard_page.dart';
import '../../features/admin/students/presentation/pages/admin_students_page.dart';
import '../../features/admin/students/presentation/pages/admin_add_student_page.dart';
import '../../features/admin/students/presentation/pages/student_details_page.dart';
import '../../features/admin/teachers/presentation/pages/admin_teachers_page.dart';
import '../../features/admin/staff/presentation/pages/admin_staff_page.dart';
import '../../features/admin/academics/presentation/pages/academics_management_page.dart';
import '../../features/teacher/attendance/presentation/pages/mark_attendance_page.dart';
import '../../features/teacher/attendance/presentation/pages/attendance_summary_page.dart';
import '../../features/teacher/homework/presentation/pages/homework_management_page.dart';
import '../../features/teacher/exams/presentation/pages/exam_management_page.dart';
import '../../features/teacher/marks/presentation/pages/marks_management_page.dart';
import '../../features/admin/fees/presentation/pages/fees_dashboard_page.dart';
import '../../features/admin/salary/presentation/pages/admin_salary_page.dart';
import '../../features/teacher/salary/presentation/pages/teacher_salary_page.dart';
import '../../features/admin/notices/presentation/pages/notice_board_page.dart';
import '../../features/admin/notifications/presentation/pages/notification_center_page.dart';
import '../../features/admin/leaves/presentation/pages/leave_approval_page.dart';
import '../../features/admin/leaves/presentation/pages/apply_leave_page.dart';
import '../../features/admin/calendar/presentation/pages/school_calendar_page.dart';
import '../../features/admin/reports/presentation/pages/mobile_reports_page.dart';
import '../../features/admin/audit_logs/presentation/pages/audit_logs_page.dart';
import '../../features/teacher/dashboard/presentation/pages/teacher_dashboard_page.dart';
import '../../features/staff/dashboard/presentation/pages/staff_dashboard_page.dart';
import 'route_guards.dart';
import 'route_names.dart';

class AppRouter {
  static GoRouter router(BuildContext context) {
    return GoRouter(
      initialLocation: RouteNames.splash,
      routes: [
        GoRoute(
          path: RouteNames.splash,
          builder: (context, state) => const SplashPage(),
        ),
        GoRoute(
          path: RouteNames.login,
          builder: (context, state) => const LoginPage(),
        ),
        GoRoute(
          path: RouteNames.privacyPolicy,
          builder: (context, state) => const PrivacyPolicyPage(),
        ),

        // Admin Routes
        ShellRoute(
          builder: (context, state, child) {
            return AdminNavigationShell(child: child);
          },
          routes: [
            GoRoute(
              path: RouteNames.adminDashboard,
              redirect: (context, state) => RouteGuards.checkAuth(context, state.uri.path, 'admin'),
              builder: (context, state) => const AdminDashboardPage(),
            ),
            GoRoute(
              path: RouteNames.adminStudents,
              redirect: (context, state) => RouteGuards.checkAuth(context, state.uri.path, 'admin'),
              builder: (context, state) => const AdminStudentsPage(),
            ),
            GoRoute(
              path: RouteNames.adminStudentCreate,
              redirect: (context, state) => RouteGuards.checkAuth(context, state.uri.path, 'admin'),
              builder: (context, state) => const AdminAddStudentPage(),
            ),
            GoRoute(
              path: '/admin/students/:id',
              redirect: (context, state) => RouteGuards.checkAuth(context, state.uri.path, 'admin'),
              builder: (context, state) {
                final studentId = state.pathParameters['id'] ?? '';
                return StudentDetailsPage(studentId: studentId);
              },
            ),
            GoRoute(
              path: RouteNames.adminTeachers,
              redirect: (context, state) => RouteGuards.checkAuth(context, state.uri.path, 'admin'),
              builder: (context, state) => const AdminTeachersPage(),
            ),
            GoRoute(
              path: RouteNames.adminStaff,
              redirect: (context, state) => RouteGuards.checkAuth(context, state.uri.path, 'admin'),
              builder: (context, state) => const AdminStaffPage(),
            ),
            GoRoute(
              path: RouteNames.adminAcademics,
              redirect: (context, state) => RouteGuards.checkAuth(context, state.uri.path, 'admin'),
              builder: (context, state) => const AcademicsManagementPage(),
            ),
            GoRoute(
              path: RouteNames.adminAttendance,
              redirect: (context, state) => RouteGuards.checkAuth(context, state.uri.path, 'admin'),
              builder: (context, state) => const AttendanceSummaryPage(),
            ),
            GoRoute(
              path: RouteNames.adminHomework,
              redirect: (context, state) => RouteGuards.checkAuth(context, state.uri.path, 'admin'),
              builder: (context, state) => const HomeworkManagementPage(isAdmin: true),
            ),
            GoRoute(
              path: RouteNames.adminExams,
              redirect: (context, state) => RouteGuards.checkAuth(context, state.uri.path, 'admin'),
              builder: (context, state) => const ExamManagementPage(isAdmin: true),
            ),
            GoRoute(
              path: RouteNames.adminMarks,
              redirect: (context, state) => RouteGuards.checkAuth(context, state.uri.path, 'admin'),
              builder: (context, state) => const MarksManagementPage(isAdmin: true),
            ),
            GoRoute(
              path: RouteNames.adminFees,
              redirect: (context, state) => RouteGuards.checkAuth(context, state.uri.path, 'admin'),
              builder: (context, state) => const FeesDashboardPage(isAdmin: true),
            ),
            GoRoute(
              path: RouteNames.adminSalary,
              redirect: (context, state) => RouteGuards.checkAuth(context, state.uri.path, 'admin'),
              builder: (context, state) => const AdminSalaryPage(),
            ),
            GoRoute(
              path: RouteNames.adminNotices,
              redirect: (context, state) => RouteGuards.checkAuth(context, state.uri.path, 'admin'),
              builder: (context, state) => const NoticeBoardPage(isAdmin: true),
            ),
            GoRoute(
              path: RouteNames.adminNotifications,
              redirect: (context, state) => RouteGuards.checkAuth(context, state.uri.path, 'admin'),
              builder: (context, state) => const NotificationCenterPage(),
            ),
            GoRoute(
              path: RouteNames.adminLeaves,
              redirect: (context, state) => RouteGuards.checkAuth(context, state.uri.path, 'admin'),
              builder: (context, state) => const LeaveApprovalPage(),
            ),
            GoRoute(
              path: RouteNames.adminCalendar,
              redirect: (context, state) => RouteGuards.checkAuth(context, state.uri.path, 'admin'),
              builder: (context, state) => const SchoolCalendarPage(),
            ),
            GoRoute(
              path: RouteNames.adminReports,
              redirect: (context, state) => RouteGuards.checkAuth(context, state.uri.path, 'admin'),
              builder: (context, state) => const MobileReportsPage(),
            ),
            GoRoute(
              path: RouteNames.adminAuditLogs,
              redirect: (context, state) => RouteGuards.checkAuth(context, state.uri.path, 'admin'),
              builder: (context, state) => const AuditLogsPage(),
            ),
          ],
        ),

        // Teacher Routes
        ShellRoute(
          builder: (context, state, child) {
            return TeacherNavigationShell(child: child);
          },
          routes: [
            GoRoute(
              path: RouteNames.teacherDashboard,
              redirect: (context, state) => RouteGuards.checkAuth(context, state.uri.path, 'teacher'),
              builder: (context, state) => const TeacherDashboardPage(),
            ),
            GoRoute(
              path: RouteNames.teacherClasses,
              redirect: (context, state) => RouteGuards.checkAuth(context, state.uri.path, 'teacher'),
              builder: (context, state) => const AcademicsManagementPage(isTeacher: true),
            ),
            GoRoute(
              path: RouteNames.teacherStudents,
              redirect: (context, state) => RouteGuards.checkAuth(context, state.uri.path, 'teacher'),
              builder: (context, state) => const AdminStudentsPage(isTeacher: true),
            ),
            GoRoute(
              path: RouteNames.teacherAttendance,
              redirect: (context, state) => RouteGuards.checkAuth(context, state.uri.path, 'teacher'),
              builder: (context, state) => const MarkAttendancePage(),
            ),
            GoRoute(
              path: RouteNames.teacherHomework,
              redirect: (context, state) => RouteGuards.checkAuth(context, state.uri.path, 'teacher'),
              builder: (context, state) => const HomeworkManagementPage(isTeacher: true),
            ),
            GoRoute(
              path: RouteNames.teacherExams,
              redirect: (context, state) => RouteGuards.checkAuth(context, state.uri.path, 'teacher'),
              builder: (context, state) => const ExamManagementPage(isTeacher: true),
            ),
            GoRoute(
              path: RouteNames.teacherMarks,
              redirect: (context, state) => RouteGuards.checkAuth(context, state.uri.path, 'teacher'),
              builder: (context, state) => const MarksManagementPage(isTeacher: true),
            ),
            GoRoute(
              path: RouteNames.teacherLeaves,
              redirect: (context, state) => RouteGuards.checkAuth(context, state.uri.path, 'teacher'),
              builder: (context, state) => const ApplyLeavePage(),
            ),
            GoRoute(
              path: RouteNames.teacherSalary,
              redirect: (context, state) => RouteGuards.checkAuth(context, state.uri.path, 'teacher'),
              builder: (context, state) => const TeacherSalaryPage(),
            ),
            GoRoute(
              path: RouteNames.teacherNotices,
              redirect: (context, state) => RouteGuards.checkAuth(context, state.uri.path, 'teacher'),
              builder: (context, state) => const NoticeBoardPage(isTeacher: true),
            ),
            GoRoute(
              path: RouteNames.teacherNotifications,
              redirect: (context, state) => RouteGuards.checkAuth(context, state.uri.path, 'teacher'),
              builder: (context, state) => const NotificationCenterPage(),
            ),
          ],
        ),

        // Staff Routes
        ShellRoute(
          builder: (context, state, child) {
            return StaffNavigationShell(child: child);
          },
          routes: [
            GoRoute(
              path: RouteNames.staffDashboard,
              redirect: (context, state) => RouteGuards.checkAuth(context, state.uri.path, 'staff'),
              builder: (context, state) => const StaffDashboardPage(),
            ),
            GoRoute(
              path: RouteNames.staffStudents,
              redirect: (context, state) => RouteGuards.checkAuth(context, state.uri.path, 'staff'),
              builder: (context, state) => const AdminStudentsPage(isStaff: true),
            ),
            GoRoute(
              path: RouteNames.staffAdmissions,
              redirect: (context, state) => RouteGuards.checkAuth(context, state.uri.path, 'staff'),
              builder: (context, state) => const AdminAddStudentPage(isStaff: true),
            ),
            GoRoute(
              path: RouteNames.staffFees,
              redirect: (context, state) => RouteGuards.checkAuth(context, state.uri.path, 'staff'),
              builder: (context, state) => const FeesDashboardPage(isStaff: true),
            ),
            GoRoute(
              path: RouteNames.staffAttendance,
              redirect: (context, state) => RouteGuards.checkAuth(context, state.uri.path, 'staff'),
              builder: (context, state) => const AttendanceSummaryPage(isStaff: true),
            ),
            GoRoute(
              path: RouteNames.staffNotices,
              redirect: (context, state) => RouteGuards.checkAuth(context, state.uri.path, 'staff'),
              builder: (context, state) => const NoticeBoardPage(isStaff: true),
            ),
            GoRoute(
              path: RouteNames.staffReports,
              redirect: (context, state) => RouteGuards.checkAuth(context, state.uri.path, 'staff'),
              builder: (context, state) => const MobileReportsPage(isStaff: true),
            ),
            GoRoute(
              path: RouteNames.staffLeaves,
              redirect: (context, state) => RouteGuards.checkAuth(context, state.uri.path, 'staff'),
              builder: (context, state) => const ApplyLeavePage(isStaff: true),
            ),
            GoRoute(
              path: RouteNames.staffNotifications,
              redirect: (context, state) => RouteGuards.checkAuth(context, state.uri.path, 'staff'),
              builder: (context, state) => const NotificationCenterPage(),
            ),
          ],
        ),

        // Principal Routes (Academics Division only)
        ShellRoute(
          builder: (context, state, child) {
            return PrincipalNavigationShell(child: child);
          },
          routes: [
            GoRoute(
              path: RouteNames.principalAcademics,
              redirect: (context, state) => RouteGuards.checkAuth(context, state.uri.path, 'principal'),
              builder: (context, state) => const AcademicsManagementPage(),
            ),
          ],
        ),
      ],
    );
  }
}
