import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'app/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'data/dummy/dummy_school_repository.dart';
import 'features/auth/presentation/bloc/auth_cubit.dart';
import 'features/admin/dashboard/presentation/bloc/dashboard_cubit.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final schoolRepository = DummySchoolRepository();
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(
          create: (context) => AuthCubit(),
        ),
        BlocProvider<DashboardCubit>(
          create: (context) => DashboardCubit(schoolRepository)..loadDashboardData(),
        ),
      ],
      child: Builder(
        builder: (context) {
          final router = AppRouter.router(context);
          return MaterialApp.router(
            title: 'SchoolHub',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.light, // Change to ThemeMode.system or dark if needed
            routerConfig: router,
          );
        },
      ),
    );
  }
}
