import '../../data/dummy/dummy_models.dart';
import '../../data/dummy/school_repository.dart';
import 'package:dio/dio.dart';
import '../../core/network/dio_client.dart';

class ApiSchoolRepository implements SchoolRepository {
  final DioClient _dioClient;

  ApiSchoolRepository(this._dioClient);

  Dio get _dio => _dioClient.dio;

  @override
  Future<List<Student>> getStudents() async {
    try {
      final response = await _dio.get('/students');
      if (response.statusCode == 200) {
        final list = response.data as List;
        // In real backend, map json to model: return list.map((e) => Student.fromJson(e)).toList();
        return [];
      }
      throw Exception('Failed to load students');
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<Student> createStudent(Student student) async {
    try {
      final response = await _dio.post('/students', data: {
        'name': student.name,
        'gender': student.gender,
        'className': student.className,
        'section': student.section,
      });
      if (response.statusCode == 201) {
        return student;
      }
      throw Exception('Failed to create student');
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<Student> updateStudent(Student student) async {
    await _dio.put('/students/${student.id}');
    return student;
  }

  @override
  Future<void> deleteStudent(String id) async {
    await _dio.delete('/students/$id');
  }

  @override
  Future<List<Teacher>> getTeachers() async => [];

  @override
  Future<Teacher> createTeacher(Teacher teacher) async => teacher;

  @override
  Future<Teacher> updateTeacher(Teacher teacher) async => teacher;

  @override
  Future<void> deleteTeacher(String id) async {}

  @override
  Future<List<Staff>> getStaffList() async => [];

  @override
  Future<Staff> createStaff(Staff staff) async => staff;

  @override
  Future<Staff> updateStaff(Staff staff) async => staff;

  @override
  Future<void> deleteStaff(String id) async {}

  @override
  Future<List<ClassEntity>> getClasses() async => [];

  @override
  Future<ClassEntity> createClass(ClassEntity classEntity) async => classEntity;

  @override
  Future<ClassEntity> updateClass(ClassEntity classEntity) async => classEntity;

  @override
  Future<List<SubjectEntity>> getSubjects() async => [];

  @override
  Future<SubjectEntity> createSubject(SubjectEntity subjectEntity) async => subjectEntity;

  @override
  Future<SubjectEntity> updateSubject(SubjectEntity subjectEntity) async => subjectEntity;

  @override
  Future<List<Attendance>> getAttendance(String className, String section, DateTime date) async => [];

  @override
  Future<void> submitAttendance(List<Attendance> records) async {}

  @override
  Future<List<Homework>> getHomeworks() async => [];

  @override
  Future<Homework> createHomework(Homework homework) async => homework;

  @override
  Future<Homework> updateHomework(Homework homework) async => homework;

  @override
  Future<List<Exam>> getExams() async => [];

  @override
  Future<Exam> createExam(Exam exam) async => exam;

  @override
  Future<List<Mark>> getMarks() async => [];

  @override
  Future<void> saveMarks(List<Mark> marksList) async {}

  @override
  Future<List<Fee>> getFees() async => [];

  @override
  Future<Fee> recordPayment(Fee payment) async => payment;

  @override
  Future<List<Notice>> getNotices() async => [];

  @override
  Future<Notice> createNotice(Notice notice) async => notice;

  @override
  Future<List<Leave>> getLeaves() async => [];

  @override
  Future<Leave> applyLeave(Leave leave) async => leave;

  @override
  Future<Leave> updateLeaveStatus(String id, String status) async {
    throw UnimplementedError();
  }

  @override
  Future<List<TeacherSalary>> getTeacherSalaries() async => [];

  @override
  Future<TeacherSalary> createTeacherSalary(TeacherSalary salary) async => salary;

  @override
  Future<TeacherSalary> updateTeacherSalary(TeacherSalary salary) async => salary;

  @override
  Future<List<AuditLog>> getAuditLogs() async => [];

  @override
  Future<void> addAuditLog(String user, String action) async {}
}
