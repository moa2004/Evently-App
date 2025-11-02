import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/models/event.dart';
import '../../../core/models/event_category.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/services/event_service.dart';
import '../../../core/utils/location_utils.dart';
import '../../../core/widgets/network_asset_image.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? _controller;
  Event? _selectedEvent;
  bool _locationPermissionGranted = false;
  bool _isLocating = false;
  Set<EventCategoryType> _visibleCategories = EventCategoryType.values.toSet();

  bool get _canShowMap =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;

  void _onMapCreated(GoogleMapController controller) {
    _controller = controller;
  }

  void _onEventTap(Event event) {
    setState(() => _selectedEvent = event);
    _controller?.animateCamera(CameraUpdate.newLatLngZoom(event.location, 14));
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _primeLocationPermission();
    });
  }

  Future<void> _primeLocationPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    final granted =
        permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
    if (mounted) {
      setState(() => _locationPermissionGranted = granted);
    }
  }

  Future<void> _centerOnUser() async {
    if (!mounted || _isLocating) return;
    final localization = context.l10n;
    setState(() => _isLocating = true);

    try {
      final hasPermission = await _ensureLocationPermission();
      if (!hasPermission) return;
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      final target = LatLng(position.latitude, position.longitude);
      await _controller?.animateCamera(CameraUpdate.newLatLngZoom(target, 15));
    } on PermissionDefinitionsNotFoundException {
      _showSnackBar(localization.translate('locationPermissionDenied'));
    } on LocationServiceDisabledException {
      _showSnackBar(localization.translate('locationServicesDisabled'));
    } catch (_) {
      _showSnackBar(localization.translate('locationError'));
    } finally {
      if (mounted) {
        setState(() => _isLocating = false);
      }
    }
  }

  Future<bool> _ensureLocationPermission() async {
    final localization = context.l10n;
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _showSnackBar(localization.translate('locationServicesDisabled'));
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      _showSnackBar(localization.translate('locationPermissionDenied'));
      return false;
    }

    if (!_locationPermissionGranted && mounted) {
      setState(() => _locationPermissionGranted = true);
    }
    return true;
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openMapFilters() async {
    final result = await showModalBottomSheet<Set<EventCategoryType>>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) =>
          _MapFiltersSheet(initialSelection: _visibleCategories),
    );

    if (result == null) return;

    final selections = result.isEmpty
        ? EventCategoryType.values.toSet()
        : result;

    if (!mounted) return;

    setState(() {
      _visibleCategories = selections;
      if (_selectedEvent != null &&
          !_visibleCategories.contains(_selectedEvent!.category.type)) {
        _selectedEvent = null;
      }
    });
  }

  void _editEvent(Event event) {
    Navigator.of(context).pushNamed(AppRoutes.editEvent, arguments: event);
  }

  Future<void> _confirmDelete(Event event) async {
    final localization = context.l10n;
    final eventService = context.read<EventService>();
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(localization.translate('delete')),
        content: Text(localization.translate('deleteConfirmation')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(localization.translate('cancel')),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(localization.translate('delete')),
          ),
        ],
      ),
    );

    if (shouldDelete == true) {
      await eventService.removeEvent(event.id);
      if (!mounted) return;
      setState(() => _selectedEvent = null);
    }
  }

  String _locationLabelFor(Event event, AppLocalizations localization) {
    final city = event.city.trim();
    if (city.isEmpty || LocationUtils.looksLikeCoordinate(city)) {
      return localization.translate('locationPlaceholder');
    }
    return city;
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final eventService = context.watch<EventService>();
    final events = eventService.events;
    final localization = context.l10n;

    final filteredEvents = events
        .where((event) => _visibleCategories.contains(event.category.type))
        .toList();

    final target = filteredEvents.isNotEmpty
        ? filteredEvents.first.location
        : const LatLng(30.0444, 31.2357);

    final locationLabels = <String, String>{
      for (final event in filteredEvents)
        event.id: _locationLabelFor(event, localization),
    };

    final markers = filteredEvents
        .map(
          (event) => Marker(
            markerId: MarkerId(event.id),
            position: event.location,
            infoWindow: InfoWindow(
              title: event.title,
              snippet:
                  locationLabels[event.id] ??
                  localization.translate('locationPlaceholder'),
              onTap: () => Navigator.of(
                context,
              ).pushNamed(AppRoutes.eventDetails, arguments: event),
            ),
            onTap: () => _onEventTap(event),
          ),
        )
        .toSet();

    final hasEvents = filteredEvents.isNotEmpty;
    final double eventCarouselHeight = hasEvents ? 162 : 0;
    final double locationButtonBottom = hasEvents
        ? eventCarouselHeight + 48
        : 140;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: _canShowMap
                  ? GoogleMap(
                      onMapCreated: _onMapCreated,
                      initialCameraPosition: CameraPosition(
                        target: target,
                        zoom: 12,
                      ),
                      myLocationButtonEnabled: false,
                      myLocationEnabled: _locationPermissionGranted,
                      zoomControlsEnabled: false,
                      markers: markers,
                    )
                  : _MapPlaceholder(
                      message: localization.translate('mapUnavailable'),
                    ),
            ),
            if (_canShowMap)
              Positioned(
                top: 20,
                right: 16,
                child: _MapActionButton(
                  icon: Icons.settings_rounded,
                  tooltip: localization.translate('mapFilters'),
                  onPressed: _openMapFilters,
                ),
              ),
            if (_canShowMap)
              Positioned(
                left: 24,
                bottom: locationButtonBottom,
                child: _MapActionButton(
                  icon: Icons.navigation_rounded,
                  rotationAngle: -math.pi / 4,
                  tooltip: localization.translate('locateMe'),
                  isLoading: _isLocating,
                  onPressed: _centerOnUser,
                ),
              ),
            if (hasEvents)
              Positioned(
                left: 0,
                right: 0,
                bottom: 16,
                child: _EventCarousel(
                  events: filteredEvents,
                  selectedEventId: _selectedEvent?.id,
                  locationLabels: locationLabels,
                  onCardTap: (event) => _onEventTap(event),
                  onEditTap: _editEvent,
                  onDeleteTap: _confirmDelete,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MapActionButton extends StatelessWidget {
  const _MapActionButton({
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.isLoading = false,
    this.rotationAngle,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String? tooltip;
  final bool isLoading;
  final double? rotationAngle;

  @override
  Widget build(BuildContext context) {
    Widget child = Padding(
      padding: const EdgeInsets.all(18),
      child: isLoading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
          : Transform.rotate(
              angle: rotationAngle ?? 0,
              child: Icon(icon, color: Colors.white, size: 26),
            ),
    );

    if (tooltip != null && tooltip!.isNotEmpty) {
      child = Tooltip(message: tooltip!, child: child);
    }

    return Material(
      color: AppColors.primaryBlue,
      shape: const CircleBorder(),
      elevation: 6,
      child: InkWell(
        onTap: isLoading ? null : onPressed,
        customBorder: const CircleBorder(),
        child: child,
      ),
    );
  }
}

class _MapFiltersSheet extends StatefulWidget {
  const _MapFiltersSheet({required this.initialSelection});

  final Set<EventCategoryType> initialSelection;

  @override
  State<_MapFiltersSheet> createState() => _MapFiltersSheetState();
}

class _MapFiltersSheetState extends State<_MapFiltersSheet> {
  late Set<EventCategoryType> _selection;

  @override
  void initState() {
    super.initState();
    _selection = Set<EventCategoryType>.from(widget.initialSelection);
  }

  void _toggle(EventCategoryType type) {
    setState(() {
      if (_selection.contains(type)) {
        _selection.remove(type);
      } else {
        _selection.add(type);
      }
    });
  }

  void _reset() {
    setState(() {
      _selection = EventCategoryType.values.toSet();
    });
  }

  @override
  Widget build(BuildContext context) {
    final localization = context.l10n;
    final categories = EventCategory.all();
    final theme = context.theme;

    return Container(
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, -12),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    localization.translate('mapFilters'),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed:
                        _selection.length == EventCategoryType.values.length
                        ? null
                        : _reset,
                    child: Text(localization.translate('reset')),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final category in categories)
                    FilterChip(
                      label: Text(category.localizedTitle(localization)),
                      selected: _selection.contains(category.type),
                      onSelected: (_) => _toggle(category.type),
                      selectedColor: AppColors.primaryBlue,
                      checkmarkColor: Colors.white,
                      labelStyle: theme.textTheme.bodyMedium?.copyWith(
                        color: _selection.contains(category.type)
                            ? Colors.white
                            : AppColors.textSecondaryLight,
                        fontWeight: FontWeight.w600,
                      ),
                      backgroundColor: theme.cardColor,
                      side: BorderSide(
                        color: _selection.contains(category.type)
                            ? Colors.transparent
                            : AppColors.borderLight,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(_selection),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  child: Text(localization.translate('apply')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EventCarousel extends StatelessWidget {
  const _EventCarousel({
    required this.events,
    required this.selectedEventId,
    required this.locationLabels,
    required this.onCardTap,
    required this.onEditTap,
    required this.onDeleteTap,
  });

  final List<Event> events;
  final String? selectedEventId;
  final Map<String, String> locationLabels;
  final ValueChanged<Event> onCardTap;
  final ValueChanged<Event> onEditTap;
  final ValueChanged<Event> onDeleteTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final localization = context.l10n;

    return SizedBox(
      height: 162,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: events.length,
        separatorBuilder: (_, __) => const SizedBox(width: 16),
        itemBuilder: (context, index) {
          final event = events[index];
          final isSelected = event.id == selectedEventId;
          final locationLabel =
              locationLabels[event.id] ??
              localization.translate('locationPlaceholder');

          return Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(28),
            child: InkWell(
              borderRadius: BorderRadius.circular(28),
              onTap: () => onCardTap(event),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 280,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primaryBlue
                        : AppColors.borderLight,
                    width: isSelected ? 2 : 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryBlue.withValues(alpha: 0.12),
                      blurRadius: 20,
                      offset: const Offset(0, 14),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: SizedBox(
                            width: 64,
                            height: 64,
                            child: NetworkAssetImage(path: event.imagePath),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  _CategoryBadge(
                                    label: event.category.localizedTitle(
                                      localization,
                                    ),
                                  ),
                                  const Spacer(),
                                  _EventMenuButton(
                                    onEdit: () => onEditTap(event),
                                    onDelete: () => onDeleteTap(event),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                event.title,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  height: 1.2,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        const Icon(
                          Icons.place,
                          size: 18,
                          color: AppColors.primaryBlue,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            locationLabel,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondaryLight,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

enum _EventMenuAction { edit, delete }

class _EventMenuButton extends StatelessWidget {
  const _EventMenuButton({required this.onEdit, required this.onDelete});

  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<_EventMenuAction>(
      icon: const Icon(
        Icons.more_vert_outlined,
        color: AppColors.primaryBlue,
        size: 20,
      ),
      padding: EdgeInsets.zero,
      offset: const Offset(0, 10),
      onSelected: (action) {
        switch (action) {
          case _EventMenuAction.edit:
            onEdit();
            break;
          case _EventMenuAction.delete:
            onDelete();
            break;
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: _EventMenuAction.edit,
          child: Text(context.l10n.translate('edit')),
        ),
        PopupMenuItem(
          value: _EventMenuAction.delete,
          child: Text(context.l10n.translate('delete')),
        ),
      ],
    );
  }
}

class _CategoryBadge extends StatelessWidget {
  const _CategoryBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primaryBlue.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: theme.textTheme.bodySmall?.copyWith(
          color: AppColors.primaryBlue,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _MapPlaceholder extends StatelessWidget {
  const _MapPlaceholder({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Container(
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.surfaceLight, AppColors.backgroundLight],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Text(
          message,
          style: theme.textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
