// =============================================================
// permission_service.dart
// Service reusable untuk request dan cek status permission
// Mendukung: Camera, Location
// =============================================================

import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  // -------------------------------------------------------
  // CAMERA PERMISSION
  // -------------------------------------------------------

  /// Request izin kamera.
  /// Return true jika izin diberikan.
  static Future<bool> requestCameraPermission() async {
    final status = await Permission.camera.request();
    return status.isGranted;
  }

  /// Cek apakah izin kamera sudah diberikan (tanpa request)
  static Future<bool> isCameraGranted() async {
    return await Permission.camera.isGranted;
  }

  // -------------------------------------------------------
  // LOCATION PERMISSION
  // -------------------------------------------------------

  /// Request izin lokasi (whenInUse).
  /// Return true jika izin diberikan.
  static Future<bool> requestLocationPermission() async {
    final status = await Permission.locationWhenInUse.request();
    return status.isGranted;
  }

  /// Cek apakah izin lokasi sudah diberikan
  static Future<bool> isLocationGranted() async {
    return await Permission.locationWhenInUse.isGranted;
  }

  // -------------------------------------------------------
  // PERMISSION STATUS (detail)
  // -------------------------------------------------------

  /// Ambil status lengkap izin kamera
  static Future<PermissionStatus> getCameraStatus() async {
    return await Permission.camera.status;
  }

  /// Ambil status lengkap izin lokasi
  static Future<PermissionStatus> getLocationStatus() async {
    return await Permission.locationWhenInUse.status;
  }

  // -------------------------------------------------------
  // OPEN SETTINGS
  // -------------------------------------------------------

  /// Buka halaman settings aplikasi
  /// Dipanggil jika user memilih "Deny Forever"
  static Future<void> openAppSettings() async {
    await openAppSettings();
  }

  // -------------------------------------------------------
  // STATUS TO STRING (untuk tampilan UI)
  // -------------------------------------------------------

  /// Konversi PermissionStatus menjadi teks yang user-friendly
  static String statusToString(PermissionStatus status) {
    switch (status) {
      case PermissionStatus.granted:
        return 'Diizinkan';
      case PermissionStatus.denied:
        return 'Ditolak';
      case PermissionStatus.permanentlyDenied:
        return 'Ditolak Permanen (buka Settings)';
      case PermissionStatus.restricted:
        return 'Dibatasi sistem';
      case PermissionStatus.limited:
        return 'Terbatas';
      case PermissionStatus.provisional:
        return 'Sementara';
    }
  }
}
