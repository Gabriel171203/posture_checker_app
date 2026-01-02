# PostureCare

A comprehensive AI-powered posture monitoring and wellness application built with Flutter. PostureCare helps users maintain healthy posture habits through real-time detection, gamification, and personalized coaching.

## Overview

PostureCare leverages Google ML Kit's pose detection to provide real-time feedback on your sitting posture. The app combines advanced AI technology with engaging gamification elements to make posture improvement both effective and enjoyable.

## Key Features

### Real-Time Monitoring
- AI-powered pose detection using Google ML Kit
- Live camera feed with skeleton overlay
- Instant feedback on posture quality
- Customizable alert thresholds

### Personalization
- One-time calibration for your ideal posture
- Ghost pose overlay for visual guidance
- Adjustable sensitivity settings
- Multiple theme options (Indigo, Emerald, Amber, Crimson)

### Gamification & Motivation
- XP and leveling system
- Achievement badges
- 30-Day Posture Challenge
- Progress tracking and statistics

### Wellness Features
- Guided stretch library with 8 exercises
- 3-minute quick routine mode
- Eye care reminders (20-20-20 rule)
- Smart workday scheduling

### Productivity Integration
- Pomodoro Focus Timer (25-minute sessions)
- Posture monitoring during focus time
- Automatic break reminders
- Session statistics

### Analytics
- Daily and weekly posture reports
- Hourly heatmap visualization
- CSV export functionality
- Historical trend analysis

### Smart Notifications
- AI Voice Coach for audio reminders
- Customizable vibration alerts
- Scheduled workday notifications
- Break time prompts

## Technical Stack

- **Framework**: Flutter 3.x
- **Language**: Dart
- **AI/ML**: Google ML Kit Pose Detection
- **State Management**: StatefulWidget with Provider pattern
- **Local Storage**: SharedPreferences
- **Charts**: FL Chart
- **Notifications**: Flutter Local Notifications
- **TTS**: Flutter TTS

## Requirements

### Development
- Flutter SDK 3.0 or higher
- Dart SDK 3.0 or higher
- Android Studio / VS Code
- Android SDK 36 (compileSdk)
- Minimum Android SDK 21 (Android 5.0)

### Device
- Android 5.0 (API 21) or higher
- Camera permission
- Minimum 100MB free storage

## Installation

### For Users
1. Download the latest APK from the releases page
2. Enable "Install from Unknown Sources" in your device settings
3. Install the APK
4. Grant camera and notification permissions

### For Developers

1. Clone the repository:
```bash
git clone https://github.com/yourusername/PostureCare.git
cd PostureCare
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run
```

4. Build release APK:
```bash
flutter build apk --release
```

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── screens/                  # UI screens
│   ├── dashboard_screen.dart
│   ├── detector_screen.dart
│   ├── history_screen.dart
│   ├── settings_screen.dart
│   ├── pomodoro_screen.dart
│   ├── challenges_screen.dart
│   └── stretch_library_screen.dart
├── services/                 # Business logic
│   ├── pose_detector_service.dart
│   ├── stats_service.dart
│   ├── settings_service.dart
│   ├── gamification_service.dart
│   ├── voice_coach_service.dart
│   ├── challenge_service.dart
│   └── theme_service.dart
├── utils/                    # Utilities
│   └── posture_analyzer.dart
└── widgets/                  # Reusable widgets
    ├── pose_painter.dart
    └── camera_view.dart
```

## Configuration

### Android Permissions
The app requires the following permissions (automatically requested):
- `CAMERA` - For pose detection
- `VIBRATE` - For haptic feedback
- `POST_NOTIFICATIONS` - For reminders (Android 13+)

### Customization
Users can customize:
- Alert delay (1-10 seconds)
- Vibration intensity
- Theme colors
- Notification schedule
- Voice coach settings

## Usage Guide

### First Time Setup
1. Launch the app and complete the onboarding tutorial
2. Position your phone on your desk at eye level
3. Sit with proper posture and tap "Calibrate"
4. Start monitoring your posture in real-time

### Daily Use
1. Open the app and navigate to "Live Monitoring"
2. The app will alert you when your posture deteriorates
3. Earn XP for maintaining good posture
4. Complete daily challenges to build healthy habits

### Focus Mode
1. Tap "Focus Mode" to start a 25-minute Pomodoro session
2. The app monitors your posture in the background
3. Receive gentle reminders if you slouch
4. Take a guided stretch break when the timer ends

## Performance

- Real-time pose detection: ~30 FPS
- Battery impact: Moderate (camera usage)
- Storage: ~100MB (app + data)
- Network: Offline-first (no internet required)

## Privacy

PostureCare is designed with privacy in mind:
- All data stored locally on device
- No cloud synchronization
- No user tracking or analytics
- Camera feed processed in real-time (not saved)

## Known Limitations

- Requires good lighting for accurate detection
- Works best with front-facing camera
- Battery consumption during active monitoring
- Limited to Android platform (iOS support planned)

## Roadmap

- [ ] iOS version
- [ ] Multi-user profiles
- [ ] Cloud backup (optional)
- [ ] Apple Watch integration
- [ ] Desktop companion app
- [ ] Advanced posture analytics
- [ ] Social features and leaderboards

## Contributing

Contributions are welcome! Please read our contributing guidelines before submitting pull requests.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Acknowledgments

- Google ML Kit team for pose detection API
- Flutter team for the amazing framework
- All contributors and testers

## Support

For issues, questions, or suggestions:
- Open an issue on GitHub
- Contact: your.email@example.com

## Changelog

### Version 1.0.0 (January 2026)
- Initial release
- Real-time pose detection
- Gamification system
- 30-Day Challenge
- Pomodoro integration
- Analytics dashboard
- Multiple themes
- Voice coaching

---

Built with Flutter and passion for better health.
