// =============================================================
// location_panel.dart
// Menampilkan data GPS: Latitude, Longitude, Accuracy, Altitude
// Dengan tombol refresh dan loading indicator
// =============================================================

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/location_service.dart';

class LocationPanel extends StatefulWidget {
  const LocationPanel({super.key});

  @override
  State<LocationPanel> createState() => _LocationPanelState();
}

class _LocationPanelState extends State<LocationPanel> {
  // -------------------------------------------------------
  // STATE
  // -------------------------------------------------------

  /// Hasil lokasi terakhir
  LocationResult _result = const LocationResult();

  /// Waktu data lokasi terakhir diperbarui
  DateTime? _lastUpdate;

  // -------------------------------------------------------
  // LIFECYCLE
  // -------------------------------------------------------

  @override
  void initState() {
    super.initState();
    // Otomatis minta lokasi saat panel pertama kali ditampilkan
    _fetchLocation();
  }

  /// Ambil lokasi GPS
  Future<void> _fetchLocation() async {
    setState(() {
      _result = LocationResult.loading();
    });

    final result = await LocationService.getCurrentLocation();

    if (mounted) {
      setState(() {
        _result = result;
        if (result.hasData) {
          _lastUpdate = DateTime.now();
        }
      });
    }
  }

  // -------------------------------------------------------
  // BUILD
  // -------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    const Color locationColor = Color(0xFF34A853); // Hijau

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---------------------------------------------------
            // HEADER
            // ---------------------------------------------------
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: locationColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.location_on_rounded,
                    color: locationColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'GPS Location',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        margin: const EdgeInsets.only(top: 2),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          color: colorScheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'WGS 84',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSecondaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Tombol Refresh
                IconButton(
                  onPressed: _result.isLoading ? null : _fetchLocation,
                  icon: _result.isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.refresh_rounded),
                  tooltip: 'Perbarui Lokasi',
                ),
              ],
            ),

            const SizedBox(height: 12),

            // ---------------------------------------------------
            // KONTEN BERDASARKAN STATE
            // ---------------------------------------------------
            if (_result.isLoading)
              _buildLoadingState(theme)
            else if (_result.hasError)
              _buildErrorState(theme, _result.errorMessage!)
            else if (_result.hasData)
              _buildDataState(theme, locationColor)
            else
              _buildEmptyState(theme),

            // ---------------------------------------------------
            // TIMESTAMP
            // ---------------------------------------------------
            if (_lastUpdate != null) ...[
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
                    DateFormat('HH:mm:ss').format(_lastUpdate!),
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

  // -------------------------------------------------------
  // STATE WIDGETS
  // -------------------------------------------------------

  Widget _buildLoadingState(ThemeData theme) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: Column(
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 8),
            Text('Mencari lokasi GPS...'),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(ThemeData theme, String message) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning_rounded, color: Colors.red, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDataState(ThemeData theme, Color color) {
    final pos = _result.position!;
    return Column(
      children: [
        _buildDataRow(
          theme,
          icon: Icons.north_rounded,
          label: 'Latitude',
          value: '${pos.latitude.toStringAsFixed(6)}°',
          color: color,
        ),
        const SizedBox(height: 6),
        _buildDataRow(
          theme,
          icon: Icons.east_rounded,
          label: 'Longitude',
          value: '${pos.longitude.toStringAsFixed(6)}°',
          color: color,
        ),
        const SizedBox(height: 6),
        _buildDataRow(
          theme,
          icon: Icons.my_location_rounded,
          label: 'Akurasi',
          value: '±${pos.accuracy.toStringAsFixed(1)} m',
          color: Colors.orange,
        ),
        const SizedBox(height: 6),
        _buildDataRow(
          theme,
          icon: Icons.terrain_rounded,
          label: 'Altitude',
          value: '${pos.altitude.toStringAsFixed(1)} m',
          color: Colors.brown,
        ),
      ],
    );
  }

  Widget _buildDataRow(
    ThemeData theme, {
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: Colors.grey,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Text(
        'Tekan tombol refresh untuk mendapatkan lokasi',
        style: theme.textTheme.bodySmall,
        textAlign: TextAlign.center,
      ),
    );
  }
}
