import 'package:equatable/equatable.dart';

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
