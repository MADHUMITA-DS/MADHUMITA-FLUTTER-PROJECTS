import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppState extends ChangeNotifier {
  String? selectedRingtoneResource;
  String? customAudioPath;
  List<Map<String, dynamic>> routines = [];
  List<Map<String, dynamic>> diets = [];
  Map<String, dynamic> profile = {};

  AppState() {
    _load();
  }

  Future<void> _load() async {
    final sp = await SharedPreferences.getInstance();

    selectedRingtoneResource = sp.getString('selectedRingtone');
    customAudioPath = sp.getString('customAudioPath');

    profile = {
      'name': sp.getString('name') ?? '',
      'age': sp.getInt('age') ?? 0,
      'level': sp.getString('level') ?? 'Beginner',
    };

    final routineData = sp.getString('routines_json');
    final dietData = sp.getString('diets_json');

    if (routineData != null) {
      final List decoded = jsonDecode(routineData);
      routines = decoded.map((e) => Map<String, dynamic>.from(e)).toList();
    }

    if (dietData != null) {
      final List decoded = jsonDecode(dietData);
      diets = decoded.map((e) => Map<String, dynamic>.from(e)).toList();
    }

    notifyListeners();
  }

  Future<void> _saveRoutines() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString('routines_json', jsonEncode(routines));
  }

  Future<void> _saveDiets() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString('diets_json', jsonEncode(diets));
  }

  // 🔔 Ringtone & Custom Audio
  Future<void> setRingtone(String resName) async {
    selectedRingtoneResource = resName;
    final sp = await SharedPreferences.getInstance();
    await sp.setString('selectedRingtone', resName);
    notifyListeners();
  }

  Future<void> setCustomAudio(String path) async {
    customAudioPath = path;
    final sp = await SharedPreferences.getInstance();
    await sp.setString('customAudioPath', path);
    notifyListeners();
  }

  // 👤 Profile
  Future<void> saveProfile(String name, int age, String level) async {
    profile['name'] = name;
    profile['age'] = age;
    profile['level'] = level;

    final sp = await SharedPreferences.getInstance();
    await sp.setString('name', name);
    await sp.setInt('age', age);
    await sp.setString('level', level);

    notifyListeners();
  }

  // 🧘 Routines
  Future<void> addRoutine(String name,
      {List<Map<String, String>>? exercises}) async {
    routines.add({
      'name': name,
      'exercises': exercises ??
          [
            {'title': 'Sun Salutation', 'desc': 'Warm-up and flexibility'},
            {'title': 'Tree Pose', 'desc': 'Balance and focus'},
            {'title': 'Warrior Pose', 'desc': 'Strength and endurance'},
          ],
    });
    await _saveRoutines();
    notifyListeners();
  }

  Future<void> removeRoutineAt(int idx) async {
    routines.removeAt(idx);
    await _saveRoutines();
    notifyListeners();
  }

  // 🍎 Diets
  Future<void> addDiet(String name, List<Map<String, String>> items) async {
    diets.add({'name': name, 'items': items});
    await _saveDiets();
    notifyListeners();
  }

  Future<void> removeDietAt(int idx) async {
    diets.removeAt(idx);
    await _saveDiets();
    notifyListeners();
  }

  /// ✅ Utility to reset notifications if needed
  void clearAudioSelection() {
    selectedRingtoneResource = null;
    customAudioPath = null;
    notifyListeners();
  }
}
