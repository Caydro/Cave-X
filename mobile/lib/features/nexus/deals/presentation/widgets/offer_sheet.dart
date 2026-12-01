import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';

class OfferSheet extends StatefulWidget {
  final String listingTitle;
  final double askingPrice;
  final bool isCounter;
  final double? initialAmount;
  final void Function(double amount, String? message) onSubmit;

  const OfferSheet({
    super.key,
    required this.listingTitle,
    required this.askingPrice,
    this.isCounter = false,
    this.initialAmount,
    required this.onSubmit,
  });

  static Future<void> show(
    BuildContext context, {
    required String listingTitle,
    required double askingPrice,
    bool isCounter = false,
    double? initialAmount,
    required void Function(double amount, String? message) onSubmit,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => OfferSheet(
        listingTitle: listingTitle,
        askingPrice: askingPrice,
        isCounter: isCounter,
        initialAmount: initialAmount,
        onSubmit: onSubmit,
      ),
    );
  }

  @override
  State<OfferSheet> createState() => _OfferSheetState();
}

class _OfferSheetState extends State<OfferSheet> {
  late final TextEditingController _amountController;
  final _messageController = TextEditingController();
  String? _errorText;

  @override
  void initState() {
    super.initState();
    final startAmount = widget.initialAmount ?? widget.askingPrice;
    _amountController = TextEditingController(
      text: startAmount > 0 ? startAmount.toStringAsFixed(0) : '',
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _selectPreset(double price) {
    setState(() {
      _amountController.text = price.round().toString();
      _errorText = null;
    });
  }

  Future<void> _handleSubmit() async {
    final parsed = double.tryParse(_amountController.text.trim());
    if (parsed == null || parsed <= 0) {
      setState(() => _errorText = 'Enter a valid offer amount greater than 0');
      return;
    }

    if (widget.askingPrice > 0 && parsed < widget.askingPrice * 0.5) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: AppColors.surfaceCard,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.borderSubtle),
          ),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded,
                  color: AppColors.stateWarning, size: 22),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Low Offer Confirmation',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            'Your offer of ${parsed.toStringAsFixed(0)} EGP is below 50% of the asking price (${widget.askingPrice.toStringAsFixed(0)} EGP). The seller may decline it. Send anyway?',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.4,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text(
                'Adjust Offer',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondaryOrange,
                foregroundColor: AppColors.onSecondary,
              ),
              child: const Text('Send Anyway'),
            ),
          ],
        ),
      );

      if (confirmed != true || !mounted) return;
    }

    final note = _messageController.text.trim();
    Navigator.of(context).pop();
    widget.onSubmit(parsed, note.isEmpty ? null : note);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final asking = widget.askingPrice;
    final minus5 = (asking * 0.95).roundToDouble();
    final minus10 = (asking * 0.90).roundToDouble();

    return Container(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottomInset),
      decoration: const BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        border: Border(top: BorderSide(color: AppColors.borderSubtle)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              widget.isCounter ? 'Send Counter Offer' : 'Make an Offer',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${widget.listingTitle} • Asking ${asking.toStringAsFixed(0)} EGP',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 16),
            if (asking > 0) ...[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _PresetChip(
                    label: 'Asking (${asking.toStringAsFixed(0)})',
                    onTap: () => _selectPreset(asking),
                  ),
                  _PresetChip(
                    label: '-5% (${minus5.toStringAsFixed(0)})',
                    onTap: () => _selectPreset(minus5),
                  ),
                  _PresetChip(
                    label: '-10% (${minus10.toStringAsFixed(0)})',
                    onTap: () => _selectPreset(minus10),
                  ),
                ],
              ),
              const SizedBox(height: 14),
            ],
            TextField(
              controller: _amountController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) {
                if (_errorText != null) {
                  setState(() => _errorText = null);
                }
              },
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
              decoration: InputDecoration(
                labelText: 'Offer Amount',
                labelStyle: const TextStyle(color: AppColors.textSecondary),
                suffixText: 'EGP',
                suffixStyle: const TextStyle(
                  color: AppColors.primaryCyan,
                  fontWeight: FontWeight.bold,
                ),
                errorText: _errorText,
                filled: true,
                fillColor: AppColors.surfaceElevated,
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
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _messageController,
              maxLines: 2,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
              ),
              decoration: InputDecoration(
                hintText: 'Optional note (e.g. can pick up today)',
                hintStyle: const TextStyle(color: AppColors.textMuted),
                filled: true,
                fillColor: AppColors.surfaceElevated,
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
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _handleSubmit,
                icon: const Icon(Icons.local_offer_outlined, size: 18),
                label: Text(
                  widget.isCounter ? 'Send Counter Offer' : 'Submit Offer',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryCyan,
                  foregroundColor: AppColors.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _PresetChip({
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      backgroundColor: AppColors.surfaceElevated,
      side: BorderSide(color: AppColors.primaryCyan.withValues(alpha: 0.45)),
      label: Text(
        label,
        style: const TextStyle(
          color: AppColors.primaryCyan,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
      onPressed: onTap,
    );
  }
}
