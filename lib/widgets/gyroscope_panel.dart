// =============================================================
// gyroscope_panel.dart
// Menampilkan data gyroscope (X, Y, Z) secara real-time
// Kecepatan rotasi dalam rad/s
// =============================================================

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'sensor_card.dart';
import 'axis_row.dart';

class GyroscopePanel extends StatefulWidget {
  const GyroscopePanel({super.key});

  @override
  State<GyroscopePanel> createState() => _GyroscopePanelState();
}

class _GyroscopePanelState extends State<GyroscopePanel> {
  // -------------------------------------------------------
  // STATE VARIABLES
  // -------------------------------------------------------

  /// Kecepatan rotasi pada sumbu X (rad/s)
  double _x = 0.0;

  /// Kecepatan rotasi pada sumbu Y (rad/s)
  double _y = 0.0;

  /// Kecepatan rotasi pada sumbu Z (rad/s)
  double _z = 0.0;

  /// Waktu data terakhir diterima
  DateTime? _lastUpdate;

  /// Subscription ke stream gyroscope
  StreamSubscription<GyroscopeEvent>? _subscription;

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

  /// Mulai subscribe ke stream gyroscope
  void _startListening() {
    try {
      _subscription = gyroscopeEventStream(
        samplingPeriod: SensorInterval.normalInterval,
      ).listen(
        (GyroscopeEvent event) {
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
          if (mounted) {
            setState(() {
              _errorMessage = 'Gyroscope tidak tersedia: $error';
            });
          }
        },
      );
    } catch (e) {
      setState(() {
        _errorMessage = 'Gagal inisialisasi gyroscope: $e';
      });
    }
  }

  @override
  void dispose() {
    // WAJIB: cancel subscription untuk mencegah memory leak
    _subscription?.cancel();
    super.dispose();
  }

  // -------------------------------------------------------
  // BUILD
  // -------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_errorMessage != null) {
      return _buildErrorCard(theme);
    }

    return SensorCard(
      icon: Icons.rotate_90_degrees_ccw_rounded,
      iconColor: const Color(0xFF9C27B0), // Ungu
      title: 'Gyroscope',
      unit: 'rad/s',
      // Apakah sedang berputar? Ditampilkan sebagai summary
      value: _isRotating()
          ? 'Berputar...'
          : 'Diam (${_totalRotation().toStringAsFixed(2)} rad/s)',
      timestamp: _lastUpdate,
      child: Column(
        children: [
          AxisRow(
            label: 'X',
            value: _x,
            unit: 'rad/s',
            color: Colors.red,
          ),
          const SizedBox(height: 4),
          AxisRow(
            label: 'Y',
            value: _y,
            unit: 'rad/s',
            color: Colors.green,
          ),
          const SizedBox(height: 4),
          AxisRow(
            label: 'Z',
            value: _z,
            unit: 'rad/s',
            color: const Color(0xFF9C27B0),
          ),
        ],
      ),
    );
  }

  /// Cek apakah ada rotasi signifikan (threshold 0.1 rad/s)
  bool _isRotating() {
    return _x.abs() > 0.1 || _y.abs() > 0.1 || _z.abs() > 0.1;
  }

  /// Total rotasi (sum absolut semua sumbu)
  double _totalRotation() {
    return _x.abs() + _y.abs() + _z.abs();
  }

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
