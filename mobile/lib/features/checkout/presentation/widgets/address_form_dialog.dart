import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class AddressFormDialog extends StatefulWidget {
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
    bool isDefault,
  }) onSave;

  const AddressFormDialog({super.key, required this.onSave});

  @override
  State<AddressFormDialog> createState() => _AddressFormDialogState();
}

class _AddressFormDialogState extends State<AddressFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _streetController = TextEditingController();
  final _buildingController = TextEditingController();
  final _floorController = TextEditingController();
  final _apartmentController = TextEditingController();
  final _cityController = TextEditingController();
  final _postalController = TextEditingController();

  String _selectedGovernorate = 'Cairo';
  bool _isDefault = true;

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
  ];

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
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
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
        isDefault: _isDefault,
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Add Shipping Address',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: AppColors.textSecondary),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Recipient Name
              _buildTextField(
                controller: _nameController,
                label: 'Recipient Full Name',
                hint: 'e.g. Ahmed Mostafa',
                validator: (val) => val == null || val.trim().isEmpty ? 'Please enter recipient name' : null,
              ),
              const SizedBox(height: 12),

              // Phone
              _buildTextField(
                controller: _phoneController,
                label: 'Phone Number',
                hint: '+20 10X XXX XXXX',
                keyboardType: TextInputType.phone,
                validator: (val) => val == null || val.trim().isEmpty ? 'Please enter phone number' : null,
              ),
              const SizedBox(height: 12),

              // Governorate & City Row
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Governorate',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceCard,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.borderSubtle),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedGovernorate,
                              isExpanded: true,
                              dropdownColor: AppColors.surfaceElevated,
                              items: _governorates.map((gov) {
                                return DropdownMenuItem(
                                  value: gov,
                                  child: Text(gov, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13)),
                                );
                              }).toList(),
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
                label: 'Street Address',
                hint: 'Street name, landmark',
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
                    'Set as primary delivery address',
                    style: TextStyle(color: AppColors.textPrimary, fontSize: 13),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Save Button
              ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryCyan,
                  foregroundColor: const Color(0xFF001F24),
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Save Shipping Address', style: TextStyle(fontWeight: FontWeight.w800)),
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
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: validator,
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
            filled: true,
            fillColor: AppColors.surfaceCard,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.borderSubtle),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.borderSubtle),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.primaryCyan),
            ),
          ),
        ),
      ],
    );
  }
}
