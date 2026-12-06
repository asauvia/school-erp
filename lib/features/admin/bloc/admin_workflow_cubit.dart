import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/dummy/dummy_models.dart';
import '../../../data/dummy/school_repository.dart';

// States
abstract class AdminWorkflowState extends Equatable {
  const AdminWorkflowState();
  @override
  List<Object?> get props => [];
}

class AdminWorkflowInitial extends AdminWorkflowState {}
class AdminWorkflowLoading extends AdminWorkflowState {}
class AdminWorkflowLoaded extends AdminWorkflowState {
  final List<Fee> fees;
  final List<Notice> notices;
  final List<Leave> leaves;
  final List<TeacherSalary> salaries;

  const AdminWorkflowLoaded({
    required this.fees,
    required this.notices,
    required this.leaves,
    this.salaries = const [],
  });

  @override
  List<Object?> get props => [fees, notices, leaves, salaries];

  AdminWorkflowLoaded copyWith({
    List<Fee>? fees,
    List<Notice>? notices,
    List<Leave>? leaves,
    List<TeacherSalary>? salaries,
  }) {
    return AdminWorkflowLoaded(
      fees: fees ?? this.fees,
      notices: notices ?? this.notices,
      leaves: leaves ?? this.leaves,
      salaries: salaries ?? this.salaries,
    );
  }
}
class AdminWorkflowFailure extends AdminWorkflowState {
  final String message;
  const AdminWorkflowFailure(this.message);
  @override
  List<Object?> get props => [message];
}

// Cubit
class AdminWorkflowCubit extends Cubit<AdminWorkflowState> {
  final SchoolRepository _repo;

  AdminWorkflowCubit(this._repo) : super(AdminWorkflowInitial());

  Future<void> loadAll() async {
    emit(AdminWorkflowLoading());
    try {
      final feesList = await _repo.getFees();
      final noticesList = await _repo.getNotices();
      final leavesList = await _repo.getLeaves();
      final salariesList = await _repo.getTeacherSalaries();
      emit(AdminWorkflowLoaded(
        fees: feesList,
        notices: noticesList,
        leaves: leavesList,
        salaries: salariesList,
      ));
    } catch (e) {
      emit(AdminWorkflowFailure(e.toString()));
    }
  }

  // Fees
  Future<void> recordPayment(Fee payment) async {
    try {
      await _repo.recordPayment(payment);
      if (state is AdminWorkflowLoaded) {
        final current = state as AdminWorkflowLoaded;
        final updatedFees = List<Fee>.from(current.fees)..add(payment);
        emit(current.copyWith(fees: updatedFees));
      }
    } catch (e) {
      emit(AdminWorkflowFailure(e.toString()));
    }
  }

  // Notices
  Future<void> createNotice(Notice notice) async {
    try {
      await _repo.createNotice(notice);
      if (state is AdminWorkflowLoaded) {
        final current = state as AdminWorkflowLoaded;
        final updatedNotices = List<Notice>.from(current.notices)..insert(0, notice);
        emit(current.copyWith(notices: updatedNotices));
      }
    } catch (e) {
      emit(AdminWorkflowFailure(e.toString()));
    }
  }

  // Leaves
  Future<void> updateLeaveStatus(String id, String status) async {
    try {
      await _repo.updateLeaveStatus(id, status);
      if (state is AdminWorkflowLoaded) {
        final current = state as AdminWorkflowLoaded;
        final updatedLeaves = current.leaves.map((l) {
          return l.id == id ? l.copyWith(status: status) : l;
        }).toList();
        emit(current.copyWith(leaves: updatedLeaves));
      }
    } catch (e) {
      emit(AdminWorkflowFailure(e.toString()));
    }
  }

  Future<void> applyLeave(Leave leave) async {
    try {
      await _repo.applyLeave(leave);
      if (state is AdminWorkflowLoaded) {
        final current = state as AdminWorkflowLoaded;
        final updatedLeaves = List<Leave>.from(current.leaves)..insert(0, leave);
        emit(current.copyWith(leaves: updatedLeaves));
      }
    } catch (e) {
      emit(AdminWorkflowFailure(e.toString()));
    }
  }

  // Teacher Salaries
  Future<bool> createTeacherSalary(TeacherSalary salary) async {
    try {
      if (state is AdminWorkflowLoaded) {
        final current = state as AdminWorkflowLoaded;
        final isDuplicate = current.salaries.any(
          (s) =>
              s.teacherId == salary.teacherId &&
              s.month.trim().toLowerCase() == salary.month.trim().toLowerCase(),
        );
        if (isDuplicate) {
          return false;
        }
        await _repo.createTeacherSalary(salary);
        final updatedSalaries = List<TeacherSalary>.from(current.salaries)..insert(0, salary);
        emit(current.copyWith(salaries: updatedSalaries));
        return true;
      }
      await _repo.createTeacherSalary(salary);
      return true;
    } catch (e) {
      emit(AdminWorkflowFailure(e.toString()));
      return false;
    }
  }

  Future<int> processUpcomingMonthSalaries({
    required String month,
    required List<Teacher> selectedTeachers,
    required double basicSalary,
    required double allowances,
    required double deductions,
    required String paymentMode,
    required bool generateSlips,
  }) async {
    if (state is! AdminWorkflowLoaded) return 0;
    final current = state as AdminWorkflowLoaded;
    int createdCount = 0;
    final List<TeacherSalary> newlyAdded = [];

    for (final teacher in selectedTeachers) {
      final exists = current.salaries.any(
        (s) =>
            s.teacherId == teacher.id &&
            s.month.trim().toLowerCase() == month.trim().toLowerCase(),
      );
      if (exists) continue;

      final salary = TeacherSalary(
        id: 'SAL${DateTime.now().millisecondsSinceEpoch}_${teacher.id}',
        teacherId: teacher.id,
        teacherName: teacher.name,
        designation: teacher.designation,
        month: month,
        basicSalary: basicSalary,
        allowances: allowances,
        deductions: deductions,
        status: 'Pending',
        paymentMode: paymentMode,
        slipGenerated: generateSlips,
        remarks: 'Upcoming month payroll ($month)',
      );
      await _repo.createTeacherSalary(salary);
      newlyAdded.add(salary);
      createdCount++;
    }

    if (newlyAdded.isNotEmpty) {
      emit(current.copyWith(salaries: [...newlyAdded, ...current.salaries]));
    }
    return createdCount;
  }

  Future<void> updateTeacherSalary(TeacherSalary salary) async {
    try {
      final updated = await _repo.updateTeacherSalary(salary);
      if (state is AdminWorkflowLoaded) {
        final current = state as AdminWorkflowLoaded;
        final updatedSalaries = current.salaries.map((s) {
          return s.id == updated.id ? updated : s;
        }).toList();
        emit(current.copyWith(salaries: updatedSalaries));
      }
    } catch (e) {
      emit(AdminWorkflowFailure(e.toString()));
    }
  }
}
