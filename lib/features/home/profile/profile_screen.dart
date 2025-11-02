import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/localization/locale_notifier.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/services/user_service.dart';
import '../../../core/theme/theme_notifier.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isUploadingAvatar = false;
  String? _pendingAvatarUrl;

  Future<void> _logout(BuildContext context) async {
    final notificationService = context.read<NotificationService>();
    final authService = context.read<AuthService>();
    final navigator = Navigator.of(context);
    await notificationService.unsubscribeFromTopics();
    await authService.signOut();
    if (mounted) {
      setState(() => _pendingAvatarUrl = null);
    }
    navigator.pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
  }

  Future<void> _changeAvatar(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final userService = context.read<UserService>();

    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      imageQuality: 88,
    );
    if (!mounted) return;
    if (picked == null) return;

    setState(() => _isUploadingAvatar = true);

    try {
      final bytes = await picked.readAsBytes();
      final segments = picked.name.split('.');
      final extension = segments.length > 1
          ? segments.last.toLowerCase()
          : 'jpg';
      final metadata = SettableMetadata(
        contentType: picked.mimeType ?? 'image/$extension',
      );
      final ref = FirebaseStorage.instance.ref(
        'avatars/${user.uid}.$extension',
      );

      await ref.putData(bytes, metadata);
      final downloadUrl = await ref.getDownloadURL();
      await userService.updateProfile(avatarUrl: downloadUrl);
      if (mounted) {
        setState(() => _pendingAvatarUrl = downloadUrl);
      }

      if (!context.mounted) return;
      final localization = context.l10n;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(localization.translate('profilePhotoUpdated'))),
      );
    } catch (error) {
      if (!context.mounted) return;
      final localization = context.l10n;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(localization.translate('profilePhotoUpdateFailed')),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isUploadingAvatar = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final userService = context.watch<UserService>();
    final appUser = userService.currentUser;
    final firebaseUser = FirebaseAuth.instance.currentUser;
    final localization = context.l10n;
    final theme = context.theme;
    final localeNotifier = context.watch<LocaleNotifier>();
    final themeNotifier = context.watch<ThemeNotifier>();

    if (appUser == null && firebaseUser == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final appUserName = appUser?.name ?? '';
    final displayNameCandidate = appUserName.trim().isNotEmpty
        ? appUserName.trim()
        : (firebaseUser?.displayName?.trim() ??
              firebaseUser?.email?.split('@').first ??
              'Evently User');
    final displayName = displayNameCandidate.isNotEmpty
        ? displayNameCandidate
        : 'Evently User';
    final email = (appUser?.email.isNotEmpty ?? false)
        ? appUser!.email
        : (firebaseUser?.email ?? '');
    final languageCode =
        appUser?.languageCode ?? localeNotifier.locale.languageCode;
    final themeModeValue =
        appUser?.themeMode ?? (themeNotifier.isDark ? 'dark' : 'light');
    final avatarLetter = displayName.isNotEmpty
        ? displayName[0].toUpperCase()
        : '?';
    final avatarUrl =
        _pendingAvatarUrl ?? appUser?.avatarUrl ?? firebaseUser?.photoURL ?? '';

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primaryBlue, Color(0xFF6F8BFF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Row(
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        CircleAvatar(
                          radius: 36,
                          backgroundColor: Colors.white,
                          backgroundImage: avatarUrl.isNotEmpty
                              ? NetworkImage(avatarUrl)
                              : null,
                          child: avatarUrl.isEmpty
                              ? Text(
                                  avatarLetter,
                                  style: theme.textTheme.headlineSmall
                                      ?.copyWith(
                                        color: AppColors.primaryBlue,
                                        fontWeight: FontWeight.w700,
                                      ),
                                )
                              : null,
                        ),
                        Positioned(
                          bottom: -4,
                          right: -4,
                          child: GestureDetector(
                            onTap: _isUploadingAvatar
                                ? null
                                : () => _changeAvatar(context),
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Colors.white, Color(0xFFE8ECFF)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(18),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primaryBlue.withValues(
                                      alpha: 0.28,
                                    ),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              padding: const EdgeInsets.all(8),
                              child: _isUploadingAvatar
                                  ? const SizedBox(
                                      height: 18,
                                      width: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.camera_alt_outlined,
                                      size: 18,
                                      color: AppColors.primaryBlue,
                                    ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            displayName,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            email,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.white70,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Text(
                localization.translate('settingsLanguage'),
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              _SettingDropdown(
                value: languageCode,
                items: const [
                  DropdownMenuItem(value: 'en', child: Text('English')),
                  DropdownMenuItem(value: 'ar', child: Text('Arabic')),
                ],
                onChanged: (code) {
                  if (code == null) return;
                  localeNotifier.setLocale(Locale(code));
                  userService.updatePreferences(languageCode: code);
                },
              ),
              const SizedBox(height: 24),
              Text(
                localization.translate('settingsTheme'),
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              _SettingDropdown(
                value: themeModeValue,
                items: [
                  DropdownMenuItem(
                    value: 'light',
                    child: Text(localization.translate('light')),
                  ),
                  DropdownMenuItem(
                    value: 'dark',
                    child: Text(localization.translate('dark')),
                  ),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  if (value == 'dark') {
                    themeNotifier.setTheme(ThemeMode.dark);
                  } else {
                    themeNotifier.setTheme(ThemeMode.light);
                  }
                  userService.updatePreferences(themeMode: value);
                },
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    textStyle: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onPressed: () => _logout(context),
                  child: Text(localization.translate('logout')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingDropdown extends StatelessWidget {
  const _SettingDropdown({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String value;
  final List<DropdownMenuItem<String>> items;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: DropdownButton<String>(
        value: value,
        items: items,
        onChanged: onChanged,
        underline: const SizedBox.shrink(),
        isExpanded: true,
        borderRadius: BorderRadius.circular(22),
        style: theme.textTheme.bodyLarge,
      ),
    );
  }
}
