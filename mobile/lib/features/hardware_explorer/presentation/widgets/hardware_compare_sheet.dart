import 'package:flutter/material.dart';
import 'package:cave_x/core/theme/app_colors.dart';
import '../../domain/entities/hardware_component_entity.dart';
import 'hardware_ui_helper.dart';

class HardwareCompareSheet extends StatelessWidget {
  final List<HardwareComponentEntity> components;

  const HardwareCompareSheet({
    super.key,
    required this.components,
  });

  @override
  Widget build(BuildContext context) {
    final allSpecKeys = <String>{};
    for (final c in components) {
      allSpecKeys.addAll(c.listSummary.specs.keys);
    }

    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 24),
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
                    'Quick Spec Comparison',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: AppColors.textSecondary),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingRowColor: WidgetStateProperty.all(AppColors.surfaceElevated),
                  border: TableBorder.all(color: AppColors.borderSubtle),
                  columns: [
                    const DataColumn(
                      label: Text(
                        'Spec',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    ...components.map(
                      (c) => DataColumn(
                        label: SizedBox(
                          width: 130,
                          child: Text(
                            c.displayName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.primaryCyan,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                  rows: [
                    DataRow(cells: [
                      const DataCell(Text('Year', style: TextStyle(color: AppColors.textSecondary))),
                      ...components.map((c) => DataCell(Text(
                            c.releaseYear?.toString() ?? '—',
                            style: const TextStyle(color: AppColors.textPrimary),
                          ))),
                    ]),
                    DataRow(cells: [
                      const DataCell(Text('Score', style: TextStyle(color: AppColors.textSecondary))),
                      ...components.map((c) {
                        final s = c.listSummary.headlineScore?.score;
                        return DataCell(Text(
                          s != null ? '${s.toStringAsFixed(0)}/100' : '—',
                          style: TextStyle(
                            color: s != null
                                ? HardwareUiHelper.scoreColor(s)
                                : AppColors.textMuted,
                            fontWeight: FontWeight.w700,
                          ),
                        ));
                      }),
                    ]),
                    ...allSpecKeys.map((key) => DataRow(cells: [
                          DataCell(Text(
                            HardwareUiHelper.formatSpecKey(key),
                            style: const TextStyle(color: AppColors.textSecondary),
                          )),
                          ...components.map((c) => DataCell(Text(
                                HardwareUiHelper.formatSpecValue(
                                  key,
                                  c.listSummary.specs[key],
                                ),
                                style: const TextStyle(color: AppColors.textPrimary),
                              ))),
                        ])),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
