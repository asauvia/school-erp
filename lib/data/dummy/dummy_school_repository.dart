import 'dummy_models.dart';
import 'local_database.dart';
import 'school_repository.dart';

class DummySchoolRepository implements SchoolRepository {
  final LocalDatabase _db = LocalDatabase();

  // Simulating API latency of 400ms
  Future<void> _delay() => Future.delayed(const Duration(milliseconds: 400));

  @override
  Future<List<Student>> getStudents() async {
    await _delay();
    return List.from(_db.students);
  }

  @override
  Future<Student> createStudent(Student student) async {
    await _delay();
    _db.students.add(student);
    await addAuditLog('System', 'Added student: ${student.name} (${student.id})');
    return student;
  }

  @override
  Future<Student> updateStudent(Student student) async {
    await _delay();
    final idx = _db.students.indexWhere((element) => element.id == student.id);
    if (idx != -1) {
      _db.students[idx] = student;
    }
    await addAuditLog('System', 'Updated student details: ${student.name}');
    return student;
  }

  @override
  Future<void> deleteStudent(String id) async {
    await _delay();
    _db.students.removeWhere((element) => element.id == id);
    await addAuditLog('System', 'Deleted student ID: $id');
  }

  @override
  Future<List<Teacher>> getTeachers() async {
    await _delay();
    return List.from(_db.teachers);
  }

  @override
  Future<Teacher> createTeacher(Teacher teacher) async {
    await _delay();
    _db.teachers.add(teacher);
    await addAuditLog('System', 'Added teacher: ${teacher.name}');
    return teacher;
  }

  @override
  Future<Teacher> updateTeacher(Teacher teacher) async {
    await _delay();
    final idx = _db.teachers.indexWhere((element) => element.id == teacher.id);
    if (idx != -1) {
      _db.teachers[idx] = teacher;
    }
    await addAuditLog('System', 'Updated teacher assignment/profile: ${teacher.name}');
    return teacher;
  }

  @override
  Future<void> deleteTeacher(String id) async {
    await _delay();
    _db.teachers.removeWhere((element) => element.id == id);
    await addAuditLog('System', 'Deleted teacher ID: $id');
  }

  @override
  Future<List<Staff>> getStaffList() async {
    await _delay();
    return List.from(_db.staffList);
  }

  @override
  Future<Staff> createStaff(Staff staff) async {
    await _delay();
    _db.staffList.add(staff);
    await addAuditLog('System', 'Added staff: ${staff.name}');
    return staff;
  }

  @override
  Future<Staff> updateStaff(Staff staff) async {
    await _delay();
    final idx = _db.staffList.indexWhere((element) => element.id == staff.id);
    if (idx != -1) {
      _db.staffList[idx] = staff;
    }
    await addAuditLog('System', 'Updated permissions/details for staff: ${staff.name}');
    return staff;
  }

  @override
  Future<void> deleteStaff(String id) async {
    await _delay();
    _db.staffList.removeWhere((element) => element.id == id);
    await addAuditLog('System', 'Deleted staff member ID: $id');
  }

  @override
  Future<List<ClassEntity>> getClasses() async {
    await _delay();
    return List.from(_db.classes);
  }

  @override
  Future<ClassEntity> createClass(ClassEntity classEntity) async {
    await _delay();
    _db.classes.add(classEntity);
    await addAuditLog('Principal/Admin', 'Created class: ${classEntity.name}');
    return classEntity;
  }

  @override
  Future<ClassEntity> updateClass(ClassEntity classEntity) async {
    await _delay();
    final idx = _db.classes.indexWhere((c) => c.id == classEntity.id);
    if (idx != -1) {
      _db.classes[idx] = classEntity;
    }
    await addAuditLog('Principal/Admin', 'Updated class: ${classEntity.name}');
    return classEntity;
  }

  @override
  Future<List<SubjectEntity>> getSubjects() async {
    await _delay();
    return List.from(_db.subjects);
  }

  @override
  Future<SubjectEntity> createSubject(SubjectEntity subjectEntity) async {
    await _delay();
    _db.subjects.add(subjectEntity);
    await addAuditLog('Principal/Admin', 'Created subject: ${subjectEntity.name} (${subjectEntity.code})');
    return subjectEntity;
  }

  @override
  Future<SubjectEntity> updateSubject(SubjectEntity subjectEntity) async {
    await _delay();
    final idx = _db.subjects.indexWhere((s) => s.id == subjectEntity.id);
    if (idx != -1) {
      _db.subjects[idx] = subjectEntity;
    }
    await addAuditLog('Principal/Admin', 'Updated subject: ${subjectEntity.name} (${subjectEntity.code})');
    return subjectEntity;
  }

  @override
  Future<List<Attendance>> getAttendance(String className, String section, DateTime date) async {
    await _delay();
    // Return saved records matching layout context
    return _db.attendanceRecords.where((element) => 
      element.date.year == date.year && 
      element.date.month == date.month && 
      element.date.day == date.day
    ).toList();
  }

  @override
  Future<void> submitAttendance(List<Attendance> records) async {
    await _delay();
    for (var rec in records) {
      _db.attendanceRecords.removeWhere((element) => 
        element.studentId == rec.studentId && 
        element.date.year == rec.date.year && 
        element.date.month == rec.date.month && 
        element.date.day == rec.date.day
      );
      _db.attendanceRecords.add(rec);
    }
    await addAuditLog('System', 'Submitted attendance records for ${records.length} students.');
  }

  @override
  Future<List<Homework>> getHomeworks() async {
    await _delay();
    return List.from(_db.homeworks);
  }

  @override
  Future<Homework> createHomework(Homework homework) async {
    await _delay();
    _db.homeworks.add(homework);
    await addAuditLog('System', 'Created Homework: ${homework.title}');
    return homework;
  }

  @override
  Future<Homework> updateHomework(Homework homework) async {
    await _delay();
    final idx = _db.homeworks.indexWhere((e) => e.id == homework.id);
    if (idx != -1) {
      _db.homeworks[idx] = homework;
    }
    return homework;
  }

  @override
  Future<List<Exam>> getExams() async {
    await _delay();
    return List.from(_db.exams);
  }

  @override
  Future<Exam> createExam(Exam exam) async {
    await _delay();
    _db.exams.add(exam);
    await addAuditLog('System', 'Created exam schedule: ${exam.name}');
    return exam;
  }

  @override
  Future<List<Mark>> getMarks() async {
    await _delay();
    return List.from(_db.marks);
  }

  @override
  Future<void> saveMarks(List<Mark> marksList) async {
    await _delay();
    for (var mk in marksList) {
      _db.marks.removeWhere((e) => e.studentId == mk.studentId && e.examId == mk.examId && e.subject == mk.subject);
      _db.marks.add(mk);
    }
    await addAuditLog('System', 'Entered exam marks for ${marksList.length} subjects/students.');
  }

  @override
  Future<List<Fee>> getFees() async {
    await _delay();
    return List.from(_db.fees);
  }

  @override
  Future<Fee> recordPayment(Fee payment) async {
    await _delay();
    _db.fees.add(payment);
    await addAuditLog('System', 'Fee payment recorded: ₹${payment.amount}');
    return payment;
  }

  @override
  Future<List<Notice>> getNotices() async {
    await _delay();
    return List.from(_db.notices);
  }

  @override
  Future<Notice> createNotice(Notice notice) async {
    await _delay();
    _db.notices.insert(0, notice);
    await addAuditLog('System', 'Published new notice: ${notice.title}');
    return notice;
  }

  @override
  Future<List<Leave>> getLeaves() async {
    await _delay();
    return List.from(_db.leaves);
  }

  @override
  Future<Leave> applyLeave(Leave leave) async {
    await _delay();
    _db.leaves.insert(0, leave);
    await addAuditLog(leave.userName, 'Applied for Leave type: ${leave.leaveType}');
    return leave;
  }

  @override
  Future<Leave> updateLeaveStatus(String id, String status) async {
    await _delay();
    final idx = _db.leaves.indexWhere((element) => element.id == id);
    if (idx != -1) {
      final updated = _db.leaves[idx].copyWith(status: status);
      _db.leaves[idx] = updated;
      await addAuditLog('System', 'Leave ID: $id status updated to: $status');
      return updated;
    }
    throw Exception('Leave Request not found');
  }

  @override
  Future<List<TeacherSalary>> getTeacherSalaries() async {
    await _delay();
    return List.from(_db.teacherSalaries);
  }

  @override
  Future<TeacherSalary> createTeacherSalary(TeacherSalary salary) async {
    await _delay();
    _db.teacherSalaries.insert(0, salary);
    await addAuditLog(
      'Admin',
      'Generated salary for ${salary.teacherName} (${salary.month}): ₹${salary.netSalary.toStringAsFixed(0)}',
    );
    return salary;
  }

  @override
  Future<TeacherSalary> updateTeacherSalary(TeacherSalary salary) async {
    await _delay();
    final idx = _db.teacherSalaries.indexWhere((element) => element.id == salary.id);
    if (idx != -1) {
      _db.teacherSalaries[idx] = salary;
      await addAuditLog(
        'Admin',
        'Updated salary for ${salary.teacherName} (${salary.month}) -> ${salary.status}',
      );
      return salary;
    }
    throw Exception('Salary record not found');
  }

  @override
  Future<List<AuditLog>> getAuditLogs() async {
    await _delay();
    return List.from(_db.auditLogs);
  }

  @override
  Future<void> addAuditLog(String user, String action) async {
    _db.auditLogs.insert(
      0,
      AuditLog(
        id: 'AL${DateTime.now().millisecondsSinceEpoch}',
        user: user,
        action: action,
        timestamp: DateTime.now(),
      ),
    );
  }
}
