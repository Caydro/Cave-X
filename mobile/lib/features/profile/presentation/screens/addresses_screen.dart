import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/cyber_snackbar.dart';
import '../../../checkout/domain/entities/address_entity.dart';
import '../../../checkout/presentation/cubit/address_cubit.dart';
import '../../../checkout/presentation/widgets/address_form_dialog.dart';

class AddressesScreen extends StatefulWidget {
  const AddressesScreen({super.key});

  @override
  State<AddressesScreen> createState() => _AddressesScreenState();
}

class _AddressesScreenState extends State<AddressesScreen> {
  @override
  void initState() {
    super.initState();
    context.read<AddressCubit>().fetchAddresses();
  }

  Future<void> _openMap(String url) async {
    final uri = Uri.parse(url);
    try {
      final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched) {
        final fallback = await launchUrl(uri, mode: LaunchMode.platformDefault);
        if (!fallback) throw Exception('Could not launch URL');
      }
    } catch (_) {
      // Fallback: Copy link to clipboard when running on emulator/desktop without browser channel
      await Clipboard.setData(ClipboardData(text: url));
      if (mounted) {
        CyberSnackBar.showSuccess(
          context: context,
          title: 'Map Link Copied',
          subtitle: 'Google Maps link copied to clipboard. You can paste it into your browser.',
        );
      }
    }
  }

  void _showAddressDialog({AddressEntity? address}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) => AddressFormDialog(
        initialAddress: address,
        onSave: ({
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
          bool isDefault = false,
        }) {
          if (address != null) {
            context.read<AddressCubit>().updateAddress(
                  addressId: address.id,
                  recipientName: recipientName,
                  phone: phone,
                  streetAddress: streetAddress,
                  buildingNo: buildingNo,
                  floorNo: floorNo,
                  apartmentNo: apartmentNo,
                  city: city,
                  stateGovernorate: stateGovernorate,
                  postalCode: postalCode,
                  latitude: latitude,
                  longitude: longitude,
                  isDefault: isDefault,
                );
          } else {
            context.read<AddressCubit>().addAddress(
                  recipientName: recipientName,
                  phone: phone,
                  streetAddress: streetAddress,
                  buildingNo: buildingNo,
                  floorNo: floorNo,
                  apartmentNo: apartmentNo,
                  city: city,
                  stateGovernorate: stateGovernorate,
                  postalCode: postalCode,
                  latitude: latitude,
                  longitude: longitude,
                  isDefault: isDefault,
                );
          }
        },
      ),
    );
  }

  void _confirmDelete(AddressEntity address) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AppColors.surfaceElevated,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text('Delete Address?'),
        content: Text('Are you sure you want to delete "${address.recipientName} - ${address.city}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogCtx);
              context.read<AddressCubit>().deleteAddress(address.id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.stateError,
              minimumSize: const Size(80, 36),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shipping Addresses'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_location_alt_outlined, color: AppColors.primaryCyan),
            tooltip: 'Add Address',
            onPressed: () => _showAddressDialog(),
          ),
        ],
      ),
      body: BlocConsumer<AddressCubit, AddressState>(
        listener: (context, state) {
          if (state is AddressLoaded && state.successMessage != null) {
            CyberSnackBar.showSuccess(
              context: context,
              title: 'Success',
              subtitle: state.successMessage!,
            );
          } else if (state is AddressError) {
            CyberSnackBar.showError(
              context: context,
              message: state.message,
            );
          }
        },
        builder: (context, state) {
          if (state is AddressLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primaryCyan),
            );
          }

          if (state is AddressLoaded) {
            final addresses = state.addresses;

            if (addresses.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceCard,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.borderSubtle),
                        ),
                        child: const Icon(Icons.location_off_outlined, size: 40, color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'No Addresses Saved',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Add your primary delivery address across Egypt with Google Maps location coordinates.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: () => _showAddressDialog(),
                        icon: const Icon(Icons.add_location, size: 18),
                        label: const Text('Add Delivery Address'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryCyan,
                          foregroundColor: const Color(0xFF001F24),
                          minimumSize: const Size(200, 48),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return RefreshIndicator(
              color: AppColors.primaryCyan,
              backgroundColor: AppColors.surfaceCard,
              onRefresh: () => context.read<AddressCubit>().fetchAddresses(),
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: addresses.length,
                itemBuilder: (context, index) {
                  final address = addresses[index];
                  return _buildAddressCard(address);
                },
              ),
            );
          }

          if (state is AddressError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: AppColors.stateError),
                  const SizedBox(height: 12),
                  Text(state.message, style: const TextStyle(color: AppColors.textPrimary)),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.read<AddressCubit>().fetchAddresses(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryCyan,
                      minimumSize: const Size(100, 40),
                    ),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: AppColors.surfaceElevated,
          border: Border(top: BorderSide(color: AppColors.borderSubtle)),
        ),
        child: SafeArea(
          child: ElevatedButton.icon(
            onPressed: () => _showAddressDialog(),
            icon: const Icon(Icons.add_location_alt, size: 18),
            label: const Text('Add New Address & Map Pin'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryCyan,
              foregroundColor: const Color(0xFF001F24),
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAddressCard(AddressEntity address) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: address.isDefault ? AppColors.primaryCyan : AppColors.borderSubtle,
          width: address.isDefault ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  address.recipientName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (address.isDefault)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.primaryCyan.withAlpha(30),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: AppColors.primaryCyan),
                  ),
                  child: const Text(
                    'ACTIVE / DEFAULT',
                    style: TextStyle(
                      color: AppColors.primaryCyan,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.phone_outlined, size: 14, color: AppColors.textSecondary),
              const SizedBox(width: 6),
              Text(
                address.phone,
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            address.formattedAddress,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textPrimary,
              height: 1.3,
            ),
          ),
          if (address.hasCoordinates) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.pin_drop_outlined, size: 14, color: AppColors.primaryCyan),
                const SizedBox(width: 4),
                Text(
                  'GPS: ${address.latitude!.toStringAsFixed(4)}, ${address.longitude!.toStringAsFixed(4)}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryCyan,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          const Divider(color: AppColors.borderSubtle),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Google Maps Button
              OutlinedButton.icon(
                onPressed: () => _openMap(address.googleMapsUrl),
                icon: const Icon(Icons.map_outlined, size: 14),
                label: const Text('Google Maps', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primaryCyan,
                  side: const BorderSide(color: AppColors.primaryCyan, width: 1),
                  minimumSize: const Size(0, 32),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                ),
              ),

              Row(
                children: [
                  if (!address.isDefault) ...[
                    TextButton(
                      onPressed: () => context.read<AddressCubit>().setDefaultAddress(address.id),
                      child: const Text(
                        'Set Active',
                        style: TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.textSecondary),
                    tooltip: 'Edit Address',
                    onPressed: () => _showAddressDialog(address: address),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.stateError),
                    tooltip: 'Delete Address',
                    onPressed: () => _confirmDelete(address),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
