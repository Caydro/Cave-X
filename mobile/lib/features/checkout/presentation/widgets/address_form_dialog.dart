import 'package:flutter/material.dart';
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

  final List<Map<String, dynamic>> _presetLocations = [
    {'name': 'New Cairo', 'city': 'New Cairo / 5th Settl.', 'gov': 'Cairo', 'lat': 30.0131, 'lng': 31.4989},
    {'name': 'Maadi Tech', 'city': 'Maadi Degla', 'gov': 'Cairo', 'lat': 29.9602, 'lng': 31.2569},
    {'name': 'Smart Village', 'city': '6th of October', 'gov': 'Giza', 'lat': 30.0734, 'lng': 31.0184},
    {'name': 'Dokki / Mohandessin', 'city': 'Dokki', 'gov': 'Giza', 'lat': 30.0385, 'lng': 31.2124},
    {'name': 'Nasr City', 'city': 'Nasr City', 'gov': 'Cairo', 'lat': 30.0561, 'lng': 31.3301},
    {'name': 'Alex Smouha', 'city': 'Smouha', 'gov': 'Alexandria', 'lat': 31.2156, 'lng': 29.9553},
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
    _cityController = TextEditingController(text: a?.city ?? 'New Cairo');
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

  void _applyPreset(Map<String, dynamic> preset) {
    setState(() {
      _selectedGovernorate = preset['gov'] as String;
      _cityController.text = preset['city'] as String;
      _latController.text = (preset['lat'] as double).toString();
      _lngController.text = (preset['lng'] as double).toString();
    });
  }

  Future<void> _checkOnGoogleMaps() async {
    final lat = double.tryParse(_latController.text.trim());
    final lng = double.tryParse(_lngController.text.trim());
    final String url;
    if (lat != null && lng != null) {
      url = 'https://www.google.com/maps/search/?api=1&query=$lat,$lng';
    } else {
      final query = Uri.encodeComponent('${_streetController.text.trim()}, ${_cityController.text.trim()}, $_selectedGovernorate, Egypt');
      url = 'https://www.google.com/maps/search/?api=1&query=$query';
    }
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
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
                      hint: 'e.g. New Cairo',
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
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceCard,
                  borderRadius: BorderRadius.circular(10),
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
                            Icon(Icons.pin_drop, size: 16, color: AppColors.primaryCyan),
                            SizedBox(width: 6),
                            Text(
                              'Google Maps Location & GPS Pin',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        TextButton.icon(
                          onPressed: _checkOnGoogleMaps,
                          icon: const Icon(Icons.map, size: 14, color: AppColors.primaryCyan),
                          label: const Text(
                            'Open in Maps',
                            style: TextStyle(fontSize: 11, color: AppColors.primaryCyan, fontWeight: FontWeight.w700),
                          ),
                          style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 28)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Quick-select Egyptian delivery hub or enter custom GPS coordinates:',
                      style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 8),

                    // Preset location chips
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: _presetLocations.map((preset) {
                        return ActionChip(
                          backgroundColor: AppColors.surfaceElevated,
                          side: const BorderSide(color: AppColors.borderSubtle),
                          label: Text(
                            preset['name'] as String,
                            style: const TextStyle(fontSize: 10, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                          ),
                          onPressed: () => _applyPreset(preset),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 10),

                    // Latitude & Longitude inputs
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
