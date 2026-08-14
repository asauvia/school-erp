import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../data/dummy/dummy_models.dart';
import '../../../../../data/dummy/school_repository.dart';

// States
abstract class DashboardState extends Equatable {
  const DashboardState();
  @override
  List<Object?> get props => [];
}

class DashboardInitial extends DashboardState {}
class DashboardLoading extends DashboardState {}
class DashboardLoaded extends DashboardState {
  final List<Student> students;
  final List<Teacher> teachers;
  final List<Notice> notices;
  final double todayAttendanceRate;
  final double pendingFees;

  const DashboardLoaded({
    required this.students,
    required this.teachers,
    required this.notices,
    required this.todayAttendanceRate,
    required this.pendingFees,
  });

  @override
  List<Object?> get props => [students, teachers, notices, todayAttendanceRate, pendingFees];
}
class DashboardFailure extends DashboardState {
  final String error;
  const DashboardFailure(this.error);
  @override
  List<Object?> get props => [error];
}

// Cubit
class DashboardCubit extends Cubit<DashboardState> {
  final SchoolRepository _repository;

  DashboardCubit(this._repository) : super(DashboardInitial());

  Future<void> loadDashboardData() async {
    emit(DashboardLoading());
    try {
      final st = await _repository.getStudents();
      final tc = await _repository.getTeachers();
      final nt = await _repository.getNotices();
      
      emit(DashboardLoaded(
        students: st,
        teachers: tc,
        notices: nt,
        todayAttendanceRate: 94.2,
        pendingFees: 12.4, // In Lakhs
      ));
    } catch (e) {
      emit(DashboardFailure(e.toString()));
    }
  }
}
