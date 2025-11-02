import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/models/event.dart';
import '../../../core/models/event_category.dart';
import '../../../core/services/event_service.dart';
import '../../../core/utils/location_utils.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/category_chip.dart';
import '../../../core/widgets/primary_button.dart';

class EditEventScreen extends StatefulWidget {
  const EditEventScreen({super.key, this.event});

  final Event? event;

  @override
  State<EditEventScreen> createState() => _EditEventScreenState();
}

class _EditEventScreenState extends State<EditEventScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _locationController;
  late final TextEditingController _dateController;
  late final TextEditingController _timeController;

  EventCategoryType _selectedCategory = EventCategoryType.bookClub;
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  LatLng? _pickedLatLng;
  bool _isSubmitting = false;
  bool _initialized = false;
  bool _resolvingLocation = false;

  bool get _canShowMap =>
      !kIsWeb && defaultTargetPlatform != TargetPlatform.linux;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _descriptionController = TextEditingController();
    _locationController = TextEditingController();
    _dateController = TextEditingController();
    _timeController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    final eventService = context.watch<EventService>();
    final navigationEvent =
        widget.event ?? ModalRoute.of(context)?.settings.arguments as Event?;
    final resolvedEvent = navigationEvent == null
        ? null
        : eventService.findById(navigationEvent.id) ?? navigationEvent;
    if (resolvedEvent != null) {
      _applyEvent(resolvedEvent);
      _initialized = true;
    }
  }

  void _applyEvent(Event event) {
    _selectedCategory = event.category.type;
    _selectedDate = event.dateTime;
    _selectedTime = TimeOfDay.fromDateTime(event.dateTime);
    _pickedLatLng = event.location;
    _titleController.text = event.title;
    _descriptionController.text = event.description;
    _locationController.text = event.city;
    _dateController.text = MaterialLocalizations.of(
      context,
    ).formatCompactDate(event.dateTime);
    _timeController.text = _selectedTime.format(context);
    if (LocationUtils.looksLikeCoordinate(event.city)) {
      _hydrateLocationLabel(event.location);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) {
      setState(() {
        _selectedDate = date;
        _dateController.text = MaterialLocalizations.of(
          context,
        ).formatCompactDate(date);
      });
    }
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (time != null) {
      setState(() {
        _selectedTime = time;
        _timeController.text = time.format(context);
      });
    }
  }

  Future<void> _pickLocation() async {
    if (!_canShowMap) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.translate('mapUnavailable')),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final result = await showModalBottomSheet<LatLng>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _LocationPickerSheet(initialLatLng: _pickedLatLng),
    );
    if (result != null) {
      setState(() {
        _pickedLatLng = result;
        _resolvingLocation = true;
      });
      final resolvedName = await LocationUtils.resolveReadableLocation(result);
      if (!mounted) return;
      setState(() {
        _resolvingLocation = false;
        _locationController.text =
            resolvedName ?? LocationUtils.coordinateFallback(result);
      });
    }
  }

  Future<void> _hydrateLocationLabel(LatLng location) async {
    setState(() => _resolvingLocation = true);
    final resolved = await LocationUtils.resolveReadableLocation(location);
    if (!mounted) return;
    setState(() {
      _resolvingLocation = false;
      if (resolved != null && resolved.isNotEmpty) {
        _locationController.text = resolved;
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final eventService = context.read<EventService>();
    final navigationEvent =
        widget.event ?? ModalRoute.of(context)?.settings.arguments as Event?;
    final currentEvent = navigationEvent == null
        ? null
        : eventService.findById(navigationEvent.id) ?? navigationEvent;

    if (currentEvent == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.translate('eventDetails'))),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final category = EventCategory.fromType(_selectedCategory);
    final updatedEvent = currentEvent.copyWith(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      category: category,
      dateTime: DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      ),
      city: _locationController.text.trim().isEmpty
          ? currentEvent.city
          : _locationController.text.trim(),
      location: _pickedLatLng ?? currentEvent.location,
      imagePath: category.assetPath,
    );

    try {
      await eventService.updateEvent(updatedEvent);
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final localization = context.l10n;
    final categories = EventCategory.all();

    return Scaffold(
      appBar: AppBar(
        title: Text(localization.translate('updateEvent')),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: categories
                      .map(
                        (category) => CategoryChip(
                          category: category,
                          isSelected: _selectedCategory == category.type,
                          onSelected: (value) =>
                              setState(() => _selectedCategory = value.type),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 28),
                AppTextField(
                  label: localization.translate('title'),
                  hintText: localization.translate('eventTitle'),
                  controller: _titleController,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return localization.translate('fieldRequired');
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                AppTextField(
                  label: localization.translate('description'),
                  hintText: localization.translate('eventDescription'),
                  controller: _descriptionController,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return localization.translate('fieldRequired');
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        label: localization.translate('eventDate'),
                        hintText: localization.translate('chooseDate'),
                        readOnly: true,
                        controller: _dateController,
                        onTap: _pickDate,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: AppTextField(
                        label: localization.translate('eventTime'),
                        hintText: localization.translate('chooseTime'),
                        readOnly: true,
                        controller: _timeController,
                        onTap: _pickTime,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                AppTextField(
                  label: localization.translate('location'),
                  hintText: localization.translate('chooseLocation'),
                  controller: _locationController,
                  readOnly: true,
                  onTap: _pickLocation,
                  suffix: _resolvingLocation
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : const Icon(Icons.map_outlined),
                ),
                const SizedBox(height: 32),
                PrimaryButton(
                  label: localization.translate('updateEvent'),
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
                  onPressed: _isSubmitting ? null : _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LocationPickerSheet extends StatefulWidget {
  const _LocationPickerSheet({this.initialLatLng});

  final LatLng? initialLatLng;

  @override
  State<_LocationPickerSheet> createState() => _LocationPickerSheetState();
}

class _LocationPickerSheetState extends State<_LocationPickerSheet> {
  late LatLng _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialLatLng ?? const LatLng(30.0444, 31.2357);
  }

  @override
  Widget build(BuildContext context) {
    final localization = context.l10n;
    return DraggableScrollableSheet(
      initialChildSize: 0.8,
      maxChildSize: 0.95,
      builder: (_, controller) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Container(
                width: 48,
                height: 6,
                decoration: BoxDecoration(
                  color: AppColors.borderLight,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                localization.translate('tapLocation'),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: _selected,
                      zoom: 13,
                    ),
                    markers: {
                      Marker(
                        markerId: const MarkerId('selected'),
                        position: _selected,
                      ),
                    },
                    onTap: (latLng) => setState(() => _selected = latLng),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                label: localization.translate('updateEvent'),
                onPressed: () => Navigator.of(context).pop(_selected),
              ),
            ],
          ),
        );
      },
    );
  }
}
