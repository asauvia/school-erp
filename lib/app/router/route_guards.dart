import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../features/auth/presentation/bloc/auth_cubit.dart';
import 'route_names.dart';

class RouteGuards {
  static String? checkAuth(BuildContext context, String path, String targetRole) {
    final state = context.read<AuthCubit>().state;
    if (state is! AuthAuthenticated) {
      return RouteNames.login;
    }
    final user = state.user;
    if (user.role != targetRole) {
      // If mismatch, redirect to user's home dashboard
      if (user.role == 'admin') return RouteNames.adminDashboard;
      if (user.role == 'principal') return RouteNames.principalAcademics;
      if (user.role == 'teacher') return RouteNames.teacherDashboard;
      if (user.role == 'staff') return RouteNames.staffDashboard;
      return RouteNames.login;
    }
    return null;
  }
}
