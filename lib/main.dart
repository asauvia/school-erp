import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:sizer/sizer.dart';
import 'app/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'data/dummy/dummy_school_repository.dart';
import 'features/auth/presentation/bloc/auth_cubit.dart';
import 'features/admin/dashboard/presentation/bloc/dashboard_cubit.dart';
import 'features/admin/students/presentation/bloc/directory_cubit.dart';
import 'features/teacher/bloc/teaching_cubit.dart';
import 'features/admin/bloc/admin_workflow_cubit.dart';
import 'features/admin/bloc/system_utility_cubit.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final schoolRepository = DummySchoolRepository();
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(create: (context) => AuthCubit()),
        BlocProvider<DashboardCubit>(
          create: (context) =>
              DashboardCubit(schoolRepository)..loadDashboardData(),
        ),
        BlocProvider<DirectoryCubit>(
          create: (context) => DirectoryCubit(schoolRepository)..loadAllData(),
        ),
        BlocProvider<TeachingCubit>(
          create: (context) => TeachingCubit(schoolRepository)..loadAll(),
        ),
        BlocProvider<AdminWorkflowCubit>(
          create: (context) => AdminWorkflowCubit(schoolRepository)..loadAll(),
        ),
        BlocProvider<SystemUtilityCubit>(
          create: (context) =>
              SystemUtilityCubit(schoolRepository)..loadSystemData(),
        ),
      ],
      child: Builder(
        builder: (context) {
          final router = AppRouter.router(context);
          return Sizer(
            builder: (context, orientation, screenType) {
              return MaterialApp.router(
                title: 'VidyaSphere',
                debugShowCheckedModeBanner: false,
                theme: AppTheme.lightTheme,
                darkTheme: AppTheme.darkTheme,
                themeMode: ThemeMode
                    .light, // Change to ThemeMode.system or dark if needed
                routerConfig: router,
              );
            },
          );
        },
      ),
    );
  }
}
