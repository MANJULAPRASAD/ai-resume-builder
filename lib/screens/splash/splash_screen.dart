import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../routes/app_routes.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/resume_viewmodel.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToNext();
  }

  Future<void> _navigateToNext() async {
    // Wait for splash animation
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    final authVM = context.read<AuthViewModel>();

    // ✅ FIX: Wait a brief moment for Firebase auth state to resolve
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;

    if (authVM.isLoggedIn) {
      // ✅ FIX: If already logged in, load their resumes before going to dashboard
      final resumeVM = context.read<ResumeViewModel>();
      resumeVM.loadForUser(authVM.user!.id);
      Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
    } else {
      Navigator.pushReplacementNamed(context, AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppSizes.radiusXL),
              ),
              child: const Icon(Icons.description, size: 60, color: AppColors.primary),
            ),
            const SizedBox(height: AppSizes.paddingXL),
            const Text(
              'Resume AI',
              style: TextStyle(
                fontSize: AppSizes.fontDisplay,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: AppSizes.paddingS),
            const Text(
              'Create Professional Resumes with AI',
              style: TextStyle(fontSize: AppSizes.fontM, color: Colors.white70),
            ),
            const SizedBox(height: AppSizes.paddingXXL),
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              strokeWidth: 2,
            ),
          ],
        ),
      ),
    );
  }
}
