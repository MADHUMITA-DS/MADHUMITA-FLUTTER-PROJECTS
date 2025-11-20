import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Colors.deepPurple,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 4,
              child: Consumer<GameSettings>(
                builder: (context, settings, _) => Column(
                  children: [
                    _buildSettingTile(
                      title: 'Dark Mode',
                      icon: settings.isDarkMode
                          ? Icons.dark_mode
                          : Icons.light_mode,
                      value: settings.isDarkMode,
                      onChanged: (_) =>
                          context.read<GameSettings>().toggleDarkMode(),
                    ),
                    const Divider(height: 1),
                    _buildSettingTile(
                      title: 'Music',
                      icon: settings.musicOn
                          ? Icons.music_note
                          : Icons.music_off,
                      value: settings.musicOn,
                      onChanged: (_) =>
                          context.read<GameSettings>().toggleMusic(),
                    ),
                    const Divider(height: 1),
                    _buildSettingTile(
                      title: 'Vibration',
                      icon: settings.vibrationOn
                          ? Icons.vibration
                          : Icons.smartphone,
                      value: settings.vibrationOn,
                      onChanged: (_) =>
                          context.read<GameSettings>().toggleVibration(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Card(
              elevation: 4,
              child: Consumer<GameSettings>(
                builder: (context, settings, _) => Column(
                  children: [
                    _buildSettingTile(
                      title: 'Online Mode',
                      icon: settings.isOnline
                          ? Icons.signal_wifi_4_bar
                          : Icons.signal_wifi_off,
                      value: settings.isOnline,
                      onChanged: (_) => settings.toggleOnline(),
                    ),
                    const Divider(height: 1),
                    _buildOnlineStatus(context, settings),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Helper to build a switch tile
  Widget _buildSettingTile({
    required String title,
    required IconData icon,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return ListTile(
      title: Text(title),
      leading: Icon(icon),
      trailing: Switch(value: value, onChanged: onChanged),
    );
  }

  /// Displays current connection status with a refresh button
  Widget _buildOnlineStatus(BuildContext context, GameSettings settings) {
    return ListTile(
      title: const Text('Connection Status'),
      leading: Icon(
        settings.isOnline ? Icons.signal_wifi_4_bar : Icons.signal_wifi_off,
        color: settings.isOnline ? Colors.green : Colors.red,
      ),
      subtitle: Text(settings.isOnline ? 'Connected' : 'Disconnected'),
      trailing: IconButton(
        icon: const Icon(Icons.refresh),
        onPressed: () => context.read<GameSettings>().checkConnection(),
        tooltip: 'Check connection',
      ),
    );
  }
}
