# Contributing to PostureCare

Thank you for your interest in contributing to PostureCare! This document provides guidelines and instructions for contributing.

## Code of Conduct

By participating in this project, you agree to maintain a respectful and inclusive environment for all contributors.

## How to Contribute

### Reporting Bugs

Before creating a bug report, please check existing issues to avoid duplicates.

When filing a bug report, include:
- Clear description of the issue
- Steps to reproduce
- Expected vs actual behavior
- Device information (Android version, device model)
- Screenshots if applicable
- Error logs or stack traces

### Suggesting Features

Feature suggestions are welcome! Please:
- Check if the feature has already been suggested
- Clearly describe the feature and its benefits
- Explain the use case
- Consider implementation complexity

### Pull Requests

1. Fork the repository
2. Create a new branch from `main`
3. Make your changes
4. Write or update tests if applicable
5. Ensure code follows the project style
6. Update documentation as needed
7. Commit with clear, descriptive messages
8. Push to your fork
9. Submit a pull request

### Development Setup

```bash
# Clone your fork
git clone https://github.com/yourusername/PostureCare.git

# Add upstream remote
git remote add upstream https://github.com/original/PostureCare.git

# Install dependencies
flutter pub get

# Run tests
flutter test

# Run the app
flutter run
```

### Code Style

- Follow Dart style guide
- Use meaningful variable and function names
- Add comments for complex logic
- Keep functions focused and concise
- Run `flutter analyze` before committing

### Commit Messages

Use clear and descriptive commit messages:
- Use present tense ("Add feature" not "Added feature")
- Keep first line under 50 characters
- Add detailed description if needed
- Reference issues when applicable

Example:
```
Add hourly heatmap visualization

- Implement hourly data tracking in StatsService
- Create heatmap widget in HistoryScreen
- Add color coding for posture quality

Fixes #123
```

### Testing

- Write tests for new features
- Ensure existing tests pass
- Test on multiple Android versions if possible
- Verify UI changes on different screen sizes

## Project Structure

Please maintain the existing project structure:
- `lib/screens/` - UI screens
- `lib/services/` - Business logic and data management
- `lib/widgets/` - Reusable UI components
- `lib/utils/` - Helper functions and utilities

## Questions?

If you have questions about contributing, feel free to:
- Open an issue with the "question" label
- Reach out to maintainers

Thank you for contributing to PostureCare!
