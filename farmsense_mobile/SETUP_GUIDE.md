# FarmSense Flutter App - Setup & Configuration Guide

## 🎯 Quick Start

This guide will help you set up and run the FarmSense mobile app on your development machine.

## ✅ Prerequisites Checklist

- [ ] Flutter SDK installed (3.11.0+)
- [ ] Dart SDK (comes with Flutter)
- [ ] Android Studio or VS Code
- [ ] Android NDK & SDK tools
- [ ] Physical Android device or emulator (API 21+)
- [ ] Django backend running
- [ ] Internet connection for package downloads

## 📥 Installation Steps

### Step 1: Install Flutter & Dart

**Windows:**
```bash
# Download from https://flutter.dev/docs/get-started/install/windows
# Extract and add to PATH environment variable
flutter --version
dart --version
```

### Step 2: Clone/Navigate to Project

```bash
cd "c:\Users\HP\OneDrive\Desktop\Framsense\farmsense_mobile"
```

### Step 3: Check Flutter Setup

```bash
flutter doctor
```

Ensure all required components show green checkmarks.

### Step 4: Install Dependencies

```bash
flutter clean
flutter pub get
flutter pub upgrade
```

### Step 5: Configure API Endpoint

**Edit `lib/core/constants/app_constants.dart`:**

```dart
// Change this to your Django backend URL
static const String baseUrl = 'http://10.0.2.2:8000/api';
// OR for actual device:
static const String baseUrl = 'http://YOUR_PC_IP:8000/api';
```

**Finding your PC IP:**
```bash
# Windows Command Prompt
ipconfig

# Look for IPv4 Address (e.g., 192.168.x.x)
```

### Step 6: Run the App

**On Emulator:**
```bash
flutter emulators
flutter emulators launch Pixel_4_API_30  # or your emulator
flutter run
```

**On Physical Device:**
```bash
# Enable USB Debugging on device
# Connect device via USB
flutter devices
flutter run
```

## 🔧 Configuration Files

### Key Configuration Points

#### 1. API Endpoints (`lib/core/constants/app_constants.dart`)

```dart
class AppConstants {
  static const String baseUrl = 'http://10.0.2.2:8000/api';
  static const String loginEndpoint = '/auth/login';
  static const String livestockEndpoint = '/livestock';
  // ... more endpoints
}
```

#### 2. Riverpod Setup (`lib/shared/providers/repository_providers.dart`)

All providers are auto-configured. No changes needed unless adding new repositories.

#### 3. Routing Configuration (`lib/routes/app_router.dart`)

Routes are configured with GoRouter. To add new routes:

```dart
GoRoute(
  path: '/your-route',
  builder: (context, state) => YourScreen(),
),
```

#### 4. Theme Configuration (`lib/theme/app_theme.dart`)

Customize colors, fonts, and Material 3 theme here.

## 📱 Running on Different Devices

### Android Emulator

```bash
# List available emulators
flutter emulators

# Launch specific emulator
flutter emulators launch Pixel_4_API_30

# Run app
flutter run
```

### Physical Android Device

```bash
# Enable Developer Options: Settings > About > Tap Build Number 7x
# Enable USB Debugging: Developer Options > USB Debugging

# Connect device and run
flutter run
```

### iOS (if supporting iOS)

```bash
flutter run -t lib/main.dart
```

## 🏃 Running the App

### Development Mode (Hot Reload)

```bash
flutter run
```

Press `r` to hot reload, `R` to hot restart.

### Release Mode

```bash
flutter run --release
```

### With Debugging

```bash
flutter run --debug
```

## 🌍 Testing API Connection

### Step 1: Start Django Backend

```bash
python manage.py runserver 0.0.0.0:8000
```

### Step 2: Test Login Endpoint

Using Postman or curl:

```bash
curl -X POST http://YOUR_IP:8000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "farmer@example.com",
    "password": "password123"
  }'
```

### Step 3: Verify Response

Should return:
```json
{
  "access_token": "eyJ0eXAiOiJKV1QiLCJhbGc...",
  "refresh_token": "eyJ0eXAiOiJKV1QiLCJhbGc...",
  "user": {
    "id": 1,
    "email": "farmer@example.com",
    "first_name": "John",
    "last_name": "Doe",
    "farm_name": "Green Farm"
  }
}
```

## 🐛 Debugging

### Enable Logging

Logging is built-in. Check Android Studio logcat:

```bash
flutter logs
```

### Common Issues & Solutions

**Issue: "Connection refused" error**
```
Solution: 
1. Ensure Django backend is running
2. Check API URL in AppConstants
3. For emulator, use 10.0.2.2 instead of localhost
4. For physical device, use your PC's IP address
```

**Issue: "Certificate verification failed"**
```
Solution:
1. Use HTTP instead of HTTPS for development
2. Or: Add certificate to Android keystore
```

**Issue: "No package 'flutter'"**
```
Solution:
flutter pub get
flutter pub upgrade
```

**Issue: App crashes on login**
```
Solution:
1. Check logcat for error details (flutter logs)
2. Verify API response format matches models
3. Check token storage permissions
```

## 📝 Test Credentials

Once your backend is set up, use these to test:

```
Email: farmer@example.com
Password: TestPass123!

Farm Name: Demo Farm
```

## 🚀 Next Steps

1. ✅ Install dependencies
2. ✅ Configure API endpoint
3. ✅ Run `flutter run`
4. ✅ Login with test credentials
5. ✅ Navigate through features
6. ✅ Check logs for any errors

## 📞 Support Resources

### Flutter Resources
- [Flutter Docs](https://flutter.dev/docs)
- [Flutter Codelabs](https://codelabs.developers.google.com/)
- [Stack Overflow - flutter tag](https://stackoverflow.com/questions/tagged/flutter)

### Package Documentation
- [Riverpod](https://riverpod.dev)
- [GoRouter](https://pub.dev/packages/go_router)
- [Dio](https://pub.dev/packages/dio)
- [Hive](https://pub.dev/packages/hive)
- [fl_chart](https://pub.dev/packages/fl_chart)

## ✨ Tips & Tricks

### Hot Reload Workflow

1. Make code changes
2. Press `r` in terminal
3. App updates instantly
4. Preserves app state

### Extract Widget Refactoring

In VS Code:
1. Select widget code
2. Right-click → Refactor → Extract Widget
3. Enter new widget name

### Use Emulator with Better Performance

```bash
# Use hardware acceleration
flutter emulators launch Pixel_4_API_30 --gpu on
```

### View Widget Hierarchy

```bash
# Enable DevTools
flutter pub global activate devtools
devtools
```

Then open DevTools in browser and attach to running app.

### Format & Analyze Code

```bash
# Format code
flutter format lib/

# Analyze for issues
flutter analyze

# Run with stricter analysis
flutter analyze --fatal-infos
```

---

**Last Updated:** February 2026

**Questions?** Check README.md or code comments for more details.

**Ready to develop?** Start with dashboard_screen.dart and build from there!
