// ignore_for_file: avoid_print
import 'package:agora_rtc_engine/agora_rtc_engine.dart';


class AgoraService {
  static const String appId = 'YOUR_AGORA_APP_ID';
  static const String token = 'YOUR_TEMP_TOKEN';
  static const String channelName = 'test_channel';

  static final RtcEngine _engine = createAgoraRtcEngine();

  static Future<void> init() async {
    await _engine.initialize(const RtcEngineContext(appId: appId));

    _engine.registerEventHandler(
      RtcEngineEventHandler(
        onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
          print('Local user ${connection.localUid} joined');
        },
        onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
          print('Remote user $remoteUid joined');
        },
        onUserOffline: (RtcConnection connection, int remoteUid, UserOfflineReasonType reason) {
          print('Remote user $remoteUid left channel');
        },
      ),
    );
  }

  static Future<void> joinChannel() async {
    await _engine.joinChannel(
      token: token,
      channelId: channelName,
      uid: 0,
      options: const ChannelMediaOptions(),
    );
  }

  static Future<void> leaveChannel() async {
    await _engine.leaveChannel();
  }

  static RtcEngine get engine => _engine;
}
