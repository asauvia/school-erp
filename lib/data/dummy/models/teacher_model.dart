import 'package:equatable/equatable.dart';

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
