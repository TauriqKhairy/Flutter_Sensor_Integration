// =============================================================
// location_service.dart
// Service untuk mendapatkan lokasi GPS
// Handle: permission, GPS disabled, denied, denied forever
// =============================================================

import 'package:geolocator/geolocator.dart';

/// Data class untuk menyimpan hasil lokasi atau error
class LocationResult {
  final Position? position;
  final String? errorMessage;
  final bool isLoading;

  const LocationResult({
    this.position,
    this.errorMessage,
    this.isLoading = false,
  });

  /// Factory: kondisi loading
  factory LocationResult.loading() => const LocationResult(isLoading: true);

  /// Factory: kondisi error
  factory LocationResult.error(String message) =>
      LocationResult(errorMessage: message);

  /// Factory: sukses dengan data posisi
  factory LocationResult.success(Position pos) => LocationResult(position: pos);

  bool get hasData => position != null;
  bool get hasError => errorMessage != null;
}

class LocationService {
  /// Dapatkan lokasi saat ini.
  /// Menangani semua skenario error secara graceful.
  static Future<LocationResult> getCurrentLocation() async {
    // 1. Cek apakah location service aktif di perangkat
    final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return LocationResult.error(
        'GPS tidak aktif. Aktifkan GPS di pengaturan perangkat.',
      );
    }

    // 2. Cek status permission lokasi
    LocationPermission permission = await Geolocator.checkPermission();

    // Jika belum pernah diminta, request sekarang
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();

      // Jika user menolak lagi setelah diminta
      if (permission == LocationPermission.denied) {
        return LocationResult.error(
          'Izin lokasi ditolak. Tap tombol refresh untuk coba lagi.',
        );
      }
    }

    // Jika user memilih "Jangan Tanya Lagi" (permanently denied)
    if (permission == LocationPermission.deniedForever) {
      return LocationResult.error(
        'Izin lokasi ditolak permanen.\n'
        'Buka Pengaturan > Aplikasi > Sensor Dashboard > Izin > Lokasi',
      );
    }

    // 3. Dapatkan posisi GPS dengan akurasi tinggi
    try {
      final Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 15), // timeout 15 detik
      );
      return LocationResult.success(position);
    } on LocationServiceDisabledException {
      return LocationResult.error('GPS dimatikan saat pengambilan data.');
    } on PermissionDeniedException {
      return LocationResult.error('Izin lokasi dicabut.');
    } catch (e) {
      return LocationResult.error('Gagal mendapat lokasi: $e');
    }
  }
}
