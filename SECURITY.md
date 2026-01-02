# Security Policy

## Supported Versions

We release patches for security vulnerabilities in the following versions:

| Version | Supported          |
| ------- | ------------------ |
| 1.0.x   | :white_check_mark: |

## Reporting a Vulnerability

If you discover a security vulnerability in PostureCare, please report it by emailing security@posturecare.app (or opening a private security advisory on GitHub).

Please include:
- Description of the vulnerability
- Steps to reproduce
- Potential impact
- Suggested fix (if any)

We will respond within 48 hours and work with you to address the issue promptly.

## Security Measures

PostureCare implements the following security practices:

### Data Privacy
- All user data stored locally on device
- No cloud synchronization by default
- Camera feed processed in real-time (not saved)
- No third-party analytics or tracking

### Permissions
- Camera: Required for pose detection only
- Vibration: For haptic feedback
- Notifications: For reminders (optional)

### Code Security
- Regular dependency updates
- Static code analysis
- No hardcoded credentials
- Secure local storage using SharedPreferences

Thank you for helping keep PostureCare secure!
