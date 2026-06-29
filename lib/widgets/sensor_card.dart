// =============================================================
// sensor_card.dart
// Widget reusable untuk menampilkan satu sensor dalam Card
// Material 3: rounded corners, elevation, icon, timestamp
// =============================================================

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class SensorCard extends StatelessWidget {
  // -------------------------------------------------------
  // PROPERTIES
  // -------------------------------------------------------

  /// Icon yang merepresentasikan jenis sensor
  final IconData icon;

  /// Warna latar belakang ikon (biasanya dari ColorScheme)
  final Color iconColor;

  /// Judul sensor (misal: "Accelerometer")
  final String title;

  /// Nilai sensor yang ditampilkan (misal: "X: 0.12")
  final String value;

  /// Satuan sensor (misal: "m/s²", "°/s", "°")
  final String unit;

  /// Waktu data terakhir diperbarui
  final DateTime? timestamp;

  /// Widget tambahan di dalam Card (opsional)
  final Widget? child;

  const SensorCard({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.value,
    required this.unit,
    this.timestamp,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    // Ambil theme saat ini untuk warna adaptif
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      // Margin luar card
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---------------------------------------------------
            // HEADER: Icon + Title + Unit badge
            // ---------------------------------------------------
            Row(
              children: [
                // Ikon sensor dalam lingkaran berwarna
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: iconColor,
                    size: 24,
                  ),
                ),

                const SizedBox(width: 12),

                // Judul sensor
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      // Satuan ditampilkan sebagai badge kecil
                      Container(
                        margin: const EdgeInsets.only(top: 2),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          color: colorScheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          unit,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSecondaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // ---------------------------------------------------
            // NILAI SENSOR UTAMA
            // ---------------------------------------------------
            Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: iconColor,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),

            // ---------------------------------------------------
            // KONTEN TAMBAHAN (child widget — opsional)
            // Digunakan oleh AccelerometerPanel, GyroscopePanel dll
            // ---------------------------------------------------
            if (child != null) ...[
              const SizedBox(height: 8),
              child!,
            ],

            // ---------------------------------------------------
            // TIMESTAMP
            // ---------------------------------------------------
            if (timestamp != null) ...[
              const SizedBox(height: 8),
              const Divider(height: 1),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(
                    Icons.access_time_rounded,
                    size: 12,
                    color: colorScheme.onSurface.withOpacity(0.4),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    // Format: "14:32:05.123"
                    DateFormat('HH:mm:ss.SSS').format(timestamp!),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface.withOpacity(0.4),
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
