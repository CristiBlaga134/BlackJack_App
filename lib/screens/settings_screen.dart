import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // SETTINGS VARIABLES
  String _playerName = "";
  bool _soundOn = true;
  bool _vibrationOn = true;
  double _shakeSensitivity = 0.5;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      _playerName = prefs.getString("playerName") ?? "Player";
      _soundOn = prefs.getBool("soundOn") ?? true;
      _vibrationOn = prefs.getBool("vibrationOn") ?? true;
      _shakeSensitivity = prefs.getDouble("shakeSensitivity") ?? 0.5;
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString("playerName", _playerName);
    await prefs.setBool("soundOn", _soundOn);
    await prefs.setBool("vibrationOn", _vibrationOn);
    await prefs.setDouble("shakeSensitivity", _shakeSensitivity);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text("Settings"),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF006400), Color(0xFF013220)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [

            // PLAYER NAME
            const Text(
              "Player Name",
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
            const SizedBox(height: 6),
            TextField(
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white12,
                hintText: "Enter your name",
                hintStyle: const TextStyle(color: Colors.white54),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              controller: TextEditingController(text: _playerName),
              onChanged: (value) {
                _playerName = value;
                _saveSettings();
              },
            ),

            const SizedBox(height: 25),

            // SOUND SWITCH
            _buildSwitch(
              title: "Sound Effects",
              value: _soundOn,
              onChanged: (val) {
                setState(() => _soundOn = val);
                _saveSettings();
              },
            ),

            // VIBRATION SWITCH
            _buildSwitch(
              title: "Vibration",
              value: _vibrationOn,
              onChanged: (val) {
                setState(() => _vibrationOn = val);
                _saveSettings();
              },
            ),

            const SizedBox(height: 25),

            // SHAKE SENSITIVITY
            const Text(
              "Shake Sensitivity",
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
            Slider(
              value: _shakeSensitivity,
              min: 0.0,
              max: 1.0,
              divisions: 10,
              activeColor: Colors.orange,
              onChanged: (value) {
                setState(() => _shakeSensitivity = value);
                _saveSettings();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitch({
    required String title,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return SwitchListTile(
      title: Text(title, style: const TextStyle(color: Colors.white)),
      value: value,
      activeThumbColor: Colors.orange,
      onChanged: onChanged,
    );
  }
}
