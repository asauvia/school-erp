import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/dummy/dummy_models.dart';
import '../../../data/dummy/school_repository.dart';

// States
abstract class SystemUtilityState extends Equatable {
  const SystemUtilityState();
  @override
  List<Object?> get props => [];
}

class SystemUtilityInitial extends SystemUtilityState {}
class SystemUtilityLoading extends SystemUtilityState {}
class SystemUtilityLoaded extends SystemUtilityState {
  final List<AuditLog> auditLogs;
  final List<Notice> calendarEvents; // Calendar events reuse notices

  const SystemUtilityLoaded({
    required this.auditLogs,
    required this.calendarEvents,
  });

  @override
  List<Object?> get props => [auditLogs, calendarEvents];

  SystemUtilityLoaded copyWith({
    List<AuditLog>? auditLogs,
    List<Notice>? calendarEvents,
  }) {
    return SystemUtilityLoaded(
      auditLogs: auditLogs ?? this.auditLogs,
      calendarEvents: calendarEvents ?? this.calendarEvents,
    );
  }
}
class SystemUtilityFailure extends SystemUtilityState {
  final String message;
  const SystemUtilityFailure(this.message);
  @override
  List<Object?> get props => [message];
}

// Cubit
class SystemUtilityCubit extends Cubit<SystemUtilityState> {
  final SchoolRepository _repo;

  SystemUtilityCubit(this._repo) : super(SystemUtilityInitial());

  Future<void> loadSystemData() async {
    emit(SystemUtilityLoading());
    try {
      final logs = await _repo.getAuditLogs();
      final notices = await _repo.getNotices();
      // Filter notice categories suitable for calendar display
      final events = notices.where((n) => n.category == 'Holiday' || n.category == 'Event' || n.category == 'Exam').toList();
      emit(SystemUtilityLoaded(auditLogs: logs, calendarEvents: events));
    } catch (e) {
      emit(SystemUtilityFailure(e.toString()));
    }
  }

  Future<void> addSystemLog(String action) async {
    try {
      await _repo.addAuditLog('Admin User', action);
      if (state is SystemUtilityLoaded) {
        final logs = await _repo.getAuditLogs();
        emit((state as SystemUtilityLoaded).copyWith(auditLogs: logs));
      }
    } catch (e) {
      emit(SystemUtilityFailure(e.toString()));
    }
  }
}
