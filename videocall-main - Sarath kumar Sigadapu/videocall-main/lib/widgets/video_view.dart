// lib/widgets/video_view.dart
import 'package:flutter/material.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';

/// Simple wrapper that shows a local or remote Agora video view.
/// If [uid] == 0 (or null) it shows local preview; otherwise remote view.
class VideoViewWidget extends StatelessWidget {
  final int? uid; // null or 0 -> local
  final RtcEngine rtcEngine;
  const VideoViewWidget({super.key, required this.rtcEngine, this.uid});

  @override
  Widget build(BuildContext context) {
    if (uid == null || uid == 0) {
      // Local preview
      return AgoraVideoView(
        controller: VideoViewController(
          rtcEngine: rtcEngine,
          canvas: const VideoCanvas(uid: 0),
        ),
      );
    } else {
      // Remote view
      return AgoraVideoView(
        controller: VideoViewController.remote(
          rtcEngine: rtcEngine,
          canvas: VideoCanvas(uid: uid),
          connection: const RtcConnection(),
        ),
      );
    }
  }
}
