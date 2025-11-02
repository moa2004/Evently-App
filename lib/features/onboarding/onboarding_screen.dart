import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_assets.dart';
import '../../core/constants/app_colors.dart';
import '../../core/extensions/context_extensions.dart';
import '../../core/localization/locale_notifier.dart';
import '../../core/routing/app_router.dart';
import '../../core/theme/theme_notifier.dart';
import '../../core/utils/storage_keys.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  final List<_OnboardingPageData> _pages = [];
  int _currentPage = 0;
  Locale? _cachedLocale;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context);
    if (_cachedLocale == locale && _pages.isNotEmpty) return;
    _cachedLocale = locale;
    final localization = context.l10n;
    _pages
      ..clear()
      ..addAll([
        _OnboardingPageData(
          lightImage: AppAssets.onboardingFindEventsLight,
          darkImage: AppAssets.onboardingFindEventsDark,
          title: localization.translate('findEventsTitle'),
          body: localization.translate('findEventsSubtitle'),
        ),
        _OnboardingPageData(
          lightImage: AppAssets.onboardingPlanEffortlesslyLight,
          darkImage: AppAssets.onboardingPlanEffortlesslyDark,
          title: localization.translate('planEffortlesslyTitle'),
          body: localization.translate('planEffortlesslySubtitle'),
        ),
        _OnboardingPageData(
          lightImage: AppAssets.onboardingConnectFriendsLight,
          darkImage: AppAssets.onboardingConnectFriendsDark,
          title: localization.translate('connectFriendsTitle'),
          body: localization.translate('connectFriendsSubtitle'),
        ),
      ]);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  int get _totalPages => _pages.length + 1;

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(StorageKeys.onboardingCompleted, true);
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(AppRoutes.login);
  }

  void _goToPage(int page) {
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  void _handleNext() {
    if (_currentPage >= _totalPages - 1) {
      _completeOnboarding();
    } else {
      _goToPage(_currentPage + 1);
    }
  }

  void _handlePrevious() {
    if (_currentPage <= 0) return;
    _goToPage(_currentPage - 1);
  }

  Widget _buildIndicator(BuildContext context, int index) {
    final isActive = _currentPage == index;
    final theme = context.theme;
    final isDark = theme.brightness == Brightness.dark;
    final activeColor = theme.colorScheme.primary;
    final inactiveColor = isDark
        ? AppColors.textSecondaryDark.withValues(alpha: 0.35)
        : AppColors.textSecondaryLight.withValues(alpha: 0.35);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: isActive ? 28 : 10,
      height: 8,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: isActive ? activeColor : inactiveColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeNotifier = context.watch<ThemeNotifier>();
    final localeNotifier = context.watch<LocaleNotifier>();
    final theme = context.theme;
    final isDark = theme.brightness == Brightness.dark;
    final navBackground = isDark ? AppColors.surfaceDark : Colors.white;
    final navBorder = isDark ? AppColors.borderDark : AppColors.borderLight;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _totalPages,
                physics: const BouncingScrollPhysics(),
                onPageChanged: (value) => setState(() => _currentPage = value),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return _PersonalizeSlide(
                      onToggleTheme: themeNotifier.toggleTheme,
                      onToggleLocale: localeNotifier.toggle,
                    );
                  }
                  final page = _pages[index - 1];
                  return _StandardSlide(data: page);
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  color: navBackground,
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: navBorder),
                  boxShadow: [
                    if (!isDark)
                      BoxShadow(
                        color: AppColors.primaryBlue.withValues(alpha: 0.08),
                        blurRadius: 22,
                        offset: const Offset(0, 16),
                      ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _NavButton(
                      icon: Icons.arrow_back_rounded,
                      enabled: _currentPage > 0,
                      onTap: _handlePrevious,
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(
                        _totalPages,
                        (index) => _buildIndicator(context, index),
                      ),
                    ),
                    _NavButton(
                      icon: Icons.arrow_forward_rounded,
                      filled: false,
                      onTap: _handleNext,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StandardSlide extends StatelessWidget {
  const _StandardSlide({required this.data});

  final _OnboardingPageData data;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final isDark = theme.brightness == Brightness.dark;
    final primaryText = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final secondaryText = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 16),
          Center(child: Image.asset(AppAssets.logo, height: 60)),
          const SizedBox(height: 24),
          Expanded(
            child: Center(
              child: Image.asset(
                data.assetForTheme(theme),
                fit: BoxFit.contain,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            data.title,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: primaryText,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            data.body,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: secondaryText,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _PersonalizeSlide extends StatelessWidget {
  const _PersonalizeSlide({
    required this.onToggleTheme,
    required this.onToggleLocale,
  });

  final VoidCallback onToggleTheme;
  final VoidCallback onToggleLocale;

  @override
  Widget build(BuildContext context) {
    final localization = context.l10n;
    final theme = context.theme;
    final locale = Localizations.localeOf(context).languageCode;
    final isDark = theme.brightness == Brightness.dark;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;
    final primaryText = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final secondaryText = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 16),
          Center(child: Image.asset(AppAssets.logo, height: 60)),
          const SizedBox(height: 24),
          Expanded(
            child: Center(
              child: Image.asset(
                isDark
                    ? AppAssets.onboardingPersonalizeDark
                    : AppAssets.onboardingPersonalizeLight,
                fit: BoxFit.contain,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            localization.translate('personalizeTitle'),
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: primaryText,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            localization.translate('personalizeSubtitle'),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: secondaryText,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: borderColor),
              boxShadow: [
                if (!isDark)
                  BoxShadow(
                    color: AppColors.primaryBlue.withValues(alpha: 0.08),
                    blurRadius: 22,
                    offset: const Offset(0, 16),
                  ),
              ],
            ),
            child: Column(
              children: [
                _SettingRow(
                  label: localization.translate('language'),
                  value: locale == 'ar'
                      ? localization.translate('arabic')
                      : localization.translate('english'),
                  trailing: _FlagToggle(
                    isArabic: locale == 'ar',
                    onToggle: onToggleLocale,
                  ),
                ),
                const SizedBox(height: 20),
                _SettingRow(
                  label: localization.translate('theme'),
                  value: isDark
                      ? localization.translate('dark')
                      : localization.translate('light'),
                  trailing: Switch.adaptive(
                    value: isDark,
                    onChanged: (_) => onToggleTheme(),
                    activeThumbColor: Colors.white,
                    activeTrackColor: AppColors.primaryBlue,
                    inactiveThumbColor: isDark ? AppColors.surfaceDark : Colors.white,
                    inactiveTrackColor: isDark ? AppColors.borderDark : AppColors.softBlue,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.label,
    required this.value,
    required this.trailing,
  });

  final String label;
  final String value;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final isDark = theme.brightness == Brightness.dark;
    final secondary = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final primary = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: secondary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: primary,
              ),
            ),
          ],
        ),
        trailing,
      ],
    );
  }
}

class _FlagToggle extends StatelessWidget {
  const _FlagToggle({required this.isArabic, required this.onToggle});

  final bool isArabic;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final isDark = theme.brightness == Brightness.dark;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;
    final background = isDark ? AppColors.surfaceDark : theme.cardColor;

    return InkWell(
      onTap: onToggle,
      borderRadius: BorderRadius.circular(24),
      child: Ink(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          children: [
            _FlagChip(label: 'EN', isActive: !isArabic),
            const SizedBox(width: 8),
            _FlagChip(label: 'AR', isActive: isArabic),
          ],
        ),
      ),
    );
  }
}

class _FlagChip extends StatelessWidget {
  const _FlagChip({required this.label, required this.isActive});

  final String label;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final isDark = theme.brightness == Brightness.dark;
    final inactiveColor = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isActive ? AppColors.primaryBlue : Colors.transparent,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isActive ? Colors.white : inactiveColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.icon,
    this.onTap,
    this.enabled = true,
    this.filled = false,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final bool enabled;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;
    final background = filled
        ? primary
        : (isDark ? Colors.transparent : theme.cardColor);
    final borderColor = enabled ? primary : primary.withValues(alpha: 0.35);
    final iconColor = filled
        ? Colors.white
        : (enabled ? primary : borderColor.withValues(alpha: 0.7));

    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(28),
      child: Ink(
        height: 48,
        width: 48,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: borderColor, width: 1.6),
        ),
        child: Icon(icon, color: iconColor, size: 22),
      ),
    );
  }
}

class _OnboardingPageData {
  const _OnboardingPageData({
    required this.lightImage,
    required this.darkImage,
    required this.title,
    required this.body,
  });

  final String lightImage;
  final String darkImage;
  final String title;
  final String body;

  String assetForTheme(ThemeData theme) {
    return theme.brightness == Brightness.dark ? darkImage : lightImage;
  }
}
