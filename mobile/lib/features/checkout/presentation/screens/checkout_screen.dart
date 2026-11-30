import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../cart/presentation/cubit/cart_cubit.dart';
import '../cubit/checkout_cubit.dart';
import '../cubit/checkout_state.dart';
import '../widgets/address_form_dialog.dart';
import 'order_success_screen.dart';

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CheckoutCubit>(
      create: (_) => sl<CheckoutCubit>()..loadCheckoutSummary(),
      child: const _CheckoutScreenContent(),
    );
  }
}

class _CheckoutScreenContent extends StatefulWidget {
  const _CheckoutScreenContent();

  @override
  State<_CheckoutScreenContent> createState() => _CheckoutScreenContentState();
}

class _CheckoutScreenContentState extends State<_CheckoutScreenContent> {
  final TextEditingController _notesController = TextEditingController();

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _openAddressDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddressFormDialog(
        onSave: ({
          required recipientName,
          required phone,
          required streetAddress,
          buildingNo,
          floorNo,
          apartmentNo,
          required city,
          required stateGovernorate,
          postalCode,
          latitude,
          longitude,
          isDefault = false,
        }) {
          context.read<CheckoutCubit>().addAddress(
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
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceBase,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceBase,
        surfaceTintColor: Colors.transparent,
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lock, size: 16, color: AppColors.primaryCyan),
            SizedBox(width: 6),
            Text('Secure Checkout', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
          ],
        ),
      ),
      body: BlocConsumer<CheckoutCubit, CheckoutState>(
        listener: (context, state) {
          if (state is CheckoutSummaryLoaded && state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: AppColors.stateError,
                behavior: SnackBarBehavior.floating,
              ),
            );
          } else if (state is CheckoutSuccess) {
            // Refresh global cart state so bottom nav badge clears
            context.read<CartCubit>().loadCart();

            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => OrderSuccessScreen(order: state.order),
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is CheckoutLoading || state is CheckoutInitial) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primaryCyan),
            );
          }

          if (state is CheckoutError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 48, color: AppColors.stateError),
                    const SizedBox(height: 12),
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context.read<CheckoutCubit>().loadCheckoutSummary(),
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryCyan),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is CheckoutSummaryLoaded) {
            final summary = state.summary;
            final cart = summary.cart;

            return Stack(
              children: [
                ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  children: [
                    // Section 1: Delivery Address
                    _buildAddressSection(context, state),

                    const SizedBox(height: 18),

                    // Section 2: Delivery Method
                    _buildDeliveryMethodSection(context, state),

                    const SizedBox(height: 18),

                    // Section 3: Egyptian Payment Method
                    _buildPaymentMethodSection(context, state),

                    const SizedBox(height: 18),

                    // Section 4: Delivery Instructions
                    _buildNotesSection(context),

                    const SizedBox(height: 18),

                    // Section 5: Order Summary
                    if (cart != null) ...[
                      _buildOrderSummaryCard(cart),
                    ],

                    const SizedBox(height: 110), // Padding for sticky bottom bar
                  ],
                ),

                // Sticky Bottom Bar
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: _buildStickyBar(context, state),
                ),
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildAddressSection(BuildContext context, CheckoutSummaryLoaded state) {
    final selected = state.selectedAddress;
    final addresses = state.summary.addresses;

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
              const Row(
                children: [
                  Icon(Icons.location_on, size: 18, color: AppColors.primaryCyan),
                  SizedBox(width: 6),
                  Text(
                    'SHIPPING ADDRESS',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textSecondary,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              TextButton(
                onPressed: () => _openAddressDialog(context),
                style: TextButton.styleFrom(padding: EdgeInsets.zero, visualDensity: VisualDensity.compact),
                child: const Text('+ Add New', style: TextStyle(color: AppColors.primaryCyan, fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (selected != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.primaryCyan.withAlpha(100)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              selected.recipientName,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              selected.phone,
                              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          selected.formattedAddress,
                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.3),
                        ),
                      ],
                    ),
                  ),
                  if (addresses.length > 1)
                    IconButton(
                      icon: const Icon(Icons.arrow_drop_down, color: AppColors.primaryCyan),
                      onPressed: () => _showAddressPicker(context, state),
                    ),
                ],
              ),
            ),
          ] else ...[
            Center(
              child: ElevatedButton.icon(
                onPressed: () => _openAddressDialog(context),
                icon: const Icon(Icons.add_location_alt, size: 18),
                label: const Text('Add Delivery Address'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.surfaceElevated,
                  foregroundColor: AppColors.primaryCyan,
                  side: const BorderSide(color: AppColors.borderSubtle),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showAddressPicker(BuildContext context, CheckoutSummaryLoaded state) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceElevated,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Select Delivery Address', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              ...state.summary.addresses.map((addr) {
                final isSelected = state.selectedAddress?.id == addr.id;
                return ListTile(
                  title: Text(addr.recipientName, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(addr.formattedAddress),
                  trailing: isSelected ? const Icon(Icons.check_circle, color: AppColors.primaryCyan) : null,
                  onTap: () {
                    context.read<CheckoutCubit>().selectAddress(addr);
                    Navigator.pop(ctx);
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDeliveryMethodSection(BuildContext context, CheckoutSummaryLoaded state) {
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
          const Row(
            children: [
              Icon(Icons.local_shipping_outlined, size: 18, color: AppColors.primaryCyan),
              SizedBox(width: 6),
              Text(
                'DELIVERY METHOD',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textSecondary,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...state.summary.deliveryMethods.map((method) {
            final isSelected = state.selectedDeliveryMethod == method.id;
            return GestureDetector(
              onTap: () => context.read<CheckoutCubit>().selectDeliveryMethod(method.id),
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.surfaceElevated : AppColors.surfaceBase,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isSelected ? AppColors.primaryCyan : AppColors.borderSubtle,
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                      color: isSelected ? AppColors.primaryCyan : AppColors.textSecondary,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            method.nameEn,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            method.estDelivery,
                            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodSection(BuildContext context, CheckoutSummaryLoaded state) {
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
          const Row(
            children: [
              Icon(Icons.payment, size: 18, color: AppColors.primaryCyan),
              SizedBox(width: 6),
              Text(
                'PAYMENT METHOD (EGYPT)',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textSecondary,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...state.summary.paymentMethods.map((method) {
            final isSelected = state.selectedPaymentMethod == method.id;
            return GestureDetector(
              onTap: () => context.read<CheckoutCubit>().selectPaymentMethod(method.id),
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.surfaceElevated : AppColors.surfaceBase,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isSelected ? AppColors.primaryCyan : AppColors.borderSubtle,
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                      color: isSelected ? AppColors.primaryCyan : AppColors.textSecondary,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        method.nameEn,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
                        ),
                      ),
                    ),
                    if (method.id == 'cod') ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceCard,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: AppColors.borderSubtle),
                        ),
                        child: const Text('Cash', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primaryCyan)),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildNotesSection(BuildContext context) {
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
          const Text(
            'DELIVERY INSTRUCTIONS (OPTIONAL)',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: AppColors.textSecondary,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _notesController,
            onChanged: (val) => context.read<CheckoutCubit>().setNotes(val),
            decoration: InputDecoration(
              hintText: 'e.g. Call upon arrival, leave with security...',
              hintStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
              filled: true,
              fillColor: AppColors.surfaceElevated,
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
      ),
    );
  }

  Widget _buildOrderSummaryCard(dynamic cart) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Order Financial Summary',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 12),
          _summaryRow('Subtotal', 'EGP ${cart.subtotalInEgp.toStringAsFixed(2)}'),
          const SizedBox(height: 6),
          _summaryRow('Estimated Shipping', cart.isFreeShipping ? 'FREE' : 'EGP ${cart.shippingFeeInEgp.toStringAsFixed(2)}'),
          const SizedBox(height: 6),
          _summaryRow('Egyptian VAT (${cart.taxRatePercent}%)', 'EGP ${cart.taxInEgp.toStringAsFixed(2)}'),
          const Divider(height: 20, color: AppColors.borderSubtle),
          _summaryRow('Total Payable', 'EGP ${cart.totalInEgp.toStringAsFixed(2)}', isCyan: true),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool isCyan = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
        Text(
          value,
          style: TextStyle(
            fontSize: isCyan ? 16 : 13,
            fontWeight: isCyan ? FontWeight.w900 : FontWeight.w700,
            color: isCyan ? AppColors.primaryCyan : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildStickyBar(BuildContext context, CheckoutSummaryLoaded state) {
    final cart = state.summary.cart;
    final totalEgp = cart?.totalInEgp ?? 0.0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: AppColors.surfaceElevated,
        border: Border(top: BorderSide(color: AppColors.borderSubtle)),
        boxShadow: [
          BoxShadow(color: Colors.black54, blurRadius: 16, offset: Offset(0, -4)),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('TOTAL PAYABLE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                Text(
                  'EGP ${totalEgp.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.primaryCyan),
                ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton(
                onPressed: state.isSubmitting
                    ? null
                    : () {
                        context.read<CheckoutCubit>().placeOrder();
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryCyan,
                  foregroundColor: const Color(0xFF001F24),
                  minimumSize: const Size(0, 48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: state.isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF001F24)),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.lock, size: 16),
                          SizedBox(width: 6),
                          Text('Confirm & Place Order', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
