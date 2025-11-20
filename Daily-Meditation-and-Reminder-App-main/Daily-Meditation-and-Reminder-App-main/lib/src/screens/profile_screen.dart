import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _name = TextEditingController();
  final _age = TextEditingController();
  String _level = 'Beginner';

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    _name.text = appState.profile['name'] ?? '';
    _age.text = (appState.profile['age'] ?? '').toString();
    _level = appState.profile['level'] ?? 'Beginner';

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: _name, decoration: const InputDecoration(labelText: 'Name')),
            TextField(controller: _age, decoration: const InputDecoration(labelText: 'Age'), keyboardType: TextInputType.number),
            const SizedBox(height:12),
            DropdownButton<String>(
              value: _level,
              items: const [DropdownMenuItem(value: 'Beginner', child: Text('Beginner')), DropdownMenuItem(value: 'Intermediate', child: Text('Intermediate')), DropdownMenuItem(value: 'Advanced', child: Text('Advanced'))],
              onChanged: (v) { if (v!=null) setState(()=> _level = v); },
            ),
            const SizedBox(height:12),
            ElevatedButton(child: const Text('Save'), onPressed: () {
              final name = _name.text.trim();
              final age = int.tryParse(_age.text.trim()) ?? 0;
              appState.saveProfile(name, age, _level);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile saved')));
            })
          ],
        ),
      ),
    );
  }
}
