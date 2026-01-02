# GitHub Upload Guide

This guide will help you upload the PostureCare project to GitHub.

## Prerequisites

1. GitHub account (create one at https://github.com)
2. Git installed on your computer
3. GitHub CLI (optional but recommended)

## Step-by-Step Instructions

### Option 1: Using GitHub Web Interface (Easiest)

1. Go to https://github.com and log in
2. Click the "+" icon in the top right corner
3. Select "New repository"
4. Fill in the details:
   - Repository name: `PostureCare`
   - Description: "AI-powered posture monitoring and wellness application"
   - Choose Public or Private
   - DO NOT initialize with README (we already have one)
5. Click "Create repository"
6. Follow the instructions for "push an existing repository from the command line"

### Option 2: Using Command Line

Open terminal in the PostureCare directory and run:

```bash
# Initialize git repository (if not already done)
git init

# Add all files
git add .

# Create first commit
git commit -m "Initial commit: PostureCare v1.0.0"

# Add remote repository (replace with your GitHub username)
git remote add origin https://github.com/YOUR_USERNAME/PostureCare.git

# Push to GitHub
git branch -M main
git push -u origin main
```

### Option 3: Using GitHub CLI

```bash
# Login to GitHub
gh auth login

# Create repository and push
gh repo create PostureCare --public --source=. --remote=origin --push
```

## Before Uploading - Checklist

- [x] README.md created with comprehensive documentation
- [x] LICENSE file added (MIT License)
- [x] CONTRIBUTING.md for contributor guidelines
- [x] CHANGELOG.md documenting version history
- [x] SECURITY.md for security policies
- [x] .gitignore properly configured
- [ ] Update email addresses in documentation files
- [ ] Update GitHub username in URLs
- [ ] Remove any sensitive information or API keys
- [ ] Test that the app builds successfully

## Files to Update Before Upload

### 1. README.md
Replace placeholders:
- Line 156: `git clone https://github.com/yourusername/PostureCare.git`
- Line 246: `Contact: your.email@example.com`

### 2. SECURITY.md
Replace:
- Line 13: `security@posturecare.app` with your actual email

### 3. CHANGELOG.md
Replace:
- Line 82: GitHub releases URL with your username

## After Upload

1. Go to your repository settings
2. Add topics/tags: `flutter`, `android`, `ai`, `posture`, `health`, `ml-kit`
3. Add a description
4. Enable Issues and Discussions if desired
5. Create a release:
   - Go to "Releases" → "Create a new release"
   - Tag: `v1.0.0`
   - Title: "PostureCare v1.0.0 - Initial Release"
   - Upload the APK file from `build/app/outputs/flutter-apk/app-release.apk`
   - Copy changelog from CHANGELOG.md

## Repository Settings Recommendations

### General
- Enable "Automatically delete head branches" after PR merge
- Disable "Allow merge commits" (use squash or rebase)

### Branches
- Set `main` as default branch
- Add branch protection rules:
  - Require pull request reviews
  - Require status checks to pass

### Security
- Enable Dependabot alerts
- Enable security advisories

## Maintaining the Repository

### For Future Updates

```bash
# Make changes to your code
git add .
git commit -m "Description of changes"
git push origin main
```

### Creating New Releases

```bash
# Tag the release
git tag -a v1.1.0 -m "Version 1.1.0"
git push origin v1.1.0

# Then create release on GitHub with the new APK
```

## Common Issues

### Issue: Permission denied (publickey)
Solution: Set up SSH keys or use HTTPS with personal access token

### Issue: Large files rejected
Solution: Ensure APK files are in .gitignore, only commit source code

### Issue: Merge conflicts
Solution: Pull latest changes before pushing
```bash
git pull origin main
# Resolve conflicts
git push origin main
```

## Additional Resources

- [GitHub Docs](https://docs.github.com)
- [Git Basics](https://git-scm.com/book/en/v2/Getting-Started-Git-Basics)
- [Markdown Guide](https://www.markdownguide.org)

---

Good luck with your GitHub upload! If you encounter any issues, refer to GitHub's documentation or seek help in the GitHub Community.
