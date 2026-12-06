import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../data/dummy/dummy_models.dart';
import '../../../../../data/dummy/school_repository.dart';

// States
abstract class DirectoryState extends Equatable {
  const DirectoryState();
  @override
  List<Object?> get props => [];
}

class DirectoryInitial extends DirectoryState {}
class DirectoryLoading extends DirectoryState {}
class DirectoryLoaded extends DirectoryState {
  final List<Student> students;
  final List<Teacher> teachers;
  final List<Staff> staffList;
  final List<ClassEntity> classes;
  final List<SubjectEntity> subjects;

  const DirectoryLoaded({
    required this.students,
    required this.teachers,
    required this.staffList,
    required this.classes,
    required this.subjects,
  });

  @override
  List<Object?> get props => [students, teachers, staffList, classes, subjects];
}
class DirectoryFailure extends DirectoryState {
  final String message;
  const DirectoryFailure(this.message);
  @override
  List<Object?> get props => [message];
}

// Cubit
class DirectoryCubit extends Cubit<DirectoryState> {
  final SchoolRepository _repository;

  DirectoryCubit(this._repository) : super(DirectoryInitial());

  Future<void> loadAllData() async {
    emit(DirectoryLoading());
    try {
      final st = await _repository.getStudents();
      final tc = await _repository.getTeachers();
      final sf = await _repository.getStaffList();
      final cl = await _repository.getClasses();
      final sb = await _repository.getSubjects();
      emit(DirectoryLoaded(
        students: st,
        teachers: tc,
        staffList: sf,
        classes: cl,
        subjects: sb,
      ));
    } catch (e) {
      emit(DirectoryFailure(e.toString()));
    }
  }

  Future<void> addStudent(Student student) async {
    try {
      await _repository.createStudent(student);
      await loadAllData();
    } catch (e) {
      emit(DirectoryFailure(e.toString()));
    }
  }

  Future<void> deleteStudent(String id) async {
    try {
      await _repository.deleteStudent(id);
      await loadAllData();
    } catch (e) {
      emit(DirectoryFailure(e.toString()));
    }
  }

  Future<void> assignTeacher(Teacher teacher) async {
    try {
      await _repository.updateTeacher(teacher);
      await loadAllData();
    } catch (e) {
      emit(DirectoryFailure(e.toString()));
    }
  }
}
