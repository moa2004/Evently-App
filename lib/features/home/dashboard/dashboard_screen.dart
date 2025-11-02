import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/localization/locale_notifier.dart';
import '../../../core/models/event.dart';
import '../../../core/models/event_category.dart';
import '../../../core/services/event_service.dart';
import '../../../core/services/user_service.dart';
import '../../../core/theme/theme_notifier.dart';
import '../../../core/widgets/category_chip.dart';
import '../../../core/widgets/event_card.dart';
import '../../../core/routing/app_router.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  EventCategoryType? _selectedCategory;
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserService>().currentUser;
    final eventService = context.watch<EventService>();
    final events = _filteredEvents(eventService.events);
    final localeNotifier = context.watch<LocaleNotifier>();
    final themeNotifier = context.watch<ThemeNotifier>();
    final userName = user?.name ?? 'Evently User';

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _buildHeader(
                context: context,
                name: userName,
                localeNotifier: localeNotifier,
                themeNotifier: themeNotifier,
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildCategoryFilters(context),
                    const SizedBox(height: 24),
                    ...events.map(
                      (event) => Padding(
                        padding: const EdgeInsets.only(bottom: 24),
                        child: EventCard(
                          event: event,
                          onTap: () => Navigator.of(context).pushNamed(
                            AppRoutes.eventDetails,
                            arguments: event,
                          ),
                        ),
                      ),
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

  Widget _buildHeader({
    required BuildContext context,
    required String name,
    required LocaleNotifier localeNotifier,
    required ThemeNotifier themeNotifier,
  }) {
    final localization = context.l10n;
    final theme = context.theme;
    final date = DateFormat('EEEE, MMM d').format(DateTime.now());
    final languageCode = localeNotifier.locale.languageCode.toUpperCase();
    final isDark = themeNotifier.isDark;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          gradient: const LinearGradient(
            colors: [AppColors.primaryBlue, Color(0xFF6F8BFF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${localization.translate('welcomeBack')},',
                      style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      name,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.place, color: Colors.white, size: 18),
                        const SizedBox(width: 6),
                        Text(
                          localization.translate('locationPlaceholder'),
                          style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70),
                        ),
                      ],
                    ),
                  ],
                ),
                const Spacer(),
                Column(
                  children: [
                    Row(
                      children: [
                        _HeaderIconButton(
                          icon: isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                          onTap: themeNotifier.toggleTheme,
                        ),
                        const SizedBox(width: 10),
                        _HeaderLanguageButton(
                          label: languageCode,
                          onTap: localeNotifier.toggle,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              date,
              style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white70),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                color: Colors.white.withValues(alpha: 0.14),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white),
                cursorColor: Colors.white,
                onChanged: (value) => setState(() => _searchQuery = value),
                decoration: InputDecoration(
                  icon: const Icon(Icons.search, color: Colors.white),
                  hintText: localization.translate('searchEvents'),
                  hintStyle: theme.textTheme.bodyMedium?.copyWith(color: Colors.white70),
                  border: InputBorder.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryFilters(BuildContext context) {
    final localization = context.l10n;
    final categories = EventCategory.all();
    final theme = context.theme;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          ChoiceChip(
            label: Text(localization.translate('all')),
            selected: _selectedCategory == null,
            onSelected: (_) => setState(() => _selectedCategory = null),
            labelStyle: theme.textTheme.bodyMedium?.copyWith(
              color: _selectedCategory == null ? Colors.white : AppColors.textSecondaryLight,
              fontWeight: FontWeight.w600,
            ),
            backgroundColor: theme.cardColor,
            selectedColor: AppColors.primaryBlue,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          ),
          const SizedBox(width: 12),
          ...categories.map(
            (category) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: CategoryChip(
                category: category,
                isSelected: _selectedCategory == category.type,
                onSelected: (value) => setState(() => _selectedCategory = value.type),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Event> _filteredEvents(List<Event> events) {
    Iterable<Event> filtered = events;

    if (_selectedCategory != null) {
      filtered = filtered.where((event) => event.category.type == _selectedCategory);
    }

    if (_searchQuery.trim().isNotEmpty) {
      final query = _searchQuery.toLowerCase().trim();
      filtered = filtered.where(
        (event) =>
            event.title.toLowerCase().contains(query) ||
            event.description.toLowerCase().contains(query),
      );
    }

    return filtered.toList();
  }
}


class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Ink(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
        ),
        padding: const EdgeInsets.all(10),
        child: Icon(icon, color: Colors.white, size: 18),
      ),
    );
  }
}

class _HeaderLanguageButton extends StatelessWidget {
  const _HeaderLanguageButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Ink(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.1,
              ),
        ),
      ),
    );
  }
}




