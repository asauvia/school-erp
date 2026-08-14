import 'package:equatable/equatable.dart';

class User extends Equatable {
  final String id;
  final String name;
  final String email;
  final String role; // 'admin', 'teacher', 'staff'
  final String profileImage;
  final Map<String, dynamic>? extraData; // For class, section, permissions etc

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.profileImage,
    this.extraData,
  });

  @override
  List<Object?> get props => [id, name, email, role, profileImage, extraData];

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? role,
    String? profileImage,
    Map<String, dynamic>? extraData,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      profileImage: profileImage ?? this.profileImage,
      extraData: extraData ?? this.extraData,
    );
  }
}

class Student extends Equatable {
  final String id;
  final String admissionNumber;
  final String name;
  final DateTime dob;
  final String gender;
  final String className;
  final String section;
  final String rollNumber;
  final String parentName;
  final String parentPhone;
  final String address;
  final String status; // 'Active', 'Inactive'
  final String profileImage;
  final double attendanceRate;

  const Student({
    required this.id,
    required this.admissionNumber,
    required this.name,
    required this.dob,
    required this.gender,
    required this.className,
    required this.section,
    required this.rollNumber,
    required this.parentName,
    required this.parentPhone,
    required this.address,
    required this.status,
    required this.profileImage,
    this.attendanceRate = 90.0,
  });

  @override
  List<Object?> get props => [
        id,
        admissionNumber,
        name,
        dob,
        gender,
        className,
        section,
        rollNumber,
        parentName,
        parentPhone,
        address,
        status,
        profileImage,
        attendanceRate,
      ];

  Student copyWith({
    String? id,
    String? admissionNumber,
    String? name,
    DateTime? dob,
    String? gender,
    String? className,
    String? section,
    String? rollNumber,
    String? parentName,
    String? parentPhone,
    String? address,
    String? status,
    String? profileImage,
    double? attendanceRate,
  }) {
    return Student(
      id: id ?? this.id,
      admissionNumber: admissionNumber ?? this.admissionNumber,
      name: name ?? this.name,
      dob: dob ?? this.dob,
      gender: gender ?? this.gender,
      className: className ?? this.className,
      section: section ?? this.section,
      rollNumber: rollNumber ?? this.rollNumber,
      parentName: parentName ?? this.parentName,
      parentPhone: parentPhone ?? this.parentPhone,
      address: address ?? this.address,
      status: status ?? this.status,
      profileImage: profileImage ?? this.profileImage,
      attendanceRate: attendanceRate ?? this.attendanceRate,
    );
  }
}

class Teacher extends Equatable {
  final String id;
  final String name;
  final String email;
  final String mobile;
  final String qualification;
  final String experience;
  final String department;
  final String designation;
  final List<String> subjects;
  final List<String> assignedClasses; // e.g. "8-A", "10-B"
  final String status; // 'Active', 'Inactive'
  final String profileImage;

  const Teacher({
    required this.id,
    required this.name,
    required this.email,
    required this.mobile,
    required this.qualification,
    required this.experience,
    required this.department,
    required this.designation,
    required this.subjects,
    required this.assignedClasses,
    required this.status,
    required this.profileImage,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        mobile,
        qualification,
        experience,
        department,
        designation,
        subjects,
        assignedClasses,
        status,
        profileImage,
      ];

  Teacher copyWith({
    String? id,
    String? name,
    String? email,
    String? mobile,
    String? qualification,
    String? experience,
    String? department,
    String? designation,
    List<String>? subjects,
    List<String>? assignedClasses,
    String? status,
    String? profileImage,
  }) {
    return Teacher(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      mobile: mobile ?? this.mobile,
      qualification: qualification ?? this.qualification,
      experience: experience ?? this.experience,
      department: department ?? this.department,
      designation: designation ?? this.designation,
      subjects: subjects ?? this.subjects,
      assignedClasses: assignedClasses ?? this.assignedClasses,
      status: status ?? this.status,
      profileImage: profileImage ?? this.profileImage,
    );
  }
}

class Staff extends Equatable {
  final String id;
  final String name;
  final String email;
  final String mobile;
  final String department; // 'Accounts', 'Office', 'Administration', 'HR'
  final String designation;
  final String status;
  final String profileImage;
  final Map<String, bool> permissions;

  const Staff({
    required this.id,
    required this.name,
    required this.email,
    required this.mobile,
    required this.department,
    required this.designation,
    required this.status,
    required this.profileImage,
    required this.permissions,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        mobile,
        department,
        designation,
        status,
        profileImage,
        permissions,
      ];

  Staff copyWith({
    String? id,
    String? name,
    String? email,
    String? mobile,
    String? department,
    String? designation,
    String? status,
    String? profileImage,
    Map<String, bool>? permissions,
  }) {
    return Staff(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      mobile: mobile ?? this.mobile,
      department: department ?? this.department,
      designation: designation ?? this.designation,
      status: status ?? this.status,
      profileImage: profileImage ?? this.profileImage,
      permissions: permissions ?? this.permissions,
    );
  }
}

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
