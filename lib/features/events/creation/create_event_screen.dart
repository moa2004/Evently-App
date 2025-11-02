import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/models/event_category.dart';
import '../../../core/services/event_service.dart';
import '../../../core/utils/location_utils.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/primary_button.dart';

class CreateEventScreen extends StatefulWidget {
  const CreateEventScreen({super.key});

  @override
  State<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _dateController = TextEditingController();
  final _timeController = TextEditingController();

  EventCategoryType _selectedCategory = EventCategoryType.bookClub;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  LatLng? _pickedLatLng;
  bool _isSubmitting = false;
  bool _resolvingLocation = false;

  bool get _canShowMap =>
      !kIsWeb && defaultTargetPlatform != TargetPlatform.linux;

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
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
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
      initialTime: _selectedTime ?? TimeOfDay.now(),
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
      final localization = context.l10n;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(localization.translate('mapUnavailable')),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    final result = await showModalBottomSheet<LatLng>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _LocationPickerSheet(initialLatLng: _pickedLatLng),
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

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final localization = context.l10n;
    final date = _selectedDate ?? DateTime.now();
    final time = _selectedTime ?? TimeOfDay.now();
    final dateTime = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );

    setState(() => _isSubmitting = true);
    final eventService = context.read<EventService>();
    final category = EventCategory.fromType(_selectedCategory);
    final city = _locationController.text.isNotEmpty
        ? _locationController.text
        : localization.translate('locationPlaceholder');
    final location = _pickedLatLng ?? const LatLng(30.0444, 31.2357);

    try {
      await eventService.createEvent(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _selectedCategory,
        dateTime: dateTime,
        city: city,
        location: location,
        imagePath: category.assetPath,
      );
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
    final selectedCategory = EventCategory.fromType(_selectedCategory);

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(localization.translate('createEvent')),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: _CreateEventHero(
                    key: ValueKey<EventCategoryType>(_selectedCategory),
                    assetPath: selectedCategory.assetPath,
                    title: selectedCategory.localizedTitle(localization),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 48,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final category = categories[index];
                      final isSelected = _selectedCategory == category.type;
                      return _CategoryPill(
                        label: category.localizedTitle(localization),
                        isSelected: isSelected,
                        onTap: () =>
                            setState(() => _selectedCategory = category.type),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 28),
                AppTextField(
                  label: localization.translate('title'),
                  hintText: localization.translate('eventTitle'),
                  controller: _titleController,
                  prefix: const Icon(Icons.text_fields_outlined),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return localization.translate('fieldRequired');
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                AppTextField(
                  label: localization.translate('description'),
                  hintText: localization.translate('eventDescription'),
                  controller: _descriptionController,
                  prefix: const Icon(Icons.description_outlined),
                  minLines: 4,
                  maxLines: 6,
                  keyboardType: TextInputType.multiline,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return localization.translate('fieldRequired');
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                Column( 
                  children: [
                    _PickerTile( 
                      label: localization.translate('eventDate'),
                      value: _dateController.text.isEmpty
                          ? localization.translate('chooseDate')
                          : _dateController.text,
                      icon: Icons.event_available_outlined,
                      isPlaceholder: _dateController.text.isEmpty,
                      onTap: _pickDate,
                    ),
                    const SizedBox(height: 16), 
                    _PickerTile( 
                      label: localization.translate('eventTime'),
                      value: _timeController.text.isEmpty
                          ? localization.translate('chooseTime')
                          : _timeController.text,
                      icon: Icons.schedule_outlined,
                      isPlaceholder: _timeController.text.isEmpty,
                      onTap: _pickTime,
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
                  prefix: const Icon(Icons.place_outlined),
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
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return localization.translate('fieldRequired');
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),
                PrimaryButton(
                  label: localization.translate('addEvent'),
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

class _CreateEventHero extends StatelessWidget {
  const _CreateEventHero({
    super.key,
    required this.assetPath,
    required this.title,
  });

  final String assetPath;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              assetPath,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: AppColors.primaryBlue.withValues(alpha: 0.1),
                alignment: Alignment.center,
                child: Icon(
                  Icons.image_not_supported_outlined,
                  color: AppColors.primaryBlue.withValues(alpha: 0.6),
                  size: 48,
                ),
              ),
            ),
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.transparent, Colors.black54],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              bottom: 24,
              child: Text(
                title,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  height: 1.1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryBlue : Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: isSelected ? AppColors.primaryBlue : AppColors.borderLight,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppColors.primaryBlue.withValues(alpha: 0.24),
                      blurRadius: 20,
                      offset: const Offset(0, 12),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: isSelected ? Colors.white : AppColors.textSecondaryLight,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _PickerTile extends StatelessWidget {
  const _PickerTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
    required this.isPlaceholder,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;
  final bool isPlaceholder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labelStyle = theme.textTheme.labelLarge?.copyWith(
      color: AppColors.textSecondaryLight,
      fontWeight: FontWeight.w600,
    );
    final valueStyle = theme.textTheme.bodyLarge?.copyWith( 
      color: isPlaceholder
          ? AppColors.textSecondaryLight.withValues(alpha: 0.6)
          : AppColors.primaryBlue,
      fontWeight: FontWeight.w700,
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(28),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, 
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Text(
                label, 
                style: labelStyle,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(icon, color: AppColors.primaryBlue, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      value,
                      style: valueStyle,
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
  }
}

class _LocationPickerSheet extends StatefulWidget {
  const _LocationPickerSheet({this.initialLatLng});

  final LatLng? initialLatLng;

  @override
  State<_LocationPickerSheet> createState() => _LocationPickerSheetState();
}

class _LocationPickerSheetState extends State<_LocationPickerSheet> {
  LatLng? _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialLatLng ?? const LatLng(30.0444, 31.2357);
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.8,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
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
                context.l10n.translate('tapLocation'),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: _selected!,
                      zoom: 13,
                    ),
                    markers: {
                      Marker(
                        markerId: const MarkerId('selected'),
                        position: _selected!,
                      ),
                    },
                    onTap: (position) {
                      setState(() => _selected = position);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                label: context.l10n.translate('addEvent'),
                onPressed: () => Navigator.of(context).pop(_selected),
              ),
            ],
          ),
        );
      },
    );
  }
}