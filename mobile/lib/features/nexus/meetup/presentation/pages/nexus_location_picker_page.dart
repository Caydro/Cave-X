import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../../core/di/injection.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../listings/presentation/widgets/nexus_glass_card.dart';
import '../../domain/entities/safe_spot_entity.dart';
import '../cubit/meetup_cubit.dart';

class NexusLocationPickerPage extends StatelessWidget {
  final int dealId;

  const NexusLocationPickerPage({super.key, required this.dealId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<MeetupCubit>()..fetchSafeSpots(),
      child: _LocationPickerView(dealId: dealId),
    );
  }
}

class _LocationPickerView extends StatefulWidget {
  final int dealId;

  const _LocationPickerView({required this.dealId});

  @override
  State<_LocationPickerView> createState() => _LocationPickerViewState();
}

class _LocationPickerViewState extends State<_LocationPickerView> {
  final _searchController = TextEditingController();
  final _placeNameController = TextEditingController();
  final _addressController = TextEditingController();
  final _latController = TextEditingController(text: '30.0444');
  final _lngController = TextEditingController(text: '31.2357');
  final _noteController = TextEditingController();

  List<SafeSpotEntity> _allSpots = const [];
  SafeSpotEntity? _selectedSpot;
  String _searchQuery = '';
  late DateTime _selectedDateTime;

  @override
  void initState() {
    super.initState();
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    _selectedDateTime = DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 14, 0);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _placeNameController.dispose();
    _addressController.dispose();
    _latController.dispose();
    _lngController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  bool get _isLateNightHour =>
      _selectedDateTime.hour >= 22 || _selectedDateTime.hour < 6;

  void _selectSafeSpot(SafeSpotEntity spot) {
    setState(() {
      _selectedSpot = spot;
      _placeNameController.text = spot.name;
      _addressController.text = spot.address;
      _latController.text = spot.lat.toStringAsFixed(6);
      _lngController.text = spot.lng.toStringAsFixed(6);
    });
  }

  void _nudgeCoordinates(double dLat, double dLng) {
    final currentLat = double.tryParse(_latController.text.trim()) ?? 30.0444;
    final currentLng = double.tryParse(_lngController.text.trim()) ?? 31.2357;
    setState(() {
      _selectedSpot = null;
      _latController.text = (currentLat + dLat).toStringAsFixed(6);
      _lngController.text = (currentLng + dLng).toStringAsFixed(6);
    });
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final maxDate = now.add(const Duration(days: 14));
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime.isAfter(maxDate) ? maxDate : _selectedDateTime,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(maxDate.year, maxDate.month, maxDate.day),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.primaryCyan,
            onPrimary: AppColors.onPrimary,
            surface: AppColors.surfaceCard,
            onSurface: AppColors.textPrimary,
          ),
        ),
        child: child!,
      ),
    );
    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.primaryCyan,
            onPrimary: AppColors.onPrimary,
            surface: AppColors.surfaceCard,
            onSurface: AppColors.textPrimary,
          ),
        ),
        child: child!,
      ),
    );
    if (pickedTime == null || !mounted) return;

    final combined = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );

    if (!combined.isAfter(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please choose a future date and time.'),
          backgroundColor: AppColors.stateError,
        ),
      );
      return;
    }

    if (combined.isAfter(DateTime.now().add(const Duration(days: 14)))) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Meetup must be scheduled within the next 14 days.'),
          backgroundColor: AppColors.stateError,
        ),
      );
      return;
    }

    setState(() => _selectedDateTime = combined);
  }

  void _submit(BuildContext context) {
    final placeName = _placeNameController.text.trim();
    final address = _addressController.text.trim();
    final lat = double.tryParse(_latController.text.trim());
    final lng = double.tryParse(_lngController.text.trim());

    if (placeName.isEmpty || address.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a Safe Spot or enter a place name and address.'),
          backgroundColor: AppColors.stateError,
        ),
      );
      return;
    }

    if (lat == null || lng == null || lat < -90 || lat > 90 || lng < -180 || lng > 180) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter valid GPS coordinates.'),
          backgroundColor: AppColors.stateError,
        ),
      );
      return;
    }

    final now = DateTime.now();
    if (!_selectedDateTime.isAfter(now) ||
        _selectedDateTime.isAfter(now.add(const Duration(days: 14)))) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Meetup time must be in the future and within 14 days.'),
          backgroundColor: AppColors.stateError,
        ),
      );
      return;
    }

    context.read<MeetupCubit>().proposeMeetup(
          widget.dealId,
          placeName: placeName,
          address: address,
          lat: lat,
          lng: lng,
          scheduledAt: _selectedDateTime,
          note: _noteController.text,
          safeSpotId: _selectedSpot?.id,
        );
  }

  @override
  Widget build(BuildContext context) {
    final filteredSpots = _allSpots.where((s) {
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return s.name.toLowerCase().contains(q) ||
          s.address.toLowerCase().contains(q) ||
          s.type.toLowerCase().contains(q);
    }).toList();

    return BlocConsumer<MeetupCubit, MeetupState>(
      listener: (context, state) {
        if (state is SafeSpotsLoaded) {
          setState(() => _allSpots = state.spots);
        } else if (state is MeetupProposed) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Meetup location proposed!'),
              backgroundColor: AppColors.stateSuccess,
            ),
          );
          Navigator.of(context).pop(state.meetup);
        } else if (state is MeetupError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.stateError,
            ),
          );
        }
      },
      builder: (context, state) {
        final isLoadingSpots = state is MeetupLoading && _allSpots.isEmpty;
        final isSubmitting = state is MeetupSubmitting;

        return Scaffold(
          backgroundColor: AppColors.canvas,
          appBar: AppBar(
            backgroundColor: AppColors.surfaceBase,
            title: const Text(
              'Propose Meetup Spot',
              style: TextStyle(color: AppColors.textPrimary),
            ),
            iconTheme: const IconThemeData(color: AppColors.textPrimary),
          ),
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Safety Tip Card
                      NexusGlassCard(
                        borderColor: AppColors.primaryCyan.withValues(alpha: 0.4),
                        padding: const EdgeInsets.all(14),
                        child: const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.verified_user_outlined,
                              color: AppColors.primaryCyan,
                              size: 20,
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Nexus Safe Meetup Protocol',
                                    style: TextStyle(
                                      color: AppColors.textPrimary,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Always meet in well-lit public Safe Spots, test hardware thoroughly before paying, and verify the 4-digit Handshake code.',
                                    style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12,
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Search Bar
                      TextField(
                        controller: _searchController,
                        onChanged: (v) => setState(() => _searchQuery = v.trim()),
                        style: const TextStyle(color: AppColors.textPrimary),
                        decoration: InputDecoration(
                          hintText: 'Search curated Safe Spots (Cairo, Alex...)',
                          hintStyle: const TextStyle(color: AppColors.textMuted),
                          prefixIcon: const Icon(
                            Icons.search,
                            color: AppColors.primaryCyan,
                          ),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(
                                    Icons.clear,
                                    color: AppColors.textMuted,
                                  ),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _searchQuery = '');
                                  },
                                )
                              : null,
                          filled: true,
                          fillColor: AppColors.surfaceCard,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppColors.borderSubtle),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppColors.borderSubtle),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Curated Safe Spots Chips
                      const Text(
                        'Curated Safe Spots',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (isLoadingSpots)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primaryCyan,
                            ),
                          ),
                        )
                      else if (filteredSpots.isEmpty)
                        const Text(
                          'No matching Safe Spots found. You can enter a custom public spot below.',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        )
                      else
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: filteredSpots.map((spot) {
                            final selected = _selectedSpot?.id == spot.id;
                            return ChoiceChip(
                              selected: selected,
                              onSelected: (_) => _selectSafeSpot(spot),
                              selectedColor:
                                  AppColors.primaryCyan.withValues(alpha: 0.2),
                              backgroundColor: AppColors.surfaceCard,
                              side: BorderSide(
                                color: selected
                                    ? AppColors.primaryCyan
                                    : AppColors.borderSubtle,
                              ),
                              avatar: Icon(
                                Icons.shield_outlined,
                                size: 16,
                                color: selected
                                    ? AppColors.primaryCyan
                                    : AppColors.textSecondary,
                              ),
                              label: Text(
                                spot.name,
                                style: TextStyle(
                                  color: selected
                                      ? AppColors.primaryCyan
                                      : AppColors.textPrimary,
                                  fontSize: 12,
                                  fontWeight: selected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      const SizedBox(height: 18),

                      // Place Name & Address
                      _FieldLabel('Place Name'),
                      const SizedBox(height: 6),
                      _DarkInputField(
                        controller: _placeNameController,
                        hint: 'e.g. City Stars Mall - Main Gate',
                        onChanged: (_) {
                          if (_selectedSpot != null) {
                            setState(() => _selectedSpot = null);
                          }
                        },
                      ),
                      const SizedBox(height: 12),

                      _FieldLabel('Address / Landmark'),
                      const SizedBox(height: 6),
                      _DarkInputField(
                        controller: _addressController,
                        hint: 'Street, District, City',
                        onChanged: (_) {
                          if (_selectedSpot != null) {
                            setState(() => _selectedSpot = null);
                          }
                        },
                      ),
                      const SizedBox(height: 16),

                      // GPS Fine-Tuning
                      Row(
                        children: [
                          const Text(
                            'GPS Pin Fine-Tuning',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          TextButton.icon(
                            onPressed: () => _nudgeCoordinates(0.0005, 0.0005),
                            icon: const Icon(
                              Icons.my_location,
                              size: 15,
                              color: AppColors.primaryCyan,
                            ),
                            label: const Text(
                              'Nudge Pin',
                              style: TextStyle(
                                color: AppColors.primaryCyan,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: _DarkInputField(
                              controller: _latController,
                              hint: 'Latitude',
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                                signed: true,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _DarkInputField(
                              controller: _lngController,
                              hint: 'Longitude',
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                                signed: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Date & Time Picker (<= 14 days)
                      _FieldLabel('Scheduled Date & Time (within 14 days)'),
                      const SizedBox(height: 6),
                      NexusGlassCard(
                        onTap: _pickDateTime,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_today_outlined,
                              color: AppColors.primaryCyan,
                              size: 18,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                DateFormat('EEE, MMM d, yyyy • hh:mm a')
                                    .format(_selectedDateTime),
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            const Text(
                              'Change',
                              style: TextStyle(
                                color: AppColors.primaryCyan,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),

                      if (_isLateNightHour) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.stateWarning.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.stateWarning.withValues(alpha: 0.6),
                            ),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.warning_amber_rounded,
                                color: AppColors.stateWarning,
                                size: 20,
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Late-night warning (10 PM – 6 AM): We strongly recommend scheduling meetups during daytime hours in busy public Safe Spots.',
                                  style: TextStyle(
                                    color: AppColors.stateWarning,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),

                      _FieldLabel('Note (Optional)'),
                      const SizedBox(height: 6),
                      _DarkInputField(
                        controller: _noteController,
                        hint: 'e.g. Meet near the main security desk',
                        maxLines: 2,
                      ),
                    ],
                  ),
                ),
              ),

              // Submit CTA
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: AppColors.surfaceBase,
                  border: Border(top: BorderSide(color: AppColors.borderSubtle)),
                ),
                child: SafeArea(
                  top: false,
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: isSubmitting ? null : () => _submit(context),
                      icon: isSubmitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.onPrimary,
                              ),
                            )
                          : const Icon(Icons.location_on_outlined),
                      label: Text(
                        isSubmitting ? 'Sending Proposal...' : 'Propose Meetup',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryCyan,
                        foregroundColor: AppColors.onPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.textSecondary,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _DarkInputField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final int maxLines;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;

  const _DarkInputField({
    required this.controller,
    required this.hint,
    this.maxLines = 1,
    this.keyboardType,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      onChanged: onChanged,
      style: const TextStyle(color: AppColors.textPrimary),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.textMuted),
        filled: true,
        fillColor: AppColors.surfaceCard,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.borderSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.borderSubtle),
        ),
      ),
    );
  }
}
