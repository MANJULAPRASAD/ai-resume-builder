import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/validators.dart';
import '../../widgets/buttons/custom_button.dart';
import '../../widgets/inputs/custom_textfield.dart';
import '../../viewmodels/auth_viewmodel.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.register),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSizes.screenPadding,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppSizes.paddingL),
                const Text(
                  'Create Account',
                  style: TextStyle(
                    fontSize: AppSizes.fontDisplay,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: AppSizes.paddingS),
                const Text(
                  'Sign up to get started',
                  style: TextStyle(
                    fontSize: AppSizes.fontL,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSizes.paddingXXL),
                
                CustomTextField(
                  label: 'Full Name',
                  hint: 'Enter your full name',
                  controller: _nameController,
                  validator: (value) => Validators.validateRequired(value, 'Full name'),
                ),
                const SizedBox(height: AppSizes.paddingL),
                
                CustomTextField(
                  label: AppStrings.email,
                  hint: 'Enter your email',
                  keyboardType: TextInputType.emailAddress,
                  controller: _emailController,
                  validator: Validators.validateEmail,
                ),
                const SizedBox(height: AppSizes.paddingL),
                
                CustomTextField(
                  label: AppStrings.password,
                  hint: 'Enter your password',
                  obscureText: true,
                  controller: _passwordController,
                  validator: Validators.validatePassword,
                ),
                const SizedBox(height: AppSizes.paddingL),
                
                CustomTextField(
                  label: 'Confirm Password',
                  hint: 'Re-enter your password',
                  obscureText: true,
                  controller: _confirmPasswordController,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please confirm your password';
                    }
                    if (value != _passwordController.text) {
                      return 'Passwords do not match';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSizes.paddingXL),
                
                Consumer<AuthViewModel>(
                  builder: (context, authVM, child) {
                    return CustomButton(
                      text: AppStrings.register,
                      isLoading: authVM.isLoading,
                      onPressed: () async {
                        if (_formKey.currentState!.validate()) {
                          await authVM.register(
                            _emailController.text.trim(),
                            _passwordController.text.trim(),
                            _nameController.text.trim(),
                          );
                          
                          if (!context.mounted) return;
                          
                          // Show success message
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Registration successful! Please login.'),
                              backgroundColor: Colors.green,
                            ),
                          );
                          
                          // Go back to login
                          Navigator.pop(context);
                        }
                      },
                      icon: Icons.app_registration,
                    );
                  },
                ),
                const SizedBox(height: AppSizes.paddingL),
                
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(AppStrings.haveAccount),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: const Text(
                        AppStrings.login,
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}