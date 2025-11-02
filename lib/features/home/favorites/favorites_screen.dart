import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/services/event_service.dart';
import '../../../core/widgets/event_card.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_handleQueryChanged);
  }

  @override
  void dispose() {
    _searchController
      ..removeListener(_handleQueryChanged)
      ..dispose();
    super.dispose();
  }

  void _handleQueryChanged() {
    final text = _searchController.text.trim().toLowerCase();
    if (text == _query) return;
    setState(() => _query = text);
  }

  @override
  Widget build(BuildContext context) {
    final eventService = context.watch<EventService>();
    final favorites = eventService.favorites;
    final localization = context.l10n;
    final theme = context.theme;

    final filteredFavorites = favorites.where((event) {
      if (_query.isEmpty) return true;
      final lowerTitle = event.title.toLowerCase();
      final lowerCity = event.city.toLowerCase();
      return lowerTitle.contains(_query) || lowerCity.contains(_query);
    }).toList();

    final content = filteredFavorites.isEmpty
        ? Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                favorites.isEmpty
                    ? localization.translate('noFavoritesMessage')
                    : localization.translate('searchEvents'),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: AppColors.textSecondaryLight,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          )
        : ListView.builder(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 100),
            itemCount: filteredFavorites.length,
            itemBuilder: (context, index) {
              final event = filteredFavorites[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: EventCard(
                  event: event,
                  onTap: () => Navigator.of(
                    context,
                  ).pushNamed(AppRoutes.eventDetails, arguments: event),
                ),
              );
            },
          );

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
          child: _FavoritesSearchField(
            controller: _searchController,
            hint: localization.translate('searchEvents'),
          ),
        ),
        Expanded(child: content),
      ],
    );
  }
}

class _FavoritesSearchField extends StatelessWidget {
  const _FavoritesSearchField({required this.controller, required this.hint});

  final TextEditingController controller;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final borderColor = AppColors.primaryBlue.withValues(alpha: 0.18);

    return TextField(
      controller: controller,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.search, color: AppColors.primaryBlue),
        suffixIcon: ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, child) {
            if (value.text.isEmpty) return const SizedBox.shrink();
            return IconButton(
              icon: const Icon(Icons.close, color: AppColors.primaryBlue),
              onPressed: controller.clear,
            );
          },
        ),
        hintText: hint,
        filled: true,
        fillColor: theme.cardColor,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: const BorderSide(
            color: AppColors.primaryBlue,
            width: 1.4,
          ),
        ),
      ),
    );
  }
}
