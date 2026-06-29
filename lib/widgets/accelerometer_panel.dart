// =============================================================
// accelerometer_panel.dart
// Menampilkan data accelerometer (X, Y, Z) secara real-time
// Menggunakan StreamSubscription dari sensors_plus
// =============================================================

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'sensor_card.dart';
import 'axis_row.dart';

class AccelerometerPanel extends StatefulWidget {
  const AccelerometerPanel({super.key});

  @override
  State<AccelerometerPanel> createState() => _AccelerometerPanelState();
}

class _AccelerometerPanelState extends State<AccelerometerPanel> {
  // -------------------------------------------------------
  // STATE VARIABLES
  // -------------------------------------------------------

  /// Nilai sumbu X dari accelerometer (m/s²)
  double _x = 0.0;

  /// Nilai sumbu Y dari accelerometer (m/s²)
  double _y = 0.0;

  /// Nilai sumbu Z dari accelerometer (m/s²)
  double _z = 0.0;

  /// Waktu data terakhir diterima
  DateTime? _lastUpdate;

  /// Subscription ke stream accelerometer
  /// Wajib di-dispose agar tidak ada memory leak
  StreamSubscription<AccelerometerEvent>? _subscription;

  /// Pesan error jika sensor tidak tersedia
  String? _errorMessage;

  // -------------------------------------------------------
  // LIFECYCLE
  // -------------------------------------------------------

  @override
  void initState() {
    super.initState();
    _startListening();
  }

  /// Mulai subscribe ke stream accelerometer
  void _startListening() {
    try {
      _subscription = accelerometerEventStream(
        // Interval sampling: normal untuk dashboard
        samplingPeriod: SensorInterval.normalInterval,
      ).listen(
        (AccelerometerEvent event) {
          // Dipanggil setiap ada data baru dari sensor
          if (mounted) {
            setState(() {
              _x = event.x;
              _y = event.y;
              _z = event.z;
              _lastUpdate = DateTime.now();
            });
          }
        },
        onError: (error) {
          // Handle jika sensor tidak tersedia di device
          if (mounted) {
            setState(() {
              _errorMessage = 'Accelerometer tidak tersedia: $error';
            });
          }
        },
      );
    } catch (e) {
      setState(() {
        _errorMessage = 'Gagal inisialisasi accelerometer: $e';
      });
    }
  }

  @override
  void dispose() {
    // WAJIB: cancel subscription agar tidak memory leak
    _subscription?.cancel();
    super.dispose();
  }

  // -------------------------------------------------------
  // BUILD
  // -------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Tampilkan error jika sensor tidak tersedia
    if (_errorMessage != null) {
      return _buildErrorCard(theme);
    }

    return SensorCard(
      icon: Icons.speed_rounded,
      iconColor: const Color(0xFF1A73E8), // Biru
      title: 'Accelerometer',
      unit: 'm/s²',
      // Nilai utama: magnitude total (opsional ditampilkan)
      value: '${_magnitude().toStringAsFixed(2)} m/s²',
      timestamp: _lastUpdate,
      // Child: tampilkan X, Y, Z individual
      child: Column(
        children: [
          AxisRow(
            label: 'X',
            value: _x,
            unit: 'm/s²',
            color: Colors.red,
          ),
          const SizedBox(height: 4),
          AxisRow(
            label: 'Y',
            value: _y,
            unit: 'm/s²',
            color: Colors.green,
          ),
          const SizedBox(height: 4),
          AxisRow(
            label: 'Z',
            value: _z,
            unit: 'm/s²',
            color: const Color(0xFF1A73E8),
          ),
        ],
      ),
    );
  }

  /// Hitung magnitude (panjang vektor) dari X, Y, Z
  double _magnitude() {
    return (_x * _x + _y * _y + _z * _z) > 0
        ? (_x * _x + _y * _y + _z * _z) * 0.5 // sqrt approx
        : 0.0;
  }

  /// Card error jika sensor tidak ada
  Widget _buildErrorCard(ThemeData theme) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.red),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _errorMessage!,
                style: theme.textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
