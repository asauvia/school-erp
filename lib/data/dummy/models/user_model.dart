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
