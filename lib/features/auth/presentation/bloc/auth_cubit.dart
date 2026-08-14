import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../data/dummy/dummy_models.dart';


// States
abstract class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}
class AuthLoading extends AuthState {}
class AuthAuthenticated extends AuthState {
  final User user;
  const AuthAuthenticated(this.user);
  @override
  List<Object?> get props => [user];
}
class AuthUnauthenticated extends AuthState {}
class AuthFailure extends AuthState {
  final String message;
  const AuthFailure(this.message);
  @override
  List<Object?> get props => [message];
}

// Cubit
class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(AuthInitial()) {
    checkSession();
  }

  Future<void> checkSession() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString('user_email');
    final role = prefs.getString('user_role');
    final name = prefs.getString('user_name');
    final id = prefs.getString('user_id');

    if (email != null && role != null && name != null && id != null) {
      emit(AuthAuthenticated(User(
        id: id,
        name: name,
        email: email,
        role: role,
        profileImage: 'https://i.pravatar.cc/150?img=12',
      )));
    } else {
      emit(AuthUnauthenticated());
    }
  }

  Future<void> login(String email, String password) async {
    emit(AuthLoading());
    await Future.delayed(const Duration(milliseconds: 600));

    // Simulated checks matching demo requirements
    User? matchedUser;
    if (email == 'admin@school.com' && password == '123456') {
      matchedUser = const User(
        id: 'ADM001',
        name: 'Principal R.K. Mehta',
        email: 'admin@school.com',
        role: 'admin',
        profileImage: 'https://i.pravatar.cc/150?img=47',
      );
    } else if (email == 'teacher@school.com' && password == '123456') {
      matchedUser = const User(
        id: 'TCH01',
        name: 'Amit Sharma',
        email: 'teacher@school.com',
        role: 'teacher',
        profileImage: 'https://i.pravatar.cc/150?img=60',
      );
    } else if (email == 'staff@school.com' && password == '123456') {
      matchedUser = const User(
        id: 'STF01',
        name: 'Raj Accounts',
        email: 'staff@school.com',
        role: 'staff',
        profileImage: 'https://i.pravatar.cc/150?img=12',
      );
    }

    if (matchedUser != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_email', matchedUser.email);
      await prefs.setString('user_role', matchedUser.role);
      await prefs.setString('user_name', matchedUser.name);
      await prefs.setString('user_id', matchedUser.id);
      emit(AuthAuthenticated(matchedUser));
    } else {
      emit(const AuthFailure('Invalid credentials. User not found.'));
    }
  }

  Future<void> switchRole(String role) async {
    emit(AuthLoading());
    await Future.delayed(const Duration(milliseconds: 300));
    
    User matchedUser;
    if (role == 'admin') {
      matchedUser = const User(
        id: 'ADM001',
        name: 'Principal R.K. Mehta',
        email: 'admin@school.com',
        role: 'admin',
        profileImage: 'https://i.pravatar.cc/150?img=47',
      );
    } else if (role == 'teacher') {
      matchedUser = const User(
        id: 'TCH01',
        name: 'Amit Sharma',
        email: 'teacher@school.com',
        role: 'teacher',
        profileImage: 'https://i.pravatar.cc/150?img=60',
      );
    } else {
      matchedUser = const User(
        id: 'STF01',
        name: 'Raj Accounts',
        email: 'staff@school.com',
        role: 'staff',
        profileImage: 'https://i.pravatar.cc/150?img=12',
      );
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_email', matchedUser.email);
    await prefs.setString('user_role', matchedUser.role);
    await prefs.setString('user_name', matchedUser.name);
    await prefs.setString('user_id', matchedUser.id);
    emit(AuthAuthenticated(matchedUser));
  }

  Future<void> logout() async {
    emit(AuthLoading());
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    emit(AuthUnauthenticated());
  }
}
