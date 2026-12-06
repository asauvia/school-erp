import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/dummy/dummy_models.dart';
import '../../../data/dummy/school_repository.dart';

// ─── States ──────────────────────────────────────────────────────────────────

abstract class TeachingState extends Equatable {
  const TeachingState();
  @override
  List<Object?> get props => [];
}

class TeachingInitial extends TeachingState {}
class TeachingLoading extends TeachingState {}
class TeachingFailure extends TeachingState {
  final String message;
  const TeachingFailure(this.message);
  @override
  List<Object?> get props => [message];
}

class TeachingLoaded extends TeachingState {
  final List<Student> students;
  final List<ClassEntity> classes;
  final List<SubjectEntity> subjects;
  final List<Homework> homeworks;
  final List<Exam> exams;
  final List<Mark> marks;
  final List<Attendance> todayAttendance;

  const TeachingLoaded({
    required this.students,
    required this.classes,
    required this.subjects,
    required this.homeworks,
    required this.exams,
    required this.marks,
    required this.todayAttendance,
  });

  @override
  List<Object?> get props =>
      [students, classes, subjects, homeworks, exams, marks, todayAttendance];

  TeachingLoaded copyWith({
    List<Student>? students,
    List<ClassEntity>? classes,
    List<SubjectEntity>? subjects,
    List<Homework>? homeworks,
    List<Exam>? exams,
    List<Mark>? marks,
    List<Attendance>? todayAttendance,
  }) {
    return TeachingLoaded(
      students: students ?? this.students,
      classes: classes ?? this.classes,
      subjects: subjects ?? this.subjects,
      homeworks: homeworks ?? this.homeworks,
      exams: exams ?? this.exams,
      marks: marks ?? this.marks,
      todayAttendance: todayAttendance ?? this.todayAttendance,
    );
  }
}

// ─── Cubit ───────────────────────────────────────────────────────────────────

class TeachingCubit extends Cubit<TeachingState> {
  final SchoolRepository _repo;

  TeachingCubit(this._repo) : super(TeachingInitial());

  Future<void> loadAll() async {
    emit(TeachingLoading());
    try {
      final results = await Future.wait([
        _repo.getStudents(),
        _repo.getClasses(),
        _repo.getSubjects(),
        _repo.getHomeworks(),
        _repo.getExams(),
        _repo.getMarks(),
        _repo.getAttendance('Class 8', 'A', DateTime.now()),
      ]);
      emit(TeachingLoaded(
        students: results[0] as List<Student>,
        classes: results[1] as List<ClassEntity>,
        subjects: results[2] as List<SubjectEntity>,
        homeworks: results[3] as List<Homework>,
        exams: results[4] as List<Exam>,
        marks: results[5] as List<Mark>,
        todayAttendance: results[6] as List<Attendance>,
      ));
    } catch (e) {
      emit(TeachingFailure(e.toString()));
    }
  }

  // ── Attendance ────────────────────────────────────────────────────────────

  Future<void> submitAttendance(List<Attendance> records) async {
    final prev = state;
    try {
      await _repo.submitAttendance(records);
      if (prev is TeachingLoaded) {
        emit(prev.copyWith(todayAttendance: records));
      }
    } catch (e) {
      emit(TeachingFailure(e.toString()));
    }
  }

  // ── Homework ──────────────────────────────────────────────────────────────

  Future<void> createHomework(Homework hw) async {
    try {
      await _repo.createHomework(hw);
      await _refreshHomeworks();
    } catch (e) {
      emit(TeachingFailure(e.toString()));
    }
  }

  Future<void> updateHomework(Homework hw) async {
    try {
      await _repo.updateHomework(hw);
      await _refreshHomeworks();
    } catch (e) {
      emit(TeachingFailure(e.toString()));
    }
  }

  Future<void> _refreshHomeworks() async {
    if (state is TeachingLoaded) {
      final hws = await _repo.getHomeworks();
      emit((state as TeachingLoaded).copyWith(homeworks: hws));
    }
  }

  // ── Exams ─────────────────────────────────────────────────────────────────

  Future<void> createExam(Exam exam) async {
    try {
      await _repo.createExam(exam);
      if (state is TeachingLoaded) {
        final exams = await _repo.getExams();
        emit((state as TeachingLoaded).copyWith(exams: exams));
      }
    } catch (e) {
      emit(TeachingFailure(e.toString()));
    }
  }

  // ── Marks ─────────────────────────────────────────────────────────────────

  Future<void> saveMarks(List<Mark> marksList) async {
    try {
      await _repo.saveMarks(marksList);
      if (state is TeachingLoaded) {
        final marks = await _repo.getMarks();
        emit((state as TeachingLoaded).copyWith(marks: marks));
      }
    } catch (e) {
      emit(TeachingFailure(e.toString()));
    }
  }
}
