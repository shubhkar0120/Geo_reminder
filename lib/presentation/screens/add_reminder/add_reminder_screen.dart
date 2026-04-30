// ─────────────────────────────────────────────────────────────────────────────
// add_reminder_screen.dart
// Form for creating or editing a reminder.
// Uses latlong2.LatLng — no Google Maps API required.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/location_utils.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../domain/entities/reminder.dart';
import '../../blocs/reminder/reminder_bloc.dart';
import 'widgets/radius_slider.dart';
import 'widgets/repeat_dropdown.dart';

class AddReminderScreen extends StatefulWidget {
  const AddReminderScreen({super.key, this.reminderId});

  /// If not null, the screen operates in edit mode.
  final String? reminderId;

  @override
  State<AddReminderScreen> createState() => _AddReminderScreenState();
}

class _AddReminderScreenState extends State<AddReminderScreen> {
  final _formKey   = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl  = TextEditingController();
  final _locCtrl   = TextEditingController();

  double  _radius     = AppConstants.defaultRadius;
  String  _repeatType = AppConstants.repeatOnce;
  LatLng? _selectedLocation; // latlong2 LatLng
  bool    _isLoading  = false;

  bool get _isEdit => widget.reminderId != null;

  @override
  void initState() {
    super.initState();
    _loadDefaults();
    if (_isEdit) _populateExistingReminder();
  }

  /// Pre-fills the radius from Settings default.
  Future<void> _loadDefaults() async {
    final prefs = await SharedPreferences.getInstance();
    final r = prefs.getDouble(AppConstants.keyDefaultRadius);
    if (r != null && mounted) setState(() => _radius = r);
  }

  /// Populates form fields when editing an existing reminder.
  void _populateExistingReminder() {
    final state = context.read<ReminderBloc>().state;
    if (state is! ReminderLoaded) return;
    final r = state.reminders
        .cast<Reminder?>()
        .firstWhere((r) => r?.id == widget.reminderId, orElse: () => null);
    if (r == null) return;

    _titleCtrl.text = r.title;
    _descCtrl.text  = r.description;
    _locCtrl.text   = r.locationName;
    _radius         = r.radius;
    _repeatType     = r.repeatType;
    _selectedLocation = LatLng(r.latitude, r.longitude);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _locCtrl.dispose();
    super.dispose();
  }

  // ── Navigation ────────────────────────────────────────────────────────────

  /// Opens Map Picker and awaits the selected position.
  Future<void> _pickLocation() async {
    final result = await context.push<Map<String, dynamic>>('/home/map-picker');
    if (result == null) return;
    setState(() {
      _selectedLocation = result['latLng'] as LatLng;
      _locCtrl.text     = result['name']   as String? ?? '';
    });
  }

  // ── Save ──────────────────────────────────────────────────────────────────

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedLocation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.locationRequired)),
      );
      return;
    }

    setState(() => _isLoading = true);

    // Determine createdAt — preserve original for edits.
    DateTime createdAt = DateTime.now();
    if (_isEdit) {
      final s = context.read<ReminderBloc>().state;
      if (s is ReminderLoaded) {
        final original = s.reminders
            .cast<Reminder?>()
            .firstWhere((r) => r?.id == widget.reminderId, orElse: () => null);
        if (original != null) createdAt = original.createdAt;
      }
    }

    final reminder = Reminder(
      id:           _isEdit ? widget.reminderId! : const Uuid().v4(),
      title:        _titleCtrl.text.trim(),
      description:  _descCtrl.text.trim(),
      latitude:     _selectedLocation!.latitude,
      longitude:    _selectedLocation!.longitude,
      radius:       _radius,
      isActive:     true,
      isTriggered:  false,
      repeatType:   _repeatType,
      createdAt:    createdAt,
      locationName: _locCtrl.text.trim(),
    );

    if (_isEdit) {
      context.read<ReminderBloc>().add(UpdateReminderEvent(reminder));
    } else {
      context.read<ReminderBloc>().add(AddReminderEvent(reminder));
    }

    setState(() => _isLoading = false);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isEdit ? AppStrings.reminderUpdated : AppStrings.reminderSaved,
        ),
      ),
    );
    context.pop();
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? AppStrings.editReminder : AppStrings.addReminder),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Title
            CustomTextField(
              label:      AppStrings.titleLabel,
              hint:       AppStrings.titleHint,
              controller: _titleCtrl,
              validator:  (v) => (v == null || v.trim().isEmpty)
                  ? AppStrings.fieldRequired
                  : null,
            ),

            const SizedBox(height: 16),

            // Description
            CustomTextField(
              label:      AppStrings.descriptionLabel,
              hint:       AppStrings.descriptionHint,
              controller: _descCtrl,
              maxLines:   3,
            ),

            const SizedBox(height: 16),

            // Location picker (tapping opens OSM map)
            CustomTextField(
              label:      AppStrings.locationLabel,
              hint:       'Tap to pick on map',
              controller: _locCtrl,
              readOnly:   true,
              onTap:      _pickLocation,
              suffixIcon: IconButton(
                icon: const Icon(Icons.map_outlined),
                onPressed: _pickLocation,
              ),
              validator: (v) =>
                  _selectedLocation == null ? AppStrings.locationRequired : null,
            ),

            // Coordinates preview
            if (_selectedLocation != null) ...[
              const SizedBox(height: 4),
              Text(
                LocationUtils.formatCoordinates(
                  _selectedLocation!.latitude,
                  _selectedLocation!.longitude,
                ),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color:
                          Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ],

            const SizedBox(height: 20),

            // Radius slider
            RadiusSlider(
              value:     _radius,
              onChanged: (v) => setState(() => _radius = v),
            ),

            const SizedBox(height: 20),

            // Repeat type
            RepeatDropdown(
              value:     _repeatType,
              onChanged: (v) => setState(() => _repeatType = v),
            ),

            const SizedBox(height: 32),

            // Save button
            CustomButton(
              label:     AppStrings.save,
              icon:      Icons.save_rounded,
              onPressed: _save,
              isLoading: _isLoading,
            ),
          ],
        ),
      ),
    );
  }
}
