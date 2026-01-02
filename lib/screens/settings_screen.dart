import 'package:flutter/material.dart';
import '../services/settings_service.dart';
import '../services/notification_service.dart';
import '../main.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final SettingsService _settingsService = SettingsService();

  bool _vibrationEnabled = true;
  bool _soundEnabled = false;
  bool _eyeCareEnabled = true;
  int _alertDelay = 3;
  bool _scheduleEnabled = false;
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 17, minute: 0);
  bool _voiceCoachEnabled = true;
  String _selectedTheme = 'Indigo';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final vib = await _settingsService.getVibrationEnabled();
    final snd = await _settingsService.getSoundEnabled();
    final eye = await _settingsService.getEyeCareEnabled();
    final delay = await _settingsService.getAlertDelay();
    final sched = await _settingsService.getScheduleEnabled();
    final startH = await _settingsService.getWorkStartHour();
    final startM = await _settingsService.getWorkStartMin();
    final endH = await _settingsService.getWorkEndHour();
    final endM = await _settingsService.getWorkEndMin();
    final voice = await _settingsService.getVoiceCoachEnabled();
    final theme = await _settingsService.getThemePalette();

    if (mounted) {
      setState(() {
        _vibrationEnabled = vib;
        _soundEnabled = snd;
        _eyeCareEnabled = eye;
        _alertDelay = delay;
        _scheduleEnabled = sched;
        _startTime = TimeOfDay(hour: startH, minute: startM);
        _endTime = TimeOfDay(hour: endH, minute: endM);
        _voiceCoachEnabled = voice;
        _selectedTheme = theme;
      });
    }
  }

  Future<void> _updateNotifications() async {
    final ns = NotificationService();
    await ns.cancelAll();
    
    if (_scheduleEnabled) {
      // Start of work reminder
      await ns.scheduleDailyReminder(
        id: 1,
        title: "Good Morning! ☀️",
        body: "Time to start your workday. Don't forget to monitor your posture!",
        hour: _startTime.hour,
        minute: _startTime.minute,
      );

      // End of work reminder
      await ns.scheduleDailyReminder(
        id: 2,
        title: "Workday Complete! 🌙",
        body: "Great job today. Remember to stretch before you finish!",
        hour: _endTime.hour,
        minute: _endTime.minute,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildSectionHeader("Alerts & Feedback"),
          const SizedBox(height: 12),
          _buildSwitchTile(
            title: "Vibration Alert",
            subtitle: "Haptic feedback on bad posture",
            value: _vibrationEnabled,
            icon: Icons.vibration,
            onChanged: (val) async {
              await _settingsService.setVibrationEnabled(val);
              setState(() => _vibrationEnabled = val);
            },
          ),
          _buildSwitchTile(
            title: "Sound Alert",
            subtitle: "Play sound on bad posture",
            value: _soundEnabled,
            icon: Icons.volume_up,
            onChanged: (val) async {
              await _settingsService.setSoundEnabled(val);
              setState(() => _soundEnabled = val);
            },
          ),
          _buildSwitchTile(
            title: "Voice Coach",
            subtitle: "AI voice guidance on bad posture",
            value: _voiceCoachEnabled,
            icon: Icons.record_voice_over_outlined,
            color: Colors.pinkAccent,
            onChanged: (val) async {
              await _settingsService.setVoiceCoachEnabled(val);
              setState(() => _voiceCoachEnabled = val);
            },
          ),
          const SizedBox(height: 24),
          _buildSectionHeader("Wellness Features"),
          const SizedBox(height: 12),
          _buildSwitchTile(
            title: "Eye Care (20-20-20)",
            subtitle: "Reminder to look away every 20 mins",
            value: _eyeCareEnabled,
            icon: Icons.remove_red_eye_outlined,
            color: Colors.cyanAccent,
            onChanged: (val) async {
              await _settingsService.setEyeCareEnabled(val);
              setState(() => _eyeCareEnabled = val);
            },
          ),
          const SizedBox(height: 24),
          _buildSectionHeader("Workday Schedule"),
          const SizedBox(height: 12),
          _buildSwitchTile(
            title: "Routine Reminders",
            subtitle: "Notify me when work starts/ends",
            value: _scheduleEnabled,
            icon: Icons.notifications_active_outlined,
            color: Colors.amberAccent,
            onChanged: (val) async {
              await _settingsService.setScheduleEnabled(val);
              setState(() => _scheduleEnabled = val);
              await _updateNotifications();
            },
          ),
          if (_scheduleEnabled) ...[
            _buildTimeTile(
              title: "Start Work",
              time: _startTime,
              icon: Icons.wb_sunny_outlined,
              onTap: () async {
                final time = await showTimePicker(context: context, initialTime: _startTime);
                if (time != null) {
                  await _settingsService.setWorkStart(time.hour, time.minute);
                  setState(() => _startTime = time);
                  await _updateNotifications();
                }
              },
            ),
            _buildTimeTile(
              title: "End Work",
              time: _endTime,
              icon: Icons.nightlight_round_outlined,
              onTap: () async {
                final time = await showTimePicker(context: context, initialTime: _endTime);
                if (time != null) {
                  await _settingsService.setWorkEnd(time.hour, time.minute);
                  setState(() => _endTime = time);
                  await _updateNotifications();
                }
              },
            ),
          ],
          const SizedBox(height: 24),
          _buildSectionHeader("Personalization"),
          const SizedBox(height: 12),
          _buildThemeSelector(),
          const SizedBox(height: 24),
          _buildSectionHeader("Thresholds"),
          const SizedBox(height: 12),
          _buildDelayPicker(),
          const SizedBox(height: 40),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent.withValues(alpha: 0.1),
              foregroundColor: Colors.redAccent,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              elevation: 0,
            ),
            onPressed: () async {
              await _settingsService.clearCalibration();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Calibration reset")),
              );
            },
            child: const Text("Reset Calibration Data"),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title.toUpperCase(),
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.bold,
        color: Colors.white.withValues(alpha: 0.5),
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required IconData icon,
    required ValueChanged<bool> onChanged,
    Color color = Colors.indigoAccent,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(20),
      ),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(title, style: const TextStyle(color: Colors.white)),
        subtitle: Text(subtitle, style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 12)),
        trailing: Switch(
          value: value,
          onChanged: onChanged,
          activeTrackColor: color.withValues(alpha: 0.5),
          activeThumbColor: color,
        ),
      ),
    );
  }

  Widget _buildTimeTile({
    required String title,
    required TimeOfDay time,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(20),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.amberAccent),
        title: Text(title, style: const TextStyle(color: Colors.white)),
        trailing: Text(
          time.format(context),
          style: const TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold),
        ),
        onTap: onTap,
      ),
    );
  }

  Widget _buildDelayPicker() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.timer_outlined, color: Colors.orangeAccent, size: 20),
              SizedBox(width: 12),
              Text("Alert Delay", style: TextStyle(color: Colors.white)),
            ],
          ),
          Slider(
            value: _alertDelay.toDouble(),
            min: 1,
            max: 10,
            divisions: 9,
            label: "$_alertDelay sec",
            activeColor: Colors.orangeAccent,
            onChanged: (val) {
              setState(() => _alertDelay = val.toInt());
            },
            onChangeEnd: (val) async {
              await _settingsService.setAlertDelay(val.toInt());
            },
          ),
          Text(
            "Triggers alert after $_alertDelay seconds of bad posture",
            style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildThemeSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(20),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedTheme,
          dropdownColor: const Color(0xFF1E293B),
          icon: const Icon(Icons.palette_outlined, color: Colors.indigoAccent),
          style: const TextStyle(color: Colors.white),
          isExpanded: true,
          items: ['Indigo', 'Emerald', 'Amber', 'Crimson'].map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(value),
            );
          }).toList(),
          onChanged: (val) async {
            if (val != null) {
              await _settingsService.setThemePalette(val);
              setState(() => _selectedTheme = val);
              themeNotifier.value = val;
            }
          },
        ),
      ),
    );
  }
}
