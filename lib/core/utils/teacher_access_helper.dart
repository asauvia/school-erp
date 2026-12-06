import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/dummy/dummy_models.dart';
import '../../features/admin/students/presentation/bloc/directory_cubit.dart';
import '../../features/auth/presentation/bloc/auth_cubit.dart';

class TeacherAccessHelper {
  static Teacher? resolveCurrentTeacher(BuildContext context) {
    final authState = context.read<AuthCubit>().state;
    final dirState = context.read<DirectoryCubit>().state;
    if (authState is AuthAuthenticated && dirState is DirectoryLoaded) {
      if (authState.user.role != 'teacher') return null;
      final match = dirState.teachers.where(
        (t) =>
            t.id == authState.user.id ||
            t.email.toLowerCase() == authState.user.email.toLowerCase(),
      );
      if (match.isNotEmpty) return match.first;
    }
    return null;
  }

  /// Returns exact assigned class-section keys, e.g. {'Class 8-A', 'Class 9-A', 'Class 10-B'}.
  static Set<String> assignedClassKeys(BuildContext context) {
    final teacher = resolveCurrentTeacher(context);
    if (teacher == null) return {};
    return teacher.assignedClasses.map((e) => e.trim()).toSet();
  }

  /// Returns unique assigned class names, e.g. {'Class 8', 'Class 9', 'Class 10'}.
  static Set<String> assignedClassNames(BuildContext context) {
    return assignedClassKeys(context).map((k) {
      final idx = k.lastIndexOf('-');
      return idx != -1 ? k.substring(0, idx).trim() : k;
    }).toSet();
  }

  /// Returns assigned sections for a given class name.
  static List<String> sectionsForClass(BuildContext context, String className) {
    final sections = <String>[];
    for (final key in assignedClassKeys(context)) {
      final idx = key.lastIndexOf('-');
      if (idx != -1) {
        final cls = key.substring(0, idx).trim();
        final sec = key.substring(idx + 1).trim();
        if (cls == className && sec.isNotEmpty && !sections.contains(sec)) {
          sections.add(sec);
        }
      }
    }
    return sections;
  }

  static bool canAccessStudent(BuildContext context, Student student) {
    final keys = assignedClassKeys(context);
    if (keys.isEmpty) return false;
    return keys.contains('${student.className}-${student.section}');
  }

  static bool canAccessClassSection(
    BuildContext context,
    String className,
    String section,
  ) {
    final keys = assignedClassKeys(context);
    if (keys.isEmpty) return false;
    return keys.contains('$className-$section');
  }
}
