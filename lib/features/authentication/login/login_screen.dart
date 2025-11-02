import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/localization/locale_notifier.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/theme/theme_notifier.dart';
import '../../../core/widgets/app_text_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/input_prefix_icon.dart';
import '../../../core/widgets/primary_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);
    final authService = context.read<AuthService>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await authService.signInWithEmail(
        email: _emailController.text,
        password: _passwordController.text,
      );
      if (!mounted) return;
      navigator.pushNamedAndRemoveUntil(AppRoutes.home, (_) => false);
    } on FirebaseAuthException catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(error.message ?? 'Authentication failed')),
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

  void _navigateToRegister() {
    Navigator.of(context).pushNamed(AppRoutes.register);
  }

  void _navigateToForgotPassword() {
    Navigator.of(context).pushNamed(AppRoutes.forgotPassword);
  }

  Future<void> _handleGoogleSignIn(BuildContext context) async {
    final localization = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isSubmitting = true);
    final navigator = Navigator.of(context);
    try {
      await context.read<AuthService>().signInWithGoogle();
      if (!mounted) return;
      navigator.pushNamedAndRemoveUntil(AppRoutes.home, (_) => false);
    } on FirebaseAuthException catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(error.message ?? localization.translate('googleSignInError'))),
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
  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final localization = context.l10n;
    final mediaQuery = context.mediaQuery;
    final isDark = theme.brightness == Brightness.dark;
    final secondaryText = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final gradient = LinearGradient(
      colors: isDark
          ? [AppColors.backgroundDark, AppColors.surfaceDark]
          : [AppColors.backgroundLight, Colors.white],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    );
    final cardBorder = isDark ? AppColors.borderDark : AppColors.borderLight;
    final verticalGap = mediaQuery.size.height * 0.035;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: gradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: verticalGap),
                Image.asset(AppAssets.logo, height: 96),
                const SizedBox(height: 12),
                Text(
                  localization.translate('appName'),
                  style: theme.textTheme.displaySmall?.copyWith(
                    color: AppColors.primaryBlue,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  localization.translate('welcomeBack'),
                  style: theme.textTheme.bodyMedium?.copyWith(color: secondaryText),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: verticalGap),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 32),
                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(color: cardBorder),
                    boxShadow: [
                      if (!isDark)
                        BoxShadow(
                          color: AppColors.primaryBlue.withValues(alpha: 0.1),
                          blurRadius: 28,
                          offset: const Offset(0, 22),
                        ),
                    ],
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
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
                          textInputAction: TextInputAction.done,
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
                            onPressed: () => setState(() {
                              _isPasswordVisible = !_isPasswordVisible;
                            }),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Align(
                          alignment: Alignment.centerRight,
                          child: AppTextButton(
                            label: localization.translate('forgotPasswordQuestion'),
                            onPressed: _navigateToForgotPassword,
                            textStyle: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.primaryBlue,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        PrimaryButton(
                          label: localization.translate('login'),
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
                          onPressed: _isSubmitting ? null : _handleLogin,
                        ),
                        const SizedBox(height: 18),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              localization.translate('dontHaveAccount'),
                              style: theme.textTheme.bodyMedium?.copyWith(color: secondaryText),
                            ),
                            AppTextButton(
                              label: localization.translate('createAccount'),
                              onPressed: _navigateToRegister,
                              textStyle: theme.textTheme.bodyMedium?.copyWith(
                                color: AppColors.primaryBlue,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            Expanded(
                              child: Divider(
                                color: secondaryText.withValues(alpha: 0.3),
                                thickness: 1,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: Text(
                                localization.translate('or'),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: secondaryText,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Divider(
                                color: secondaryText.withValues(alpha: 0.3),
                                thickness: 1,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton(
                          onPressed: _isSubmitting ? null : () => _handleGoogleSignIn(context),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            side: BorderSide(color: cardBorder, width: 1.4),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                            backgroundColor: isDark ? AppColors.surfaceDark : Colors.white,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset(AppAssets.googleLogo, width: 22, height: 22),
                              const SizedBox(width: 12),
                              Text(
                                localization.translate('loginWithGoogle'),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: verticalGap),
                _FooterToggles(
                  onToggleTheme: context.read<ThemeNotifier>().toggleTheme,
                  onToggleLocale: context.read<LocaleNotifier>().toggle,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FooterToggles extends StatelessWidget {
  const _FooterToggles({
    required this.onToggleTheme,
    required this.onToggleLocale,
  });

  final VoidCallback onToggleTheme;
  final VoidCallback onToggleLocale;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final locale = Localizations.localeOf(context);
    final isDark = theme.brightness == Brightness.dark;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _TogglePill(
          icon: Icons.translate_rounded,
          label: locale.languageCode.toUpperCase(),
          onTap: onToggleLocale,
        ),
        const SizedBox(width: 16),
        _TogglePill(
          icon: isDark ? Icons.dark_mode : Icons.light_mode,
          label: isDark ? 'Dark' : 'Light',
          onTap: onToggleTheme,
        ),
      ],
    );
  }
}

class _TogglePill extends StatelessWidget {
  const _TogglePill({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.borderLight),
          boxShadow: [
            if (theme.brightness == Brightness.light)
              BoxShadow(
                color: AppColors.primaryBlue.withValues(alpha: 0.08),
                blurRadius: 12,
                offset: const Offset(0, 8),
              ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppColors.primaryBlue),
            const SizedBox(width: 8),
            Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}





