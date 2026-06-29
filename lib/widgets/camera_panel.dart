// =============================================================
// camera_panel.dart
// Preview kamera real-time menggunakan CameraController
// Handle: inisialisasi aman, error, dispose controller
// =============================================================

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

class CameraPanel extends StatefulWidget {
  const CameraPanel({super.key});

  @override
  State<CameraPanel> createState() => _CameraPanelState();
}

class _CameraPanelState extends State<CameraPanel> with WidgetsBindingObserver {
  // -------------------------------------------------------
  // STATE
  // -------------------------------------------------------

  /// Controller kamera — null jika belum diinisialisasi
  CameraController? _controller;

  /// Pesan error jika kamera tidak tersedia
  String? _errorMessage;

  /// Apakah sedang inisialisasi
  bool _isInitializing = true;

  // -------------------------------------------------------
  // LIFECYCLE
  // -------------------------------------------------------

  @override
  void initState() {
    super.initState();
    // Observer lifecycle app (untuk handle background/foreground)
    WidgetsBinding.instance.addObserver(this);
    _initCamera();
  }

  /// Inisialisasi kamera secara aman
  Future<void> _initCamera() async {
    try {
      // 1. Ambil daftar kamera yang tersedia
      final cameras = await availableCameras();

      if (cameras.isEmpty) {
        setState(() {
          _errorMessage = 'Tidak ada kamera yang tersedia di perangkat ini.';
          _isInitializing = false;
        });
        return;
      }

      // 2. Pilih kamera belakang (back camera), fallback ke kamera pertama
      final camera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      // 3. Buat controller dengan resolusi medium (hemat baterai)
      _controller = CameraController(
        camera,
        ResolutionPreset.medium,
        enableAudio: false, // Dashboard tidak butuh audio
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      // 4. Inisialisasi controller
      await _controller!.initialize();

      // 5. Pastikan widget masih mounted sebelum setState
      if (!mounted) return;

      setState(() {
        _isInitializing = false;
      });
    } on CameraException catch (e) {
      // Error spesifik kamera (permission denied, hardware error)
      setState(() {
        _errorMessage = _handleCameraException(e);
        _isInitializing = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Gagal inisialisasi kamera: $e';
        _isInitializing = false;
      });
    }
  }

  /// Konversi CameraException menjadi pesan yang user-friendly
  String _handleCameraException(CameraException e) {
    switch (e.code) {
      case 'CameraAccessDenied':
        return 'Izin kamera ditolak. Buka Settings dan izinkan akses kamera.';
      case 'CameraAccessRestricted':
        return 'Akses kamera dibatasi oleh sistem.';
      default:
        return 'Error kamera [${e.code}]: ${e.description}';
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Handle lifecycle: pause kamera saat app di background
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;

    if (state == AppLifecycleState.inactive) {
      // App tidak aktif — dispose controller untuk hemat resource
      controller.dispose();
    } else if (state == AppLifecycleState.resumed) {
      // App kembali aktif — reinisialisasi kamera
      _initCamera();
    }
  }

  @override
  void dispose() {
    // WAJIB: Remove observer dan dispose controller
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  // -------------------------------------------------------
  // BUILD
  // -------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const Color cameraColor = Color(0xFFE91E63); // Pink/Merah

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ---------------------------------------------------
          // HEADER
          // ---------------------------------------------------
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: cameraColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.camera_alt_rounded,
                    color: cameraColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Camera Preview',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                // Tombol reinisialisasi jika ada error
                if (_errorMessage != null)
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _errorMessage = null;
                        _isInitializing = true;
                      });
                      _initCamera();
                    },
                    icon: const Icon(Icons.refresh_rounded),
                    tooltip: 'Coba lagi',
                  ),
              ],
            ),
          ),

          // ---------------------------------------------------
          // PREVIEW AREA
          // ---------------------------------------------------
          ClipRRect(
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(16),
              bottomRight: Radius.circular(16),
            ),
            child: _buildPreviewContent(theme),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewContent(ThemeData theme) {
    // Loading state
    if (_isInitializing) {
      return Container(
        height: 200,
        color: Colors.black,
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: Colors.white),
              SizedBox(height: 12),
              Text(
                'Menginisialisasi kamera...',
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
      );
    }

    // Error state
    if (_errorMessage != null) {
      return Container(
        height: 200,
        color: Colors.black87,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.camera_alt_rounded,
                  color: Colors.white30,
                  size: 48,
                ),
                const SizedBox(height: 12),
                Text(
                  _errorMessage!,
                  style: const TextStyle(color: Colors.white70),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Camera preview
    if (_controller != null && _controller!.value.isInitialized) {
      return AspectRatio(
        aspectRatio: _controller!.value.aspectRatio,
        child: CameraPreview(_controller!),
      );
    }

    // Fallback
    return Container(
      height: 200,
      color: Colors.black,
      child: const Center(
        child: Text(
          'Kamera tidak tersedia',
          style: TextStyle(color: Colors.white54),
        ),
      ),
    );
  }
}
