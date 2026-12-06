import 'package:equatable/equatable.dart';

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
