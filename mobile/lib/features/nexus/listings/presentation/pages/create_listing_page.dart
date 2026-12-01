import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/di/injection.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../domain/entities/listing_entity.dart';
import '../cubit/create_listing_cubit.dart';

class CreateListingPage extends StatelessWidget {
  const CreateListingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<CreateListingCubit>(),
      child: const _CreateListingView(),
    );
  }
}

class _CreateListingView extends StatefulWidget {
  const _CreateListingView();

  @override
  State<_CreateListingView> createState() => _CreateListingViewState();
}

class _CreateListingViewState extends State<_CreateListingView> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _imageUrlCtrl = TextEditingController();

  static const _categories = [
    'GPU',
    'CPU',
    'Motherboard',
    'RAM',
    'Storage',
    'PSU',
    'Case',
    'Cooling',
    'Peripherals',
    'Other',
  ];

  String _selectedCategory = 'GPU';
  ListingCondition _selectedCondition = ListingCondition.likeNew;
  bool _isNegotiable = true;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    _locationCtrl.dispose();
    _imageUrlCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final price = double.tryParse(_priceCtrl.text.trim()) ?? 0;
    final imageUrl = _imageUrlCtrl.text.trim();

    context.read<CreateListingCubit>().submitListing(
          title: _titleCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          price: price,
          category: _selectedCategory,
          condition: _selectedCondition,
          images: imageUrl.isNotEmpty ? [imageUrl] : const [],
          location: _locationCtrl.text.trim().isNotEmpty
              ? _locationCtrl.text.trim()
              : null,
          isNegotiable: _isNegotiable,
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceBase,
        title: const Text(
          'Create Nexus Listing',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: BlocConsumer<CreateListingCubit, CreateListingState>(
        listener: (context, state) {
          if (state is CreateListingSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Listing published to Nexus!'),
                backgroundColor: AppColors.stateSuccess,
              ),
            );
            context.pop(true);
          } else if (state is CreateListingError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.stateError,
              ),
            );
          }
        },
        builder: (context, state) {
          final isSubmitting = state is CreateListingSubmitting;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildField(
                    controller: _titleCtrl,
                    label: 'Title',
                    hint: 'e.g. RTX 4070 Ti Super 16GB',
                    validator: (v) => (v == null || v.trim().length < 3)
                        ? 'Enter at least 3 characters'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  _buildField(
                    controller: _priceCtrl,
                    label: 'Price (EGP)',
                    hint: 'e.g. 28500',
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      final p = double.tryParse(v?.trim() ?? '');
                      if (p == null || p <= 0) return 'Enter a valid price';
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedCategory,
                    dropdownColor: AppColors.surfaceCard,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: _inputDecoration('Category'),
                    items: _categories
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _selectedCategory = v);
                    },
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<ListingCondition>(
                    initialValue: _selectedCondition,
                    dropdownColor: AppColors.surfaceCard,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: _inputDecoration('Condition'),
                    items: ListingCondition.values
                        .map((c) => DropdownMenuItem(
                              value: c,
                              child: Text(c.label),
                            ))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _selectedCondition = v);
                    },
                  ),
                  const SizedBox(height: 14),
                  _buildField(
                    controller: _locationCtrl,
                    label: 'Location (Optional)',
                    hint: 'e.g. Cairo, Nasr City',
                  ),
                  const SizedBox(height: 14),
                  _buildField(
                    controller: _imageUrlCtrl,
                    label: 'Image URL (Optional)',
                    hint: 'https://...',
                  ),
                  const SizedBox(height: 14),
                  _buildField(
                    controller: _descCtrl,
                    label: 'Description',
                    hint: 'Specs, warranty, usage history...',
                    maxLines: 4,
                    validator: (v) => (v == null || v.trim().length < 10)
                        ? 'Enter at least 10 characters'
                        : null,
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Price is negotiable',
                      style: TextStyle(color: AppColors.textPrimary),
                    ),
                    activeThumbColor: AppColors.primaryCyan,
                    value: _isNegotiable,
                    onChanged: (v) => setState(() => _isNegotiable = v),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: isSubmitting ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryCyan,
                      foregroundColor: AppColors.onPrimary,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: isSubmitting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.onPrimary,
                            ),
                          )
                        : const Text(
                            'Publish Listing',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    String? hint,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      style: const TextStyle(color: AppColors.textPrimary),
      decoration: _inputDecoration(label, hint: hint),
    );
  }

  InputDecoration _inputDecoration(String label, {String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: const TextStyle(color: AppColors.textSecondary),
      hintStyle: const TextStyle(color: AppColors.textMuted),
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
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primaryCyan),
      ),
    );
  }
}
