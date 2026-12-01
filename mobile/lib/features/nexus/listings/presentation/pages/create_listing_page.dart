import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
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

class _PickedPhoto {
  final String localPath;
  String? uploadedUrl;
  bool isUploading;

  _PickedPhoto({
    required this.localPath,
    this.uploadedUrl,
    this.isUploading = false,
  });
}

class _CreateListingViewState extends State<_CreateListingView> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _picker = ImagePicker();
  final List<_PickedPhoto> _photos = [];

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
    super.dispose();
  }

  Future<void> _pickFromCamera() async {
    if (_photos.length >= 8) {
      _showMaxPhotosWarning();
      return;
    }
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        maxWidth: 1600,
      );
      if (picked != null) {
        await _uploadSingleFile(picked.path);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Camera unavailable: $e'),
            backgroundColor: AppColors.stateError,
          ),
        );
      }
    }
  }

  Future<void> _pickFromGallery() async {
    if (_photos.length >= 8) {
      _showMaxPhotosWarning();
      return;
    }
    try {
      final pickedList = await _picker.pickMultiImage(
        imageQuality: 85,
        maxWidth: 1600,
      );
      if (pickedList.isEmpty) return;

      final remaining = 8 - _photos.length;
      for (final file in pickedList.take(remaining)) {
        await _uploadSingleFile(file.path);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gallery error: $e'),
            backgroundColor: AppColors.stateError,
          ),
        );
      }
    }
  }

  Future<void> _uploadSingleFile(String path) async {
    final photo = _PickedPhoto(localPath: path, isUploading: true);
    setState(() => _photos.add(photo));

    final cubit = context.read<CreateListingCubit>();
    final uploadedUrl = await cubit.uploadImage(path);
    if (!mounted) return;

    setState(() {
      photo.isUploading = false;
      if (uploadedUrl != null && uploadedUrl.isNotEmpty) {
        photo.uploadedUrl = uploadedUrl;
      } else {
        _photos.remove(photo);
      }
    });
  }

  void _showMaxPhotosWarning() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Maximum 8 photos allowed per listing.'),
        backgroundColor: AppColors.stateWarning,
      ),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_photos.any((p) => p.isUploading)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please wait for photos to finish uploading.'),
          backgroundColor: AppColors.stateWarning,
        ),
      );
      return;
    }

    final price = double.tryParse(_priceCtrl.text.trim()) ?? 0;
    final uploadedUrls = _photos
        .map((p) => p.uploadedUrl)
        .whereType<String>()
        .where((u) => u.isNotEmpty)
        .toList();

    context.read<CreateListingCubit>().submitListing(
          title: _titleCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          price: price,
          category: _selectedCategory,
          condition: _selectedCondition,
          images: uploadedUrls,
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
                  _buildPhotoPickerSection(),
                  const SizedBox(height: 16),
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

  Widget _buildPhotoPickerSection() {
    return Container(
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
              const Text(
                'Item Photos',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              Text(
                '${_photos.length} / 8',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickFromCamera,
                  icon: const Icon(Icons.camera_alt_outlined, size: 18),
                  label: const Text('Camera'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryCyan,
                    side: const BorderSide(color: AppColors.primaryCyan),
                    minimumSize: const Size(0, 42),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickFromGallery,
                  icon: const Icon(Icons.photo_library_outlined, size: 18),
                  label: const Text('Gallery'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryCyan,
                    side: const BorderSide(color: AppColors.primaryCyan),
                    minimumSize: const Size(0, 42),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (_photos.isNotEmpty) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 88,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _photos.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final photo = _photos[index];
                  return Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.file(
                          File(photo.localPath),
                          width: 88,
                          height: 88,
                          fit: BoxFit.cover,
                        ),
                      ),
                      if (photo.isUploading)
                        Container(
                          width: 88,
                          height: 88,
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Center(
                            child: SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.primaryCyan,
                              ),
                            ),
                          ),
                        ),
                      if (!photo.isUploading)
                        Positioned(
                          top: 4,
                          right: 4,
                          child: GestureDetector(
                            onTap: () => setState(() => _photos.removeAt(index)),
                            child: Container(
                              padding: const EdgeInsets.all(3),
                              decoration: const BoxDecoration(
                                color: Colors.black87,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close,
                                color: Colors.white,
                                size: 14,
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ],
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
