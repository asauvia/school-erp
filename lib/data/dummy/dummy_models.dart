
import 'package:equatable/equatable.dart';
export 'models/user_model.dart';
export 'models/student_model.dart';
export 'models/teacher_model.dart';
export 'models/teacher_salary_model.dart';
export 'models/staff_model.dart';

class ClassEntity extends Equatable {
  final String id;
  final String name; // e.g. "Class 8"
  final List<String> sections; // e.g. ["A", "B"]
  final List<String> subjects;

  const ClassEntity({
    required this.id,
    required this.name,
    required this.sections,
    required this.subjects,
  });

  @override
  List<Object?> get props => [id, name, sections, subjects];
}

class SubjectEntity extends Equatable {
  final String id;
  final String name;
  final String code;

  const SubjectEntity({
    required this.id,
    required this.name,
    required this.code,
  });

  @override
  List<Object?> get props => [id, name, code];
}

class Attendance extends Equatable {
  final String id;
  final String studentId;
  final DateTime date;
  final String status; // 'P', 'A', 'L', 'E'

  const Attendance({
    required this.id,
    required this.studentId,
    required this.date,
    required this.status,
  });

  @override
  List<Object?> get props => [id, studentId, date, status];
}

class Homework extends Equatable {
  final String id;
  final String title;
  final String description;
  final String subject;
  final String className;
  final String section;
  final DateTime dueDate;
  final String status; // 'Active', 'Completed', 'Overdue'
  final String? attachment;

  const Homework({
    required this.id,
    required this.title,
    required this.description,
    required this.subject,
    required this.className,
    required this.section,
    required this.dueDate,
    required this.status,
    this.attachment,
  });

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        subject,
        className,
        section,
        dueDate,
        status,
        attachment,
      ];

  Homework copyWith({
    String? id,
    String? title,
    String? description,
    String? subject,
    String? className,
    String? section,
    DateTime? dueDate,
    String? status,
    String? attachment,
  }) {
    return Homework(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      subject: subject ?? this.subject,
      className: className ?? this.className,
      section: section ?? this.section,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      attachment: attachment ?? this.attachment,
    );
  }
}

class Exam extends Equatable {
  final String id;
  final String name; // e.g. "Mid-Term Examination"
  final String className;
  final List<String> subjects;
  final DateTime date;
  final String status; // 'Upcoming', 'Ongoing', 'Completed'

  const Exam({
    required this.id,
    required this.name,
    required this.className,
    required this.subjects,
    required this.date,
    required this.status,
  });

  @override
  List<Object?> get props => [id, name, className, subjects, date, status];

  Exam copyWith({
    String? id,
    String? name,
    String? className,
    List<String>? subjects,
    DateTime? date,
    String? status,
  }) {
    return Exam(
      id: id ?? this.id,
      name: name ?? this.name,
      className: className ?? this.className,
      subjects: subjects ?? this.subjects,
      date: date ?? this.date,
      status: status ?? this.status,
    );
  }
}

class Mark extends Equatable {
  final String id;
  final String studentId;
  final String examId;
  final String subject;
  final double marksObtained;
  final double maxMarks;

  const Mark({
    required this.id,
    required this.studentId,
    required this.examId,
    required this.subject,
    required this.marksObtained,
    required this.maxMarks,
  });

  @override
  List<Object?> get props => [id, studentId, examId, subject, marksObtained, maxMarks];
}

class Fee extends Equatable {
  final String id;
  final String studentId;
  final String type; // 'Tution Fee', 'Exam Fee', 'Transport Fee'
  final double amount;
  final String paymentMode; // 'Cash', 'UPI', 'Card'
  final String transactionId;
  final DateTime date;
  final String status; // 'Paid', 'Pending'

  const Fee({
    required this.id,
    required this.studentId,
    required this.type,
    required this.amount,
    required this.paymentMode,
    required this.transactionId,
    required this.date,
    required this.status,
  });

  @override
  List<Object?> get props => [id, studentId, type, amount, paymentMode, transactionId, date, status];

  Fee copyWith({
    String? id,
    String? studentId,
    String? type,
    double? amount,
    String? paymentMode,
    String? transactionId,
    DateTime? date,
    String? status,
  }) {
    return Fee(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      paymentMode: paymentMode ?? this.paymentMode,
      transactionId: transactionId ?? this.transactionId,
      date: date ?? this.date,
      status: status ?? this.status,
    );
  }
}

class Notice extends Equatable {
  final String id;
  final String title;
  final String content;
  final String category; // 'Holiday', 'Exam', 'PTM', 'Event', 'Fee', 'General'
  final String targetRole; // 'all', 'teachers', 'staff', 'class_8'
  final DateTime date;

  const Notice({
    required this.id,
    required this.title,
    required this.content,
    required this.category,
    required this.targetRole,
    required this.date,
  });

  @override
  List<Object?> get props => [id, title, content, category, targetRole, date];

  Notice copyWith({
    String? id,
    String? title,
    String? content,
    String? category,
    String? targetRole,
    DateTime? date,
  }) {
    return Notice(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      category: category ?? this.category,
      targetRole: targetRole ?? this.targetRole,
      date: date ?? this.date,
    );
  }
}

class Leave extends Equatable {
  final String id;
  final String userId;
  final String userName;
  final String role;
  final String leaveType; // 'Sick Leave', 'Casual Leave'
  final DateTime startDate;
  final DateTime endDate;
  final String reason;
  final String status; // 'Pending', 'Approved', 'Rejected'

  const Leave({
    required this.id,
    required this.userId,
    required this.userName,
    required this.role,
    required this.leaveType,
    required this.startDate,
    required this.endDate,
    required this.reason,
    required this.status,
  });

  @override
  List<Object?> get props => [id, userId, userName, role, leaveType, startDate, endDate, reason, status];

  Leave copyWith({
    String? id,
    String? userId,
    String? userName,
    String? role,
    String? leaveType,
    DateTime? startDate,
    DateTime? endDate,
    String? reason,
    String? status,
  }) {
    return Leave(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      role: role ?? this.role,
      leaveType: leaveType ?? this.leaveType,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      reason: reason ?? this.reason,
      status: status ?? this.status,
    );
  }
}

class AuditLog extends Equatable {
  final String id;
  final String user;
  final String action;
  final DateTime timestamp;

  const AuditLog({
    required this.id,
    required this.user,
    required this.action,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [id, user, action, timestamp];
}
