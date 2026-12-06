import 'dummy_models.dart';

abstract class SchoolRepository {
  Future<List<Student>> getStudents();
  Future<Student> createStudent(Student student);
  Future<Student> updateStudent(Student student);
  Future<void> deleteStudent(String id);

  Future<List<Teacher>> getTeachers();
  Future<Teacher> createTeacher(Teacher teacher);
  Future<Teacher> updateTeacher(Teacher teacher);
  Future<void> deleteTeacher(String id);

  Future<List<Staff>> getStaffList();
  Future<Staff> createStaff(Staff staff);
  Future<Staff> updateStaff(Staff staff);
  Future<void> deleteStaff(String id);

  Future<List<ClassEntity>> getClasses();
  Future<ClassEntity> createClass(ClassEntity classEntity);
  Future<ClassEntity> updateClass(ClassEntity classEntity);
  Future<List<SubjectEntity>> getSubjects();
  Future<SubjectEntity> createSubject(SubjectEntity subjectEntity);
  Future<SubjectEntity> updateSubject(SubjectEntity subjectEntity);
  
  Future<List<Attendance>> getAttendance(String className, String section, DateTime date);
  Future<void> submitAttendance(List<Attendance> records);

  Future<List<Homework>> getHomeworks();
  Future<Homework> createHomework(Homework homework);
  Future<Homework> updateHomework(Homework homework);

  Future<List<Exam>> getExams();
  Future<Exam> createExam(Exam exam);

  Future<List<Mark>> getMarks();
  Future<void> saveMarks(List<Mark> marksList);

  Future<List<Fee>> getFees();
  Future<Fee> recordPayment(Fee payment);

  Future<List<Notice>> getNotices();
  Future<Notice> createNotice(Notice notice);

  Future<List<Leave>> getLeaves();
  Future<Leave> applyLeave(Leave leave);
  Future<Leave> updateLeaveStatus(String id, String status);

  Future<List<TeacherSalary>> getTeacherSalaries();
  Future<TeacherSalary> createTeacherSalary(TeacherSalary salary);
  Future<TeacherSalary> updateTeacherSalary(TeacherSalary salary);

  Future<List<AuditLog>> getAuditLogs();
  Future<void> addAuditLog(String user, String action);
}
