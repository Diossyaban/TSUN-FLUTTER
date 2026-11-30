import 'dart:convert';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

/// Front-camera capture shared by both attendance screens.
///
/// Photos are resized to 1280px wide and JPEG-encoded at quality 80 so the
/// base64 payload stays under the 4 MB limit (risk R5).
class SelfieCameraController extends ChangeNotifier {
  CameraController? _camera;
  bool _initializing = true;
  String? _error;

  CameraController? get camera => _camera;
  bool get initializing => _initializing;
  String? get error => _error;
  bool get isReady => _camera?.value.isInitialized ?? false;

  Future<void> initialize() async {
    _initializing = true;
    _error = null;
    notifyListeners();
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        _error = 'Tidak bisa mengakses kamera';
        _initializing = false;
        notifyListeners();
        return;
      }
      final front = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        front,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      await controller.initialize();
      _camera = controller;
    } catch (_) {
      _error = 'Tidak bisa mengakses kamera';
    }
    _initializing = false;
    notifyListeners();
  }

  /// Returns `data:image/jpeg;base64,...` or null when the camera is not
  /// available.
  Future<String?> captureDataUrl() async {
    final controller = _camera;
    if (controller == null || !controller.value.isInitialized) return null;
    if (controller.value.isTakingPicture) return null;
    try {
      final file = await controller.takePicture();
      final bytes = await file.readAsBytes();
      final compressed = _compress(bytes);
      return 'data:image/jpeg;base64,${base64Encode(compressed)}';
    } catch (_) {
      return null;
    }
  }

  Uint8List _compress(Uint8List bytes) {
    try {
      final decoded = img.decodeImage(bytes);
      if (decoded == null) return bytes;
      final resized = decoded.width > 1280
          ? img.copyResize(decoded, width: 1280, interpolation: img.Interpolation.linear)
          : decoded;
      return Uint8List.fromList(img.encodeJpg(resized, quality: 80));
    } catch (_) {
      return bytes;
    }
  }

  @override
  void dispose() {
    _camera?.dispose();
    super.dispose();
  }
}
