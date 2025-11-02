import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/user_service.dart';
import '../../../core/widgets/app_text_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/input_prefix_icon.dart';
import '../../../core/widgets/primary_button.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;
    final localization = context.l10n;
    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(localization.translate('passwordsDoNotMatch'))),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final authService = context.read<AuthService>();
    final userService = context.read<UserService>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      await authService.registerWithEmail(
        name: _nameController.text.trim(),
        email: _emailController.text,
        password: _passwordController.text,
      );
      await userService.updateProfile(name: _nameController.text.trim());
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(localization.translate('accountCreatedSuccess')),
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.home, (_) => false);
    } on FirebaseAuthException catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(error.message ?? 'Registration failed')),
      );
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _navigateToLogin() {
    Navigator.of(context).pushReplacementNamed(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final localization = context.l10n;
    final isDark = theme.brightness == Brightness.dark;
    final secondaryText = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final cardBorder = isDark ? AppColors.borderDark : AppColors.borderLight;
    final gradient = LinearGradient(
      colors: isDark
          ? [AppColors.backgroundDark, AppColors.surfaceDark]
          : [AppColors.backgroundLight, Colors.white],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(localization.translate('createAccount')),
        centerTitle: true,
      ),
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: gradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(32),
                border: Border.all(color: cardBorder),
                boxShadow: [
                  if (!isDark)
                    BoxShadow(
                      color: AppColors.primaryBlue.withValues(alpha: 0.08),
                      blurRadius: 22,
                      offset: const Offset(0, 14),
                    ),
                ],
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    AppTextField(
                      label: localization.translate('name'),
                      hintText: 'Moamen Mohamed',
                      controller: _nameController,
                      textInputAction: TextInputAction.next,
                      prefix: const InputPrefixIcon(icon: Icons.person_outline),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return localization.translate('fieldRequired');
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    AppTextField(
                      label: localization.translate('email'),
                      hintText: 'example@email.com',
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      prefix: const InputPrefixIcon(icon: Icons.email_outlined),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return localization.translate('fieldRequired');
                        }
                        if (!value.contains('@')) {
                          return localization.translate('invalidEmail');
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    AppTextField(
                      label: localization.translate('password'),
                      hintText: '********',
                      controller: _passwordController,
                      obscureText: !_isPasswordVisible,
                      textInputAction: TextInputAction.next,
                      prefix: const InputPrefixIcon(icon: Icons.lock_outline_rounded),
                      validator: (value) {
                        if (value == null || value.length < 6) {
                          return localization.translate('passwordTooShort');
                        }
                        return null;
                      },
                      suffix: IconButton(
                        icon: Icon(
                          _isPasswordVisible ? Icons.visibility_off : Icons.visibility,
                          color: secondaryText,
                        ),
                        onPressed: () =>
                            setState(() => _isPasswordVisible = !_isPasswordVisible),
                      ),
                    ),
                    const SizedBox(height: 24),
                    AppTextField(
                      label: localization.translate('confirmPassword'),
                      hintText: '********',
                      controller: _confirmPasswordController,
                      obscureText: !_isConfirmPasswordVisible,
                      textInputAction: TextInputAction.done,
                      prefix: const InputPrefixIcon(icon: Icons.lock_reset_rounded),
                      validator: (value) {
                        if (value == null || value.length < 6) {
                          return localization.translate('passwordTooShort');
                        }
                        if (value != _passwordController.text) {
                          return localization.translate('passwordsDoNotMatch');
                        }
                        return null;
                      },
                      suffix: IconButton(
                        icon: Icon(
                          _isConfirmPasswordVisible ? Icons.visibility_off : Icons.visibility,
                          color: secondaryText,
                        ),
                        onPressed: () => setState(
                          () => _isConfirmPasswordVisible = !_isConfirmPasswordVisible,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    PrimaryButton(
                      label: localization.translate('createAccount'),
                      icon: _isSubmitting
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : null,
                      onPressed: _isSubmitting ? null : _handleRegister,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          localization.translate('alreadyHaveAccount'),
                          style: theme.textTheme.bodyMedium?.copyWith(color: secondaryText),
                        ),
                        AppTextButton(
                          label: localization.translate('login'),
                          onPressed: _navigateToLogin,
                          textStyle: theme.textTheme.bodyMedium?.copyWith(
                            color: AppColors.primaryBlue,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

}
