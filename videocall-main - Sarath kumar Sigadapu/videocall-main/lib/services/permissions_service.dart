// lib/services/permissions_service.dart
import 'package:permission_handler/permission_handler.dart';

class PermissionsService {
  /// Requests camera and microphone permissions
  static Future<bool> requestCameraAndMic() async {
    final statuses = await [
      Permission.camera,
      Permission.microphone,
    ].request();

    final cameraGranted = statuses[Permission.camera]?.isGranted ?? false;
    final micGranted = statuses[Permission.microphone]?.isGranted ?? false;
    return cameraGranted && micGranted;
  }

  /// Checks if both camera and mic are granted
  static Future<bool> areCameraAndMicGranted() async {
    final camera = await Permission.camera.status;
    final mic = await Permission.microphone.status;
    return camera.isGranted && mic.isGranted;
  }
}
