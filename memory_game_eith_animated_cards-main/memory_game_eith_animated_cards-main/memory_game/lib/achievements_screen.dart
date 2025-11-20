import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'provider.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  Widget _badge(String title, String val, IconData icon, Color c) {
    return Column(
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: c,
          child: Icon(icon, color: Colors.white),
        ),
        const SizedBox(height: 8),
        Text(title, style: const TextStyle(color: Colors.white70)),
        Text(
          val,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final ach = Provider.of<Achievements>(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Achievements'),
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            GridView.count(
              shrinkWrap: true,
              crossAxisCount: 2,
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
              children: [
                _badge(
                  'Easy Completed',
                  '${ach.completedCount(GameDifficulty.easy)}',
                  Icons.light_mode,
                  Colors.purple,
                ),
                _badge(
                  'Medium Completed',
                  '${ach.completedCount(GameDifficulty.medium)}',
                  Icons.wb_sunny,
                  Colors.blue,
                ),
                _badge(
                  'Hard Completed',
                  '${ach.completedCount(GameDifficulty.hard)}',
                  Icons.whatshot,
                  Colors.red,
                ),
                _badge(
                  'Advanced Completed',
                  '${ach.completedCount(GameDifficulty.advanced)}',
                  Icons.auto_awesome,
                  Colors.orange,
                ),
              ],
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.timeline_outlined),
              title: const Text('Total Moves'),
              trailing: Text('${ach.totalMoves}'),
            ),
            ListTile(
              leading: const Icon(Icons.favorite),
              title: const Text('Pairs Matched'),
              trailing: Text('${ach.pairsMatched}'),
            ),
            const Spacer(),
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close),
              label: const Text('Close'),
            ),
          ],
        ),
      ),
    );
  }
}
