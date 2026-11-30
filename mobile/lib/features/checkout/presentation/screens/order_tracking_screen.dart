import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/order_entity.dart';
import '../cubit/order_tracking_cubit.dart';
import '../cubit/order_tracking_state.dart';

class OrderTrackingScreen extends StatelessWidget {
  final String identifier;

  const OrderTrackingScreen({super.key, required this.identifier});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<OrderTrackingCubit>(
      create: (_) => sl<OrderTrackingCubit>()..fetchOrderDetail(identifier),
      child: const _OrderTrackingContent(),
    );
  }
}

class _OrderTrackingContent extends StatelessWidget {
  const _OrderTrackingContent();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceBase,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceBase,
        surfaceTintColor: Colors.transparent,
        title: const Text('Order Tracking', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
      ),
      body: BlocBuilder<OrderTrackingCubit, OrderTrackingState>(
        builder: (context, state) {
          if (state is OrderTrackingLoading || state is OrderTrackingInitial) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primaryCyan));
          }

          if (state is OrderTrackingError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(state.message, style: const TextStyle(color: AppColors.stateError)),
              ),
            );
          }

          if (state is OrderDetailLoaded) {
            final order = state.order;

            return ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              children: [
                // Order Reference Banner
                _buildHeaderCard(context, order),

                const SizedBox(height: 16),

                // Visual Status Stepper
                _buildTrackingTimeline(order),

                const SizedBox(height: 16),

                // Delivery Destination
                if (order.address != null) ...[
                  _buildAddressCard(order),
                  const SizedBox(height: 16),
                ],

                // Hardware Items List
                _buildItemsList(order),

                const SizedBox(height: 16),

                // Financial Summary
                _buildFinancialCard(order),

                const SizedBox(height: 20),

                // Tax Invoice Action
                ElevatedButton.icon(
                  onPressed: () => _showInvoiceDialog(context, order),
                  icon: const Icon(Icons.receipt, size: 18),
                  label: const Text('View Official Tax Invoice (ETA)'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.surfaceElevated,
                    foregroundColor: AppColors.primaryCyan,
                    side: const BorderSide(color: AppColors.primaryCyan),
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),

                const SizedBox(height: 32),
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildHeaderCard(BuildContext context, OrderEntity order) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('TRACKING REFERENCE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
              const SizedBox(height: 2),
              Text(order.orderNumber, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.primaryCyan)),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Text(
              order.status.toUpperCase().replaceAll('_', ' '),
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrackingTimeline(OrderEntity order) {
    final currentStage = switch (order.status) {
      'pending_payment' => 0,
      'confirmed' => 1,
      'packed' => 2,
      'shipped' || 'out_for_delivery' => 3,
      'delivered' => 4,
      _ => 1,
    };

    final stages = [
      ('Order Placed', 'Payment confirmed & registered', Icons.receipt_long),
      ('Hardware Packed', 'Cleared quality audit in vault', Icons.inventory_2),
      ('Dispatched', 'In transit with courier', Icons.local_shipping),
      ('Delivered', 'Arrived at destination', Icons.done_all),
    ];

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
          const Text('HARDWARE STATUS LIFECYCLE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.textSecondary, letterSpacing: 0.5)),
          const SizedBox(height: 16),
          for (int i = 0; i < stages.length; i++) ...[
            _timelineStep(
              title: stages[i].$1,
              subtitle: stages[i].$2,
              icon: stages[i].$3,
              isCompleted: currentStage > i,
              isCurrent: currentStage == (i + 1),
              isLast: i == stages.length - 1,
            ),
          ],
        ],
      ),
    );
  }

  Widget _timelineStep({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isCompleted,
    required bool isCurrent,
    required bool isLast,
  }) {
    final active = isCompleted || isCurrent;
    final color = isCurrent
        ? AppColors.primaryCyan
        : (isCompleted ? AppColors.stateSuccess : AppColors.textSecondary);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: active ? color.withAlpha(30) : AppColors.surfaceElevated,
                border: Border.all(color: color, width: active ? 2 : 1),
              ),
              child: Icon(isCompleted ? Icons.check : icon, size: 16, color: color),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 36,
                color: isCompleted ? AppColors.stateSuccess : AppColors.borderSubtle,
              ),
          ],
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: active ? AppColors.textPrimary : AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 14),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAddressCard(OrderEntity order) {
    final addr = order.address!;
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
              Icon(Icons.location_on, size: 16, color: AppColors.primaryCyan),
              SizedBox(width: 6),
              Text('DESTINATION ADDRESS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
            ],
          ),
          const SizedBox(height: 8),
          Text(addr.recipientName, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          const SizedBox(height: 2),
          Text(addr.formattedAddress, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          Text(addr.phone, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildItemsList(OrderEntity order) {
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
          Text('ORDERED COMPONENTS (${order.items.length})', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
          const SizedBox(height: 10),
          ...order.items.map((item) {
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: AppColors.borderSubtle),
                    ),
                    child: const Icon(Icons.memory, size: 22, color: AppColors.primaryCyan),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.productName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        Text('${item.quantity} x EGP ${item.unitPriceInEgp.toStringAsFixed(0)}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                      ],
                    ),
                  ),
                  Text('EGP ${item.totalPriceInEgp.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryCyan, fontSize: 13)),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildFinancialCard(OrderEntity order) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        children: [
          _row('Subtotal', 'EGP ${order.subtotalInEgp.toStringAsFixed(2)}'),
          const SizedBox(height: 6),
          _row('Egyptian VAT (14%)', 'EGP ${order.taxInEgp.toStringAsFixed(2)}'),
          const SizedBox(height: 6),
          _row('Shipping Fee', order.shippingFeePiastres == 0 ? 'FREE' : 'EGP ${order.shippingFeeInEgp.toStringAsFixed(2)}'),
          const Divider(height: 18, color: AppColors.borderSubtle),
          _row('Total Amount', 'EGP ${order.totalInEgp.toStringAsFixed(2)}', isCyan: true),
        ],
      ),
    );
  }

  Widget _row(String label, String value, {bool isCyan = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        Text(
          value,
          style: TextStyle(
            fontSize: isCyan ? 15 : 12,
            fontWeight: isCyan ? FontWeight.w900 : FontWeight.w700,
            color: isCyan ? AppColors.primaryCyan : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  void _showInvoiceDialog(BuildContext context, OrderEntity order) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surfaceElevated,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Row(
          children: [
            Icon(Icons.verified, color: AppColors.primaryCyan, size: 20),
            SizedBox(width: 8),
            Text('Official Tax Invoice', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Cave X Hardware Labs S.A.E.', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            const Text('Tax Reg (TRN): TRN-784-930-112', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            const Text('Commercial Reg: CR-1049281', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            const Divider(height: 16, color: AppColors.borderSubtle),
            Text('Invoice: INV-${order.orderNumber.replaceAll('CVX-', '')}', style: const TextStyle(color: AppColors.primaryCyan, fontWeight: FontWeight.bold)),
            Text('Customer: ${order.address?.recipientName ?? 'Customer'}', style: const TextStyle(fontSize: 12)),
            Text('Total (VAT Incl.): EGP ${order.totalInEgp.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: AppColors.surfaceCard, borderRadius: BorderRadius.circular(6)),
              child: const Text(
                'ETA Compliant • Digitally Certified Sales Invoice',
                style: TextStyle(fontSize: 10, color: AppColors.stateSuccess, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close', style: TextStyle(color: AppColors.primaryCyan)),
          ),
        ],
      ),
    );
  }
}
