// =============================================================
// axis_row.dart
// Widget reusable: satu baris tampilan nilai sumbu (X/Y/Z)
// Digunakan oleh AccelerometerPanel dan GyroscopePanel
// =============================================================

import 'package:flutter/material.dart';

class AxisRow extends StatelessWidget {
  /// Label sumbu: "X", "Y", atau "Z"
  final String label;

  /// Nilai numerik sumbu
  final double value;

  /// Satuan nilai (misal: "m/s²")
  final String unit;

  /// Warna label dan progress bar
  final Color color;

  const AxisRow({
    super.key,
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Normalisasi nilai untuk progress bar (-20 sampai +20 m/s²)
    // Clamp antara 0.0 dan 1.0
    final double normalized = ((value + 20) / 40).clamp(0.0, 1.0);

    return Row(
      children: [
        // Badge label sumbu (X/Y/Z)
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(6),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),

        const SizedBox(width: 8),

        // Progress bar yang bergerak sesuai nilai sensor
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: normalized,
              backgroundColor: color.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 8,
            ),
          ),
        ),

        const SizedBox(width: 8),

        // Nilai numerik dengan 2 desimal
        SizedBox(
          width: 80,
          child: Text(
            '${value.toStringAsFixed(2)} $unit',
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: color,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
}
