import 'package:flutter/material.dart';
import 'package:cave_x/core/theme/app_colors.dart';
import '../../domain/entities/smart_compatibility_entity.dart';
import 'smart_builder_ui_helper.dart';

class CompatibilityBannerCard extends StatefulWidget {
  final SmartCompatibilityEntity? compatibility;
  final bool isChecking;

  const CompatibilityBannerCard({
    super.key,
    this.compatibility,
    this.isChecking = false,
  });

  @override
  State<CompatibilityBannerCard> createState() =>
      _CompatibilityBannerCardState();
}

class _CompatibilityBannerCardState extends State<CompatibilityBannerCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final comp = widget.compatibility;
    final status = comp?.overallStatus ?? 'unknown';
    final color = SmartBuilderUiHelper.statusColor(status);
    final locale = Localizations.localeOf(context).languageCode;

    final (IconData icon, String headline) = switch (status) {
      'ok' => (Icons.verified_outlined, 'All Selected Parts Compatible'),
      'warning' => (
          Icons.warning_amber_rounded,
          'Compatible with ${comp?.summary.warning ?? 1} Warning(s)',
        ),
      'error' => (
          Icons.error_outline,
          '${comp?.summary.error ?? 1} Compatibility Issue(s) Detected',
        ),
      _ => (
          Icons.help_outline,
          comp == null
              ? 'Select parts to run live compatibility checks'
              : 'Compatibility Unknown (Insufficient Specs)',
        ),
    };

    return Container(
      padding: const EdgeInsetsDirectional.all(14),
      decoration: BoxDecoration(
        color: color.withAlpha(22),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withAlpha(110)),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: (comp?.checks.isNotEmpty ?? false)
                ? () => setState(() => _expanded = !_expanded)
                : null,
            child: Row(
              children: [
                if (widget.isChecking)
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: color,
                    ),
                  )
                else
                  Icon(icon, color: color, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.isChecking ? 'Checking compatibility...' : headline,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
                if (comp != null && comp.checks.isNotEmpty)
                  Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    color: color,
                  ),
              ],
            ),
          ),
          if (_expanded && comp != null && comp.checks.isNotEmpty) ...[
            const SizedBox(height: 10),
            const Divider(color: AppColors.borderSubtle, height: 1),
            const SizedBox(height: 10),
            ...comp.checks.map((check) {
              final checkColor = SmartBuilderUiHelper.statusColor(check.status);
              return Padding(
                padding: const EdgeInsetsDirectional.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsetsDirectional.only(top: 5),
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: checkColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        check.localizedMessage(locale),
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}
