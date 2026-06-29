// =============================================================
// home_page.dart
// Halaman utama dashboard — scrollable, Material 3
// Menampilkan semua panel sensor dalam satu layar
// =============================================================

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';

import '../services/permission_service.dart';
import '../widgets/accelerometer_panel.dart';
import '../widgets/gyroscope_panel.dart';
import '../widgets/location_panel.dart';
import '../widgets/camera_panel.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // -------------------------------------------------------
  // STATE
  // -------------------------------------------------------

  /// Waktu sekarang — diupdate setiap detik
  DateTime _currentTime = DateTime.now();

  /// Timer untuk update jam real-time
  Timer? _clockTimer;

  /// Status permission kamera
  PermissionStatus? _cameraStatus;

  /// Status permission lokasi
  PermissionStatus? _locationStatus;

  // -------------------------------------------------------
  // LIFECYCLE
  // -------------------------------------------------------

  @override
  void initState() {
    super.initState();
    _startClock();
    _checkPermissions();
  }

  /// Timer yang update waktu setiap 1 detik
  void _startClock() {
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {
          _currentTime = DateTime.now();
        });
      }
    });
  }

  /// Cek dan request semua permission yang dibutuhkan
  Future<void> _checkPermissions() async {
    // Request camera permission
    await PermissionService.requestCameraPermission();
    // Request location permission
    await PermissionService.requestLocationPermission();

    // Ambil status setelah request
    if (mounted) {
      setState(() {
        // Ganti: ambil status asinkron, simpan ke state
      });
    }

    final camStatus = await PermissionService.getCameraStatus();
    final locStatus = await PermissionService.getLocationStatus();

    if (mounted) {
      setState(() {
        _cameraStatus = camStatus;
        _locationStatus = locStatus;
      });
    }
  }

  @override
  void dispose() {
    // WAJIB: Cancel timer untuk mencegah memory leak
    _clockTimer?.cancel();
    super.dispose();
  }

  // -------------------------------------------------------
  // BUILD
  // -------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      // ---------------------------------------------------
      // APP BAR
      // ---------------------------------------------------
      appBar: AppBar(
        backgroundColor: colorScheme.surface,
        elevation: 0,
        scrolledUnderElevation: 1,
        title: Row(
          children: [
            // Logo icon
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.sensors_rounded,
                color: colorScheme.onPrimaryContainer,
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'Sensor Dashboard',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          // Tombol refresh permissions
          IconButton(
            onPressed: _checkPermissions,
            icon: const Icon(Icons.security_rounded),
            tooltip: 'Cek Permission',
          ),
          const SizedBox(width: 4),
        ],
      ),

      // ---------------------------------------------------
      // BODY — Scrollable ListView
      // ---------------------------------------------------
      body: RefreshIndicator(
        // Pull-to-refresh akan reload permission
        onRefresh: _checkPermissions,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            // -----------------------------------------------
            // SECTION: Header Info (Waktu & Status)
            // -----------------------------------------------
            _buildHeaderSection(theme, colorScheme),

            // -----------------------------------------------
            // SECTION LABEL: Motion Sensors
            // -----------------------------------------------
            _buildSectionLabel(theme, 'Sensor Gerak', Icons.vibration_rounded),

            // -----------------------------------------------
            // ACCELEROMETER
            // -----------------------------------------------
            const AccelerometerPanel(),

            // -----------------------------------------------
            // GYROSCOPE
            // -----------------------------------------------
            const GyroscopePanel(),

            // -----------------------------------------------
            // SECTION LABEL: Location
            // -----------------------------------------------
            _buildSectionLabel(theme, 'Lokasi GPS', Icons.location_on_rounded),

            // -----------------------------------------------
            // GPS LOCATION PANEL
            // -----------------------------------------------
            const LocationPanel(),

            // -----------------------------------------------
            // SECTION LABEL: Camera
            // -----------------------------------------------
            _buildSectionLabel(theme, 'Kamera', Icons.camera_rounded),

            // -----------------------------------------------
            // CAMERA PREVIEW
            // -----------------------------------------------
            const CameraPanel(),

            // -----------------------------------------------
            // SECTION LABEL: Permission Status
            // -----------------------------------------------
            _buildSectionLabel(
                theme, 'Status Izin', Icons.admin_panel_settings_rounded),

            // -----------------------------------------------
            // PERMISSION STATUS CARD
            // -----------------------------------------------
            _buildPermissionCard(theme, colorScheme),

            // Bottom padding
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------
  // SECTION WIDGETS
  // -------------------------------------------------------

  /// Header berisi jam real-time dan tanggal
  Widget _buildHeaderSection(ThemeData theme, ColorScheme colorScheme) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colorScheme.primaryContainer,
            colorScheme.secondaryContainer,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          // Jam besar
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat('HH:mm:ss').format(_currentTime),
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onPrimaryContainer,
                    letterSpacing: -1,
                  ),
                ),
                Text(
                  DateFormat('EEEE, d MMMM yyyy').format(_currentTime),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onPrimaryContainer.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
          // Icon jam
          Icon(
            Icons.access_time_rounded,
            size: 48,
            color: colorScheme.onPrimaryContainer.withOpacity(0.3),
          ),
        ],
      ),
    );
  }

  /// Label section dengan icon
  Widget _buildSectionLabel(ThemeData theme, String label, IconData icon) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 16, 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey),
          const SizedBox(width: 6),
          Text(
            label.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: Colors.grey,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  /// Card status permission kamera dan lokasi
  Widget _buildPermissionCard(ThemeData theme, ColorScheme colorScheme) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Izin Aplikasi',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            // Status kamera
            _buildPermissionRow(
              theme,
              icon: Icons.camera_alt_rounded,
              label: 'Kamera',
              status: _cameraStatus,
              color: const Color(0xFFE91E63),
            ),

            const SizedBox(height: 8),

            // Status lokasi
            _buildPermissionRow(
              theme,
              icon: Icons.location_on_rounded,
              label: 'Lokasi',
              status: _locationStatus,
              color: const Color(0xFF34A853),
            ),

            const SizedBox(height: 12),

            // Tombol buka settings jika ada yang ditolak permanen
            if (_hasPermanentDenial())
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => openAppSettings(),
                  icon: const Icon(Icons.settings_rounded),
                  label: const Text('Buka Pengaturan Aplikasi'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPermissionRow(
    ThemeData theme, {
    required IconData icon,
    required String label,
    required PermissionStatus? status,
    required Color color,
  }) {
    final bool isGranted = status?.isGranted ?? false;
    final String statusText = status != null
        ? PermissionService.statusToString(status)
        : 'Memeriksa...';

    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Text(label, style: theme.textTheme.bodyMedium),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: isGranted
                ? Colors.green.withOpacity(0.1)
                : Colors.red.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isGranted
                  ? Colors.green.withOpacity(0.3)
                  : Colors.red.withOpacity(0.3),
            ),
          ),
          child: Text(
            statusText,
            style: theme.textTheme.bodySmall?.copyWith(
              color: isGranted ? Colors.green : Colors.red,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  /// Cek apakah ada permission yang permanently denied
  bool _hasPermanentDenial() {
    return _cameraStatus?.isPermanentlyDenied == true ||
        _locationStatus?.isPermanentlyDenied == true;
  }
}
