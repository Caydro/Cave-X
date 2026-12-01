import 'package:flutter/material.dart';
import 'package:cave_x/core/theme/app_colors.dart';
import '../../domain/entities/hardware_facets_entity.dart';

class HardwareFilterSheet extends StatefulWidget {
  final HardwareFacetsEntity facets;
  final int? selectedYear;
  final int? selectedManufacturerId;
  final String? selectedSegment;
  final void Function({
    int? releaseYear,
    int? manufacturerId,
    String? segment,
  }) onApply;
  final VoidCallback onClear;

  const HardwareFilterSheet({
    super.key,
    required this.facets,
    this.selectedYear,
    this.selectedManufacturerId,
    this.selectedSegment,
    required this.onApply,
    required this.onClear,
  });

  @override
  State<HardwareFilterSheet> createState() => _HardwareFilterSheetState();
}

class _HardwareFilterSheetState extends State<HardwareFilterSheet> {
  int? _year;
  int? _manufacturerId;
  String? _segment;

  @override
  void initState() {
    super.initState();
    _year = widget.selectedYear;
    _manufacturerId = widget.selectedManufacturerId;
    _segment = widget.selectedSegment;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 24),
      decoration: const BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        border: Border(top: BorderSide(color: AppColors.borderSubtle)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Filter Hardware',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      widget.onClear();
                      Navigator.pop(context);
                    },
                    child: const Text(
                      'Reset All',
                      style: TextStyle(color: AppColors.secondaryOrange),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Release Year
              if (widget.facets.years.isNotEmpty) ...[
                const Text(
                  'RELEASE YEAR',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: widget.facets.years.map((yr) {
                    final selected = _year == yr;
                    return ChoiceChip(
                      label: Text('$yr'),
                      selected: selected,
                      selectedColor: AppColors.primaryCyan.withValues(alpha: 0.2),
                      backgroundColor: AppColors.surfaceElevated,
                      labelStyle: TextStyle(
                        color: selected
                            ? AppColors.primaryCyan
                            : AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                      side: BorderSide(
                        color: selected
                            ? AppColors.primaryCyan
                            : AppColors.borderSubtle,
                      ),
                      onSelected: (_) =>
                          setState(() => _year = selected ? null : yr),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
              ],

              // Manufacturer
              if (widget.facets.manufacturers.isNotEmpty) ...[
                const Text(
                  'MANUFACTURER',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: widget.facets.manufacturers.map((m) {
                    final selected = _manufacturerId == m.id;
                    return ChoiceChip(
                      label: Text(
                        m.count > 0 ? '${m.name} (${m.count})' : m.name,
                      ),
                      selected: selected,
                      selectedColor: AppColors.primaryCyan.withValues(alpha: 0.2),
                      backgroundColor: AppColors.surfaceElevated,
                      labelStyle: TextStyle(
                        color: selected
                            ? AppColors.primaryCyan
                            : AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                      side: BorderSide(
                        color: selected
                            ? AppColors.primaryCyan
                            : AppColors.borderSubtle,
                      ),
                      onSelected: (_) => setState(
                        () => _manufacturerId = selected ? null : m.id,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
              ],

              // Segment
              if (widget.facets.segments.isNotEmpty) ...[
                const Text(
                  'SEGMENT',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: widget.facets.segments.map((seg) {
                    final selected = _segment == seg;
                    return ChoiceChip(
                      label: Text(seg),
                      selected: selected,
                      selectedColor: AppColors.primaryCyan.withValues(alpha: 0.2),
                      backgroundColor: AppColors.surfaceElevated,
                      labelStyle: TextStyle(
                        color: selected
                            ? AppColors.primaryCyan
                            : AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                      side: BorderSide(
                        color: selected
                            ? AppColors.primaryCyan
                            : AppColors.borderSubtle,
                      ),
                      onSelected: (_) =>
                          setState(() => _segment = selected ? null : seg),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
              ],

              if (widget.facets.years.isEmpty &&
                  widget.facets.manufacturers.isEmpty &&
                  widget.facets.segments.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    'No filter facets available for this hardware category yet.',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ),

              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    widget.onApply(
                      releaseYear: _year,
                      manufacturerId: _manufacturerId,
                      segment: _segment,
                    );
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryCyan,
                    foregroundColor: AppColors.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Apply Filters',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
