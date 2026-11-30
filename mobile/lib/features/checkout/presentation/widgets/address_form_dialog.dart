import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/address_entity.dart';

class AddressFormDialog extends StatefulWidget {
  final AddressEntity? initialAddress;
  final Function({
    required String recipientName,
    required String phone,
    required String streetAddress,
    String? buildingNo,
    String? floorNo,
    String? apartmentNo,
    required String city,
    required String stateGovernorate,
    String? postalCode,
    double? latitude,
    double? longitude,
    bool isDefault,
  }) onSave;

  const AddressFormDialog({
    super.key,
    this.initialAddress,
    required this.onSave,
  });

  @override
  State<AddressFormDialog> createState() => _AddressFormDialogState();
}

class _AddressFormDialogState extends State<AddressFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _streetController;
  late final TextEditingController _buildingController;
  late final TextEditingController _floorController;
  late final TextEditingController _apartmentController;
  late final TextEditingController _cityController;
  late final TextEditingController _postalController;
  late final TextEditingController _latController;
  late final TextEditingController _lngController;

  late String _selectedGovernorate;
  late bool _isDefault;

  final List<String> _governorates = [
    'Cairo',
    'Giza',
    'Alexandria',
    'Qalyubia',
    'Sharqia',
    'Dakahlia',
    'Gharbia',
    'Monufia',
    'Beheira',
    'Ismailia',
    'Port Said',
    'Suez',
    'Red Sea',
    'South Sinai',
    'Fayoum',
    'Beni Suef',
    'Minya',
    'Asyut',
    'Sohag',
    'Qena',
    'Luxor',
    'Aswan',
  ];

  static const List<Map<String, dynamic>> _allEgyptianLocations = [
    // Cairo
    {'name': 'New Cairo (5th Settlement / Tagamoa)', 'city': '5th Settlement', 'gov': 'Cairo', 'lat': 30.0131, 'lng': 31.4989},
    {'name': 'New Cairo (1st Settlement)', 'city': '1st Settlement', 'gov': 'Cairo', 'lat': 30.0617, 'lng': 31.4689},
    {'name': 'Madinaty', 'city': 'Madinaty', 'gov': 'Cairo', 'lat': 30.1065, 'lng': 31.6372},
    {'name': 'Al Rehab City', 'city': 'Al Rehab', 'gov': 'Cairo', 'lat': 30.0611, 'lng': 31.4939},
    {'name': 'Maadi / Degla Tech Hub', 'city': 'Maadi Degla', 'gov': 'Cairo', 'lat': 29.9602, 'lng': 31.2569},
    {'name': 'Maadi / Corniche', 'city': 'Maadi Corniche', 'gov': 'Cairo', 'lat': 29.9721, 'lng': 31.2483},
    {'name': 'Nasr City (Madinet Nasr)', 'city': 'Nasr City', 'gov': 'Cairo', 'lat': 30.0561, 'lng': 31.3301},
    {'name': 'Heliopolis (Masr El Gedida)', 'city': 'Heliopolis', 'gov': 'Cairo', 'lat': 30.0898, 'lng': 31.3285},
    {'name': 'Sheraton Heliopolis', 'city': 'Sheraton', 'gov': 'Cairo', 'lat': 30.1077, 'lng': 31.3812},
    {'name': 'Zamalek Island', 'city': 'Zamalek', 'gov': 'Cairo', 'lat': 30.0637, 'lng': 31.2185},
    {'name': 'Downtown (Wust El Balad)', 'city': 'Downtown', 'gov': 'Cairo', 'lat': 30.0444, 'lng': 31.2357},
    {'name': 'Mokattam & Up-Town', 'city': 'Mokattam', 'gov': 'Cairo', 'lat': 30.0152, 'lng': 31.2995},
    {'name': 'New Administrative Capital', 'city': 'New Capital', 'gov': 'Cairo', 'lat': 30.0167, 'lng': 31.7500},
    {'name': 'El Shorouk City', 'city': 'El Shorouk', 'gov': 'Cairo', 'lat': 30.1264, 'lng': 31.6169},
    {'name': 'Obour City', 'city': 'Al Obour', 'gov': 'Qalyubia', 'lat': 30.2217, 'lng': 31.4789},

    // Giza
    {'name': 'Smart Village (Al Qariya Al Zakiya)', 'city': 'Smart Village', 'gov': 'Giza', 'lat': 30.0734, 'lng': 31.0184},
    {'name': 'Sheikh Zayed City', 'city': 'Sheikh Zayed', 'gov': 'Giza', 'lat': 30.0542, 'lng': 30.9634},
    {'name': '6th of October City', 'city': '6th of October', 'gov': 'Giza', 'lat': 29.9723, 'lng': 30.9465},
    {'name': 'Dokki & Mesaha', 'city': 'Dokki', 'gov': 'Giza', 'lat': 30.0385, 'lng': 31.2124},
    {'name': 'Mohandessin (Lebanon Sq.)', 'city': 'Mohandessin', 'gov': 'Giza', 'lat': 30.0556, 'lng': 31.2017},
    {'name': 'Haram & Pyramids', 'city': 'Al Haram', 'gov': 'Giza', 'lat': 29.9974, 'lng': 31.1856},
    {'name': 'Faisal District', 'city': 'Faisal', 'gov': 'Giza', 'lat': 30.0125, 'lng': 31.1802},

    // Alexandria
    {'name': 'Alexandria / Smouha', 'city': 'Smouha', 'gov': 'Alexandria', 'lat': 31.2156, 'lng': 29.9553},
    {'name': 'Alexandria / Sidi Gaber & Stanley', 'city': 'Sidi Gaber', 'gov': 'Alexandria', 'lat': 31.2238, 'lng': 29.9482},
    {'name': 'Alexandria / Gleem & San Stefano', 'city': 'Gleem', 'gov': 'Alexandria', 'lat': 31.2422, 'lng': 29.9654},
    {'name': 'Alexandria / Miami & Montazah', 'city': 'Miami', 'gov': 'Alexandria', 'lat': 31.2687, 'lng': 30.0075},
    {'name': 'Alexandria / Borg El Arab', 'city': 'Borg El Arab', 'gov': 'Alexandria', 'lat': 30.9167, 'lng': 29.6667},

    // Delta & Canal & Coast
    {'name': 'Mansoura City', 'city': 'Mansoura', 'gov': 'Dakahlia', 'lat': 31.0409, 'lng': 31.3785},
    {'name': 'Tanta City', 'city': 'Tanta', 'gov': 'Gharbia', 'lat': 30.7865, 'lng': 31.0004},
    {'name': 'Zagazig City', 'city': 'Zagazig', 'gov': 'Sharqia', 'lat': 30.5765, 'lng': 31.5041},
    {'name': 'Ismailia City', 'city': 'Ismailia', 'gov': 'Ismailia', 'lat': 30.6043, 'lng': 32.2723},
    {'name': 'Port Said City', 'city': 'Port Said', 'gov': 'Port Said', 'lat': 31.2653, 'lng': 32.3019},
    {'name': 'Suez City', 'city': 'Suez', 'gov': 'Suez', 'lat': 29.9668, 'lng': 32.5498},
    {'name': 'Hurghada / Red Sea', 'city': 'Hurghada', 'gov': 'Red Sea', 'lat': 27.2579, 'lng': 33.8116},
    {'name': 'El Gouna Resort', 'city': 'El Gouna', 'gov': 'Red Sea', 'lat': 27.3949, 'lng': 33.6766},
    {'name': 'Sharm El Sheikh', 'city': 'Sharm El Sheikh', 'gov': 'South Sinai', 'lat': 27.9158, 'lng': 34.3299},
    {'name': 'Asyut City', 'city': 'Asyut', 'gov': 'Asyut', 'lat': 27.1783, 'lng': 31.1859},
    {'name': 'Luxor City', 'city': 'Luxor', 'gov': 'Luxor', 'lat': 25.6872, 'lng': 32.6396},
    {'name': 'Aswan City', 'city': 'Aswan', 'gov': 'Aswan', 'lat': 24.0889, 'lng': 32.8998},
  ];

  @override
  void initState() {
    super.initState();
    final a = widget.initialAddress;
    _nameController = TextEditingController(text: a?.recipientName ?? '');
    _phoneController = TextEditingController(text: a?.phone ?? '+20');
    _streetController = TextEditingController(text: a?.streetAddress ?? '');
    _buildingController = TextEditingController(text: a?.buildingNo ?? '');
    _floorController = TextEditingController(text: a?.floorNo ?? '');
    _apartmentController = TextEditingController(text: a?.apartmentNo ?? '');
    _cityController = TextEditingController(text: a?.city ?? '5th Settlement');
    _postalController = TextEditingController(text: a?.postalCode ?? '');
    _latController = TextEditingController(text: a?.latitude != null ? a!.latitude.toString() : '30.0131');
    _lngController = TextEditingController(text: a?.longitude != null ? a!.longitude.toString() : '31.4989');

    _selectedGovernorate = (a != null && _governorates.contains(a.stateGovernorate)) ? a.stateGovernorate : 'Cairo';
    _isDefault = a?.isDefault ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _streetController.dispose();
    _buildingController.dispose();
    _floorController.dispose();
    _apartmentController.dispose();
    _cityController.dispose();
    _postalController.dispose();
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }

  void _applyLocationPreset(Map<String, dynamic> preset) {
    setState(() {
      _selectedGovernorate = preset['gov'] as String;
      _cityController.text = preset['city'] as String;
      _latController.text = (preset['lat'] as double).toStringAsFixed(4);
      _lngController.text = (preset['lng'] as double).toStringAsFixed(4);
    });
  }

  void _nudgeCoordinate({required bool isLat, required double delta}) {
    final controller = isLat ? _latController : _lngController;
    final currentVal = double.tryParse(controller.text.trim()) ?? (isLat ? 30.0131 : 31.4989);
    final newVal = currentVal + delta;
    setState(() {
      controller.text = newVal.toStringAsFixed(4);
    });
  }

  void _openLocationSelector() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        String searchQuery = '';
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filtered = _allEgyptianLocations.where((loc) {
              final query = searchQuery.toLowerCase().trim();
              if (query.isEmpty) return true;
              final name = (loc['name'] as String).toLowerCase();
              final city = (loc['city'] as String).toLowerCase();
              final gov = (loc['gov'] as String).toLowerCase();
              return name.contains(query) || city.contains(query) || gov.contains(query);
            }).toList();

            return Container(
              height: MediaQuery.of(context).size.height * 0.75,
              decoration: const BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.map_outlined, color: AppColors.primaryCyan, size: 22),
                          SizedBox(width: 8),
                          Text(
                            'Pick Location & GPS Pin',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: AppColors.textSecondary),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Select your district or tech hub to automatically pinpoint exact GPS coordinates:',
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 12),

                  // Search Bar
                  TextField(
                    onChanged: (val) {
                      setModalState(() => searchQuery = val);
                    },
                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'Search (e.g. Zayed, Tagamoa, Maadi, Alex)...',
                      hintStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                      prefixIcon: const Icon(Icons.search, color: AppColors.primaryCyan, size: 18),
                      filled: true,
                      fillColor: AppColors.surfaceCard,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: AppColors.borderSubtle),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: AppColors.borderSubtle),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: AppColors.primaryCyan),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Locations List
                  Expanded(
                    child: filtered.isEmpty
                        ? const Center(
                            child: Text(
                              'No matching Egyptian locations found.',
                              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                            ),
                          )
                        : ListView.separated(
                            itemCount: filtered.length,
                            separatorBuilder: (_, __) => const Divider(color: AppColors.borderSubtle, height: 1),
                            itemBuilder: (context, index) {
                              final item = filtered[index];
                              final isSelected = _cityController.text == item['city'];
                              return ListTile(
                                dense: true,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                leading: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.primaryCyan.withAlpha(40)
                                        : AppColors.surfaceCard,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Icon(
                                    Icons.place_outlined,
                                    color: isSelected ? AppColors.primaryCyan : AppColors.textSecondary,
                                    size: 18,
                                  ),
                                ),
                                title: Text(
                                  item['name'] as String,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                    color: isSelected ? AppColors.primaryCyan : AppColors.textPrimary,
                                  ),
                                ),
                                subtitle: Text(
                                  '${item['gov']}  •  GPS: ${item['lat']}, ${item['lng']}',
                                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                                ),
                                trailing: isSelected
                                    ? const Icon(Icons.check_circle, color: AppColors.primaryCyan, size: 18)
                                    : const Icon(Icons.chevron_right, color: AppColors.borderSubtle, size: 16),
                                onTap: () {
                                  _applyLocationPreset(item);
                                  Navigator.pop(ctx);
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _checkOnGoogleMaps() async {
    final lat = double.tryParse(_latController.text.trim());
    final lng = double.tryParse(_lngController.text.trim());
    final String url;
    if (lat != null && lng != null) {
      url = 'https://www.google.com/maps/search/?api=1&query=$lat,$lng';
    } else {
      final query = Uri.encodeComponent(
        '${_streetController.text.trim()}, ${_cityController.text.trim()}, $_selectedGovernorate, Egypt',
      );
      url = 'https://www.google.com/maps/search/?api=1&query=$query';
    }

    try {
      final uri = Uri.parse(url);
      final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched) {
        final fallback = await launchUrl(uri, mode: LaunchMode.platformDefault);
        if (!fallback) throw Exception('Launch failed');
      }
    } catch (_) {
      // Safe fallback: copy to clipboard when running on emulator or desktop without native channel
      await Clipboard.setData(ClipboardData(text: url));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.surfaceElevated,
            duration: const Duration(seconds: 4),
            content: Row(
              children: [
                const Icon(Icons.check_circle_outline, color: AppColors.primaryCyan, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Maps link copied to clipboard: $url',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        );
      }
    }
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final lat = double.tryParse(_latController.text.trim());
      final lng = double.tryParse(_lngController.text.trim());

      widget.onSave(
        recipientName: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        streetAddress: _streetController.text.trim(),
        buildingNo: _buildingController.text.trim().isEmpty ? null : _buildingController.text.trim(),
        floorNo: _floorController.text.trim().isEmpty ? null : _floorController.text.trim(),
        apartmentNo: _apartmentController.text.trim().isEmpty ? null : _apartmentController.text.trim(),
        city: _cityController.text.trim(),
        stateGovernorate: _selectedGovernorate,
        postalCode: _postalController.text.trim().isEmpty ? null : _postalController.text.trim(),
        latitude: lat,
        longitude: lng,
        isDefault: _isDefault,
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialAddress != null;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: AppColors.primaryCyan, size: 22),
                      const SizedBox(width: 8),
                      Text(
                        isEditing ? 'Edit Shipping Address' : 'New Shipping Address',
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: AppColors.textSecondary),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Text(
                'Enter recipient information and pinpoint your location for delivery.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
              const SizedBox(height: 16),

              // Recipient Name
              _buildTextField(
                controller: _nameController,
                label: 'Recipient Full Name',
                hint: 'e.g. Omar Hassan',
                validator: (val) => val == null || val.trim().isEmpty ? 'Please enter recipient name' : null,
              ),
              const SizedBox(height: 12),

              // Phone Number
              _buildTextField(
                controller: _phoneController,
                label: 'Mobile Phone (+20 Egyptian format)',
                hint: '+201012345678',
                keyboardType: TextInputType.phone,
                validator: (val) => val == null || val.trim().length < 9 ? 'Please enter a valid phone number' : null,
              ),
              const SizedBox(height: 12),

              // Governorate & City Row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Governorate',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceCard,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.borderSubtle),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedGovernorate,
                              isExpanded: true,
                              dropdownColor: AppColors.surfaceElevated,
                              style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                              items: _governorates
                                  .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) setState(() => _selectedGovernorate = val);
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTextField(
                      controller: _cityController,
                      label: 'City / District',
                      hint: 'e.g. 5th Settlement',
                      validator: (val) => val == null || val.trim().isEmpty ? 'Please enter city' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Street Address
              _buildTextField(
                controller: _streetController,
                label: 'Street Address & Landmarks',
                hint: 'Street name, compound, landmark',
                validator: (val) => val == null || val.trim().isEmpty ? 'Please enter street address' : null,
              ),
              const SizedBox(height: 12),

              // Building, Floor, Apartment
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      controller: _buildingController,
                      label: 'Bldg No.',
                      hint: '42',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildTextField(
                      controller: _floorController,
                      label: 'Floor',
                      hint: '3',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildTextField(
                      controller: _apartmentController,
                      label: 'Apt No.',
                      hint: '12',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Google Maps & GPS Pinpoint Section
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceCard,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.pin_drop, size: 18, color: AppColors.primaryCyan),
                            SizedBox(width: 6),
                            Text(
                              'Delivery Location & GPS Coordinates',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        TextButton.icon(
                          onPressed: _checkOnGoogleMaps,
                          icon: const Icon(Icons.open_in_new, size: 14, color: AppColors.primaryCyan),
                          label: const Text(
                            'Maps Link',
                            style: TextStyle(fontSize: 11, color: AppColors.primaryCyan, fontWeight: FontWeight.w700),
                          ),
                          style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 28)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Pin your exact spot for express courier delivery across Egypt:',
                      style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 12),

                    // Big "Pick Place on Map / Hubs" CTA
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _openLocationSelector,
                        icon: const Icon(Icons.explore_outlined, color: AppColors.primaryCyan, size: 18),
                        label: const Text(
                          '📍 Pick Place / District (30+ Egyptian Hubs)',
                          style: TextStyle(
                            color: AppColors.primaryCyan,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.primaryCyan, width: 1.2),
                          backgroundColor: AppColors.primaryCyan.withAlpha(15),
                          minimumSize: const Size(double.infinity, 42),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Quick Preset Chips (Top Hubs)
                    const Text(
                      'Popular Tech & Residential Hubs:',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _buildQuickChip('New Cairo', 30.0131, 31.4989, 'Cairo', '5th Settlement'),
                        _buildQuickChip('Maadi Degla', 29.9602, 31.2569, 'Cairo', 'Maadi Degla'),
                        _buildQuickChip('Smart Village', 30.0734, 31.0184, 'Giza', 'Smart Village'),
                        _buildQuickChip('Sheikh Zayed', 30.0542, 30.9634, 'Giza', 'Sheikh Zayed'),
                        _buildQuickChip('Nasr City', 30.0561, 31.3301, 'Cairo', 'Nasr City'),
                        _buildQuickChip('Alex Smouha', 31.2156, 29.9553, 'Alexandria', 'Smouha'),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Latitude & Longitude inputs with Fine-Tune Nudge Controls
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            controller: _latController,
                            label: 'Latitude',
                            hint: '30.0131',
                            keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildTextField(
                            controller: _lngController,
                            label: 'Longitude',
                            hint: '31.4989',
                            keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // GPS Nudge / Fine-Tuning Buttons (+/- 200m)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Fine-tune pin (~200m):',
                          style: TextStyle(fontSize: 10, color: AppColors.textSecondary),
                        ),
                        const SizedBox(width: 8),
                        _buildNudgeBtn('Lat -', () => _nudgeCoordinate(isLat: true, delta: -0.002)),
                        const SizedBox(width: 4),
                        _buildNudgeBtn('Lat +', () => _nudgeCoordinate(isLat: true, delta: 0.002)),
                        const SizedBox(width: 8),
                        _buildNudgeBtn('Lng -', () => _nudgeCoordinate(isLat: false, delta: -0.002)),
                        const SizedBox(width: 4),
                        _buildNudgeBtn('Lng +', () => _nudgeCoordinate(isLat: false, delta: 0.002)),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Default Address Checkbox
              Row(
                children: [
                  Checkbox(
                    value: _isDefault,
                    activeColor: AppColors.primaryCyan,
                    checkColor: const Color(0xFF001F24),
                    onChanged: (val) => setState(() => _isDefault = val ?? false),
                  ),
                  const Text(
                    'Set as primary / active delivery location',
                    style: TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Submit Button
              ElevatedButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.check, size: 18),
                label: Text(isEditing ? 'Save Changes' : 'Save Shipping Address'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryCyan,
                  foregroundColor: const Color(0xFF001F24),
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickChip(String label, double lat, double lng, String gov, String city) {
    return ActionChip(
      backgroundColor: AppColors.surfaceElevated,
      side: const BorderSide(color: AppColors.borderSubtle),
      label: Text(
        label,
        style: const TextStyle(fontSize: 10, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
      ),
      onPressed: () {
        _applyLocationPreset({
          'name': label,
          'city': city,
          'gov': gov,
          'lat': lat,
          'lng': lng,
        });
      },
    );
  }

  Widget _buildNudgeBtn(String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.primaryCyan),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: validator,
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
            filled: true,
            fillColor: AppColors.surfaceCard,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.borderSubtle),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.borderSubtle),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.primaryCyan),
            ),
          ),
        ),
      ],
    );
  }
}
