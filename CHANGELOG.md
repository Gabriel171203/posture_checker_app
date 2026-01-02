# Changelog

All notable changes to PostureCare will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-01-02

### Added
- Real-time AI-powered posture detection using Google ML Kit
- Personalized calibration system for individual posture profiles
- Live camera feed with skeleton overlay visualization
- Gamification system with XP, levels, and achievement badges
- 30-Day Posture Challenge with automatic progress tracking
- AI Voice Coach for audio feedback and reminders
- Pomodoro Focus Timer with integrated posture monitoring
- Comprehensive analytics dashboard with daily and weekly reports
- Hourly heatmap visualization for detailed posture analysis
- Guided stretch library with 8 exercises
- 3-minute quick routine mode for busy schedules
- Smart workday scheduling with customizable notifications
- Eye care reminders following the 20-20-20 rule
- Multiple theme options (Indigo, Emerald, Amber, Crimson)
- CSV export functionality for posture data
- Onboarding tutorial for new users
- Premium app icon with glassmorphic design
- Offline-first architecture with local data storage
- Customizable alert settings (delay, vibration, sound)
- Ghost pose overlay for visual guidance
- Session statistics and completion summaries

### Technical
- Flutter 3.x framework
- Google ML Kit Pose Detection v0.14.0
- Android SDK 36 support (minimum SDK 21)
- Core library desugaring for backward compatibility
- Wakelock integration for uninterrupted monitoring
- Local notifications with timezone support
- Text-to-speech integration for voice coaching
- SharedPreferences for data persistence
- FL Chart for data visualization

### Fixed
- Runtime crash in StatsService for legacy data compatibility
- Android SDK 36 build compatibility issues
- Null safety in hourly tracking system
- Vibration feedback timing accuracy
- Theme switching reactivity across all screens

### Security
- Camera feed processed locally (not stored)
- All data stored on-device only
- No cloud synchronization or external data transmission
- No user tracking or analytics

## [Unreleased]

### Planned
- iOS version support
- Multi-user profile management
- Cloud backup (optional)
- Apple Watch integration
- Desktop companion application
- Advanced posture analytics with ML insights
- Social features and community leaderboards
- Integration with health tracking platforms
- Customizable exercise routines
- Video tutorials for stretches

---

For more details on each release, see the [GitHub Releases](https://github.com/yourusername/PostureCare/releases) page.
