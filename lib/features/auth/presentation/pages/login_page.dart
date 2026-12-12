import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../bloc/auth_cubit.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _fillDemo(String email, String pwd) {
    _emailController.text = email;
    _passwordController.text = pwd;
  }

  void _submitLogin() {
    if (_formKey.currentState!.validate()) {
      context.read<AuthCubit>().login(
        _emailController.text.trim(),
        _passwordController.text.trim(),
      );
    }
  }

  Widget _buildFormContent(
    BuildContext context,
    bool isLoading, {
    bool isDesktop = false,
  }) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!isDesktop) ...[
            AppSpacing.verticalLg,
            Center(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.school,
                  size: 54,
                  color: AppColors.primary,
                ),
              ),
            ),
            AppSpacing.verticalMd,
            Center(
              child: Text(
                'VidyaSphere',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ),
            Center(
              child: Text(
                'Smart School Management',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondaryLight,
                ),
              ),
            ),
            AppSpacing.verticalXl,
          ],
          Text(
            'Welcome Back 👋',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          AppSpacing.verticalXs,
          Text(
            'Manage your school smarter and faster.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondaryLight,
            ),
          ),
          AppSpacing.verticalLg,
          AppTextField(
            label: 'Email / Mobile',
            hint: 'Enter your email or username',
            controller: _emailController,
            prefixIcon: Icons.email_outlined,
            validator: (val) =>
                (val == null || val.isEmpty) ? 'Please enter your email' : null,
          ),
          AppSpacing.verticalMd,
          AppTextField(
            label: 'Password',
            hint: 'Enter your password',
            controller: _passwordController,
            isObscure: _obscurePassword,
            prefixIcon: Icons.lock_outline,
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility_off : Icons.visibility,
              ),
              onPressed: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
            ),
            validator: (val) => (val == null || val.length < 6)
                ? 'Password must be at least 6 characters'
                : null,
          ),
          AppSpacing.verticalLg,
          AppButton(
            text: 'Login',
            isLoading: isLoading,
            onPressed: _submitLogin,
          ),
          AppSpacing.verticalXl,
          const Divider(color: AppColors.borderLight),
          AppSpacing.verticalSm,
          Text(
            'Demo Accounts',
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          AppSpacing.verticalSm,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => _fillDemo('admin@school.com', '123456'),
                  child: Card(
                    color: AppColors.primary.withOpacity(0.05),
                    child: const Padding(
                      padding: EdgeInsets.all(AppSpacing.sm),
                      child: Column(
                        children: [
                          Icon(
                            Icons.admin_panel_settings,
                            color: AppColors.primary,
                          ),
                          Text(
                            'Admin',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              AppSpacing.horizontalSm,
              Expanded(
                child: InkWell(
                  onTap: () => _fillDemo('teacher@school.com', '123456'),
                  child: Card(
                    color: AppColors.secondary.withOpacity(0.05),
                    child: const Padding(
                      padding: EdgeInsets.all(AppSpacing.sm),
                      child: Column(
                        children: [
                          Icon(Icons.menu_book, color: AppColors.secondary),
                          Text(
                            'Teacher',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              AppSpacing.horizontalSm,
              Expanded(
                child: InkWell(
                  onTap: () => _fillDemo('staff@school.com', '123456'),
                  child: Card(
                    color: AppColors.accent.withOpacity(0.05),
                    child: const Padding(
                      padding: EdgeInsets.all(AppSpacing.sm),
                      child: Column(
                        children: [
                          Icon(Icons.engineering, color: AppColors.accent),
                          Text(
                            'Staff',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              AppSpacing.horizontalSm,
              Expanded(
                child: InkWell(
                  onTap: () => _fillDemo('principal@school.com', '123456'),
                  child: Card(
                    color: AppColors.primaryDark.withOpacity(0.05),
                    child: const Padding(
                      padding: EdgeInsets.all(AppSpacing.sm),
                      child: Column(
                        children: [
                          Icon(
                            Icons.collections_bookmark,
                            color: AppColors.primaryDark,
                          ),
                          Text(
                            'Principal',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Powered by  ',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondaryLight,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Image.asset(
                'assets/asauvia_logo.png',
                height: 30,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const Text(
                  'Asauvia',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: () => context.push(RouteNames.privacyPolicy),
              child: const Text('Privacy Policy'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroFeature(IconData icon, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.82),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthAuthenticated) {
            if (state.user.role == 'admin') {
              context.go(RouteNames.adminDashboard);
            } else if (state.user.role == 'principal') {
              context.go(RouteNames.principalAcademics);
            } else if (state.user.role == 'teacher') {
              context.go(RouteNames.teacherDashboard);
            } else if (state.user.role == 'staff') {
              context.go(RouteNames.staffDashboard);
            }
          } else if (state is AuthFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is AuthLoading;
          final isDesktop = MediaQuery.of(context).size.width >= 900;

          if (!isDesktop) {
            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: _buildFormContent(context, isLoading),
              ),
            );
          }

          return Row(
            children: [
              // Left Brand Hero Panel
              Expanded(
                flex: 5,
                child: Container(
                  padding: const EdgeInsets.all(48),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.primaryDark,
                        AppColors.primary,
                        AppColors.secondary,
                      ],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Image.asset(
                              'assets/appicon.png',
                              width: 52,
                              height: 52,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.school,
                                size: 48,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          const Text(
                            'VidyaSphere ERP',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 36),
                      const Text(
                        'Complete School Operations, Unified on Web.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          fontWeight: FontWeight.bold,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Empowering Admins, Teachers, and Accounts Staff with real-time dashboards, payroll, attendance, and academics.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.88),
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 36),
                      _buildHeroFeature(
                        Icons.admin_panel_settings,
                        'Admin Control Center',
                        'Manage students, teachers, payroll, fees, and audit logs.',
                      ),
                      _buildHeroFeature(
                        Icons.menu_book,
                        'Teacher Portal',
                        'Mark attendance, assign homework, enter marks, and view payslips.',
                      ),
                      _buildHeroFeature(
                        Icons.engineering,
                        'Staff & Accounts',
                        'Handle admissions, fee collections, and daily financial reports.',
                      ),
                    ],
                  ),
                ),
              ),

              // Right Elevated Login Card
              Expanded(
                flex: 5,
                child: Container(
                  color: AppColors.backgroundLight,
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(32),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 460),
                        child: Container(
                          padding: const EdgeInsets.all(36),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceLight,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.borderLight),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 24,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: _buildFormContent(
                            context,
                            isLoading,
                            isDesktop: true,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
