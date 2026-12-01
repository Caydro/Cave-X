import 'package:flutter/material.dart';
import 'package:cave_x/core/theme/app_colors.dart';

class HardwareUiHelper {
  static IconData iconForType(String typeCode) {
    switch (typeCode.toLowerCase()) {
      case 'cpu':
        return Icons.memory;
      case 'gpu':
        return Icons.videogame_asset_outlined;
      case 'ram':
        return Icons.storage;
      case 'storage':
        return Icons.save_outlined;
      case 'motherboard':
        return Icons.developer_board;
      case 'psu':
        return Icons.bolt;
      case 'case':
        return Icons.desktop_windows_outlined;
      case 'cooler':
        return Icons.air;
      case 'monitor':
        return Icons.monitor;
      default:
        return Icons.hardware_outlined;
    }
  }

  static String formatSpecKey(String key) {
    return key
        .replaceAll('_', ' ')
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map((w) {
          final upper = w.toUpperCase();
          if (const {'TDP', 'VRAM', 'MHZ', 'GHZ', 'GB', 'TB', 'W', 'PCI', 'PCIE', 'DDR', 'USB', 'HDMI', 'DP', 'RGB', 'ATX', 'PSU', 'CPU', 'GPU', 'RAM', 'NVME', 'SSD', 'HDD', 'RPM', 'DBA', 'MSRP', 'HZ', 'MS', 'NITS'}.contains(upper)) {
            return upper;
          }
          return '${w[0].toUpperCase()}${w.substring(1)}';
        })
        .join(' ');
  }

  static String formatSpecValue(String key, dynamic value) {
    if (value == null) return '—';
    if (value is bool) return value ? 'Yes' : 'No';
    final s = value.toString();
    if (key.endsWith('_mhz')) return '$s MHz';
    if (key.endsWith('_ghz')) return '$s GHz';
    if (key.endsWith('_w')) return '$s W';
    if (key.endsWith('_gb')) return '$s GB';
    if (key.endsWith('_tb')) return '$s TB';
    if (key.endsWith('_mm')) return '$s mm';
    if (key.endsWith('_hz')) return '$s Hz';
    if (key.endsWith('_ms')) return '$s ms';
    return s;
  }

  static Color confidenceColor(String confidence) {
    switch (confidence.toLowerCase()) {
      case 'high':
        return AppColors.stateSuccess;
      case 'medium':
        return AppColors.stateWarning;
      default:
        return AppColors.secondaryOrange;
    }
  }

  static Color scoreColor(double score) {
    if (score >= 80) return AppColors.primaryCyan;
    if (score >= 60) return AppColors.stateSuccess;
    if (score >= 40) return AppColors.stateWarning;
    return AppColors.secondaryOrange;
  }
}
