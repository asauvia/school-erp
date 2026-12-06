import 'package:equatable/equatable.dart';

class TeacherSalary extends Equatable {
  final String id;
  final String teacherId;
  final String teacherName;
  final String designation;
  final String month; // e.g. 'December 2026'
  final double basicSalary;
  final double allowances;
  final double deductions;
  final String status; // 'Paid', 'Pending'
  final String paymentMode; // 'Bank Transfer', 'UPI', 'Cheque'
  final bool slipGenerated;
  final String? transactionId;
  final DateTime? paidDate;
  final String? remarks;

  const TeacherSalary({
    required this.id,
    required this.teacherId,
    required this.teacherName,
    required this.designation,
    required this.month,
    required this.basicSalary,
    required this.allowances,
    required this.deductions,
    required this.status,
    required this.paymentMode,
    this.slipGenerated = false,
    this.transactionId,
    this.paidDate,
    this.remarks,
  });

  double get netSalary => basicSalary + allowances - deductions;

  @override
  List<Object?> get props => [
        id,
        teacherId,
        teacherName,
        designation,
        month,
        basicSalary,
        allowances,
        deductions,
        status,
        paymentMode,
        slipGenerated,
        transactionId,
        paidDate,
        remarks,
      ];

  TeacherSalary copyWith({
    String? id,
    String? teacherId,
    String? teacherName,
    String? designation,
    String? month,
    double? basicSalary,
    double? allowances,
    double? deductions,
    String? status,
    String? paymentMode,
    bool? slipGenerated,
    String? transactionId,
    DateTime? paidDate,
    String? remarks,
  }) {
    return TeacherSalary(
      id: id ?? this.id,
      teacherId: teacherId ?? this.teacherId,
      teacherName: teacherName ?? this.teacherName,
      designation: designation ?? this.designation,
      month: month ?? this.month,
      basicSalary: basicSalary ?? this.basicSalary,
      allowances: allowances ?? this.allowances,
      deductions: deductions ?? this.deductions,
      status: status ?? this.status,
      paymentMode: paymentMode ?? this.paymentMode,
      slipGenerated: slipGenerated ?? this.slipGenerated,
      transactionId: transactionId ?? this.transactionId,
      paidDate: paidDate ?? this.paidDate,
      remarks: remarks ?? this.remarks,
    );
  }
}
