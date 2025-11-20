// lib/config/app_config.dart
class AppConfig {
  // Replace with your Agora App ID
  static const String appId = 'YOUR_AGORA_APP_ID';

  // If using tokens, place it here. Set to null for no-token (dev) use.
  // Do NOT keep production tokens in code.
  static const String? tempToken = null;

  // default channel used for testing
  static const String defaultChannel = 'test_channel';
}
