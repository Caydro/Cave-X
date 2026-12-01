import 'package:flutter/material.dart';
import 'package:cave_x/core/theme/app_colors.dart';

class SmartSlotMeta {
  final String key;
  final String title;
  final IconData icon;
  final bool required;

  const SmartSlotMeta({
    required this.key,
    required this.title,
    required this.icon,
    this.required = false,
  });
}

class WorkloadChipOption {
  final String code;
  final String label;
  final IconData icon;

  const WorkloadChipOption({
    required this.code,
    required this.label,
    required this.icon,
  });
}

abstract class SmartBuilderUiHelper {
  static const List<SmartSlotMeta> slots = [
    SmartSlotMeta(
      key: 'cpu',
      title: 'Processor (CPU)',
      icon: Icons.memory,
      required: true,
    ),
    SmartSlotMeta(
      key: 'motherboard',
      title: 'Motherboard',
      icon: Icons.developer_board,
      required: true,
    ),
    SmartSlotMeta(
      key: 'ram',
      title: 'Memory (RAM)',
      icon: Icons.storage,
      required: true,
    ),
    SmartSlotMeta(
      key: 'gpu',
      title: 'Video Card (GPU)',
      icon: Icons.videogame_asset,
    ),
    SmartSlotMeta(
      key: 'storage',
      title: 'Primary Storage',
      icon: Icons.save,
      required: true,
    ),
    SmartSlotMeta(
      key: 'psu',
      title: 'Power Supply (PSU)',
      icon: Icons.bolt,
      required: true,
    ),
    SmartSlotMeta(
      key: 'case',
      title: 'Chassis / Case',
      icon: Icons.desktop_windows,
    ),
    SmartSlotMeta(
      key: 'cooler',
      title: 'CPU Cooling',
      icon: Icons.air,
    ),
  ];

  static const List<WorkloadChipOption> workloads = [
    WorkloadChipOption(
      code: 'gaming_1080p',
      label: '1080p Gaming',
      icon: Icons.sports_esports,
    ),
    WorkloadChipOption(
      code: 'gaming_1440p',
      label: '1440p Gaming',
      icon: Icons.videogame_asset_outlined,
    ),
    WorkloadChipOption(
      code: 'gaming_4k',
      label: '4K Gaming',
      icon: Icons.tv,
    ),
    WorkloadChipOption(
      code: 'video_editing',
      label: 'Video Editing',
      icon: Icons.movie_creation_outlined,
    ),
    WorkloadChipOption(
      code: 'ai_ml',
      label: 'AI / ML',
      icon: Icons.psychology_outlined,
    ),
    WorkloadChipOption(
      code: 'programming',
      label: 'Programming',
      icon: Icons.code,
    ),
    WorkloadChipOption(
      code: 'office',
      label: 'Office & Study',
      icon: Icons.work_outline,
    ),
  ];

  static Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'ok':
        return AppColors.stateSuccess;
      case 'warning':
      case 'tight':
        return AppColors.stateWarning;
      case 'error':
      case 'critical':
      case 'insufficient':
        return AppColors.stateError;
      default:
        return AppColors.textSecondary;
    }
  }

  static Color scoreColor(double score) {
    if (score >= 85) return AppColors.stateSuccess;
    if (score >= 70) return AppColors.primaryCyan;
    if (score >= 50) return AppColors.stateWarning;
    return AppColors.stateError;
  }

  static String formatUsdCents(int? cents) {
    if (cents == null || cents <= 0) return 'N/A';
    final dollars = cents / 100.0;
    return '\$${dollars.toStringAsFixed(dollars.truncateToDouble() == dollars ? 0 : 2)}';
  }
}
