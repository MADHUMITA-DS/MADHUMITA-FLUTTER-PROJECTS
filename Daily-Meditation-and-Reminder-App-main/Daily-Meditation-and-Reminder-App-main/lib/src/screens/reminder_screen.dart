import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import 'package:audioplayers/audioplayers.dart';
import '../state/app_state.dart';
import '../services/notification_service.dart';
import '../services/audio_service.dart';


class ReminderScreen extends StatefulWidget {
  const ReminderScreen({super.key});

  @override
  State<ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends State<ReminderScreen> {
  TimeOfDay? _time;
  int nextId = 100;
  final AudioPlayer _player = AudioPlayer();

final bundled = [
    {'name': 'Calm Tone', 'res': 'calm_tone'}, // references file in res/raw
    {'name': 'Bell Soft', 'res': 'bell_soft'},
    {'name': 'Chime', 'res': 'chime'},
  ];


  @override
  void initState() {
    super.initState();
    NotificationService.initialize();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _scheduleReminder(AppState appState) async {
    if (_time == null) return;

    final now = DateTime.now();
    final scheduled =
        DateTime(now.year, now.month, now.day, _time!.hour, _time!.minute);
    final actual = scheduled.isBefore(now)
        ? scheduled.add(const Duration(days: 1))
        : scheduled;

    final id = nextId++;
    final soundRes = appState.customAudioPath == null
        ? appState.selectedRingtoneResource
        : null;

    try {
      await NotificationService.scheduleNotification(
        id: id,
        title: 'PeacePulse Reminder',
        body: 'Time for your practice',
        scheduledDate: actual,
        soundRes: soundRes,
      );

      // Play either custom or bundled audio when app is open
      final delay = actual.difference(now);
      Future.delayed(delay, () async {
        if (!mounted) return;
        if (appState.customAudioPath != null) {
          await AudioService.playFile(appState.customAudioPath!);
        } else if (appState.selectedRingtoneResource != null) {
          await AudioService.playRaw(appState.selectedRingtoneResource!);
        }
      });


      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Reminder scheduled at ${_time!.format(context)} '
            '${soundRes != null ? "with bundled sound: $soundRes" : "using custom audio (app must be open)."}',
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error scheduling reminder: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reminders'),
        backgroundColor: Colors.lightBlueAccent,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_forever),
            onPressed: () async {
              await NotificationService.cancelAll();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('All reminders cleared.')));
              }
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            /// Time Picker
            Card(
              color: Colors.lightBlue.shade50,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                title: const Text('Pick time'),
                subtitle: Text(_time?.format(context) ?? 'No time chosen'),
                trailing: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.lightBlueAccent),
                  onPressed: () async {
                    final t = await showTimePicker(
                        context: context, initialTime: TimeOfDay.now());
                    if (t != null) setState(() => _time = t);
                  },
                  child: const Text('Choose'),
                ),
              ),
            ),

            const SizedBox(height: 16),

            /// Bundled Sounds
            const Text('Bundled Ringtones',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            ...bundled.map((b) {
              return Card(
                color: Colors.orange.shade50,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                margin: const EdgeInsets.symmetric(vertical: 4),
                child: ListTile(
                  title: Text(b['name']!),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.play_arrow),
                        onPressed: () async {
                          await AudioService.stop();
                          // For bundled raw audio files, play via AudioService
                          if (b['res'] != null) {
                            await AudioService.playRaw(
                                b['res']!); // new method for res/raw
                          }
                        },
                      ),

                      Radio<String>(
                        value: b['res']!,
                        groupValue: appState.selectedRingtoneResource ?? '',
                        onChanged: (v) {
                          if (v != null) appState.setRingtone(v);
                        },
                      ),
                    ],
                  ),
                ),
              );
            }),

            const Divider(height: 24),

            /// Custom Audio Picker
            Row(
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.greenAccent),
                  child: const Text('Pick custom audio'),
                  onPressed: () async {
                    final res = await FilePicker.platform
                        .pickFiles(type: FileType.audio);
                    if (res != null && res.files.single.path != null) {
                      appState.setCustomAudio(res.files.single.path!);
                      await _player.stop();
                      await _player
                          .play(DeviceFileSource(res.files.single.path!));
                    }
                  },
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    appState.customAudioPath ?? 'No file picked',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),

            const Spacer(),

            /// Schedule Reminder Button
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.lightBlueAccent),
              onPressed:
                  _time == null ? null : () => _scheduleReminder(appState),
              child: const Text('Schedule Reminder'),
            ),
          ],
        ),
      ),
    );
  }
}
