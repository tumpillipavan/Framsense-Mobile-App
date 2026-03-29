# FarmSense - Troubleshooting & Debugging Guide

Complete guide to resolving common issues and debugging FarmSense mobile app.

## 🔴 Common Issues & Solutions

### Build & Setup Issues

#### Issue: "flutter: command not found"
**Solution:**
```bash
# Add Flutter to PATH (Windows)
# 1. Download Flutter SDK
# 2. Add to PATH: C:\flutter\bin

# Verify installation
flutter --version
flutter doctor
```

#### Issue: Pub get fails / Dependency conflicts
**Solution:**
```bash
# Clear pub cache
flutter pub cache clean

# Update dependencies
flutter pub get
flutter pub upgrade

# Or clean and rebuild
flutter clean
flutter pub get
```

#### Issue: "Android SDK not found"
**Solution:**
```bash
# Check status
flutter doctor -v

# Install missing components
# Download Android SDK from Android Studio
# Set ANDROID_HOME environment variable
# Windows: setx ANDROID_HOME "C:\Android\sdk"
```

#### Issue: Build fails with "UnknownHostException"
**Solution:**
```bash
# This is usually network connectivity
# Check your internet connection
# Try behind proxy:
flutter pub get --http-client=io
```

### Runtime Issues

#### Issue: App crashes on startup
**Solution:**
```dart
// Check main.dart is properly configured
// Verify ProviderScope wraps the app:
void main() {
  runApp(
    ProviderScope(
      child: FarmSenseApp(),
    ),
  );
}

// Check lib/routes/app_router.dart exists
// Run with debug output
```

```bash
flutter run -v  # Verbose logging
```

#### Issue: "MissingPluginException" at runtime
**Solution:**
```bash
# Rebuild the app
flutter clean
flutter pub get
flutter run

# If still fails, rebuild platform channels
flutter build apk --clean   # For production
```

#### Issue: Blank/white screen on launch
**Solution:**
- Check `main.dart` for initialization errors
- Verify `app_router.dart` is valid
- Check theme colors in `app_theme.dart`
- Enable verbose logging: `flutter run -v`
- Check device logs: `flutter logs`

### Navigation Issues

#### Issue: Route not found "Unknown route: /livestock"
**Solution:**
Check `lib/routes/app_router.dart`:

```dart
// Verify route is defined:
GoRoute(
  path: '/livestock',
  name: 'livestock',
  builder: (context, state) => LivestockListScreen(),
),
```

Verify route names in `RoutePaths`:
```dart
static const String livestockList = '/livestock';
```

#### Issue: Navigation doesn't work in dialog
**Solution:**
```dart
// In dialogs, use `context` from parent, not dialog
Navigator.pop(context);  // Wrong in dialog
context.pop();           // Correct with GoRouter
```

#### Issue: Back button doesn't work
**Solution:**
```dart
// Ensure using GoRouter, not default Navigator
// In Screen:
FloatingActionButton(
  child: Icon(Icons.arrow_back),
  onPressed: () => context.pop(),  // GoRouter
  // NOT: Navigator.pop(context)
)
```

### State Management Issues

#### Issue: Widget not rebuilding after state change
**Solution:**
```dart
// Verify using ConsumerWidget:
class MyScreen extends ConsumerWidget {  // ✓ Correct
  // NOT: extends StatelessWidget

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the provider
    final state = ref.watch(authProvider);
    // ...
  }
}
```

#### Issue: "Bad state: No providers found on this element"
**Solution:**
Wrap app with ProviderScope in `main.dart`:
```dart
void main() {
  runApp(
    ProviderScope(  // ✓ Must have this
      child: FarmSenseApp(),
    ),
  );
}
```

#### Issue: Infinite rebuild loop
**Solution:**
```dart
// Don't call watch in event handlers:
// WRONG:
ElevatedButton(
  onPressed: () {
    ref.watch(authProvider);  // ❌ Don't do this
  },
)

// CORRECT:
ElevatedButton(
  onPressed: () {
    final auth = ref.read(authProvider.notifier);
    auth.login(email, password);
  },
)
```

### API & Network Issues

#### Issue: "Connection refused" / Cannot reach backend
**Solution:**

1. **Verify backend is running:**
```bash
# Django backend
python manage.py runserver 0.0.0.0:8000

# Check it's accessible
curl http://localhost:8000/api/
```

2. **Check API URL:**
   - Edit `lib/core/constants/app_constants.dart`
   - For emulator: `http://10.0.2.2:8000/api`
   - For device: `http://192.168.x.x:8000/api`
   - For production: `https://api.example.com/api`

3. **Check network connectivity:**
```bash
# Android emulator
adb shell ping 8.8.8.8

# Device on same WiFi
ping 192.168.1.100
```

#### Issue: "CORS error" / Access-Control-Allow-Origin
**Solution:**

In Django `settings.py`:
```python
INSTALLED_APPS = [
    'corsheaders',
    # ... rest
]

MIDDLEWARE = [
    'corsheaders.middleware.CorsMiddleware',
    'django.middleware.common.CommonMiddleware',
    # ... rest
]

CORS_ALLOWED_ORIGINS = [
    'http://localhost:8000',
    'http://10.0.2.2:8000',
    'http://192.168.1.100:8000',
]
```

#### Issue: "SSL Certificate verification failed"
**Solution - Development Only:**

In `lib/core/services/http_client.dart`:
```dart
dio.httpClientAdapter = HttpClientAdapter()
  ..onHttpClientCreate = (HttpClient client) {
    client.badCertificateCallback = (X509Certificate cert, String host, int port) => true;
    return client;
  };
```

⚠️ **NEVER use in production!**

#### Issue: Request timeout (30 second wait)
**Solution:**

In `lib/core/constants/app_constants.dart`:
```dart
// Increase timeouts if backend is slow
static const Duration connectTimeout = Duration(seconds: 60);
static const Duration receiveTimeout = Duration(seconds: 60);
```

#### Issue: 401 Unauthorized even with valid token
**Solution:**

1. Check token is being saved:
```dart
// In login response
await _httpClient.setToken(authResponse.accessToken);
```

2. Check token is being sent:
```bash
# Enable logging in http_client.dart
logger.i('Auth Header: ${headers['Authorization']}');
```

3. Verify token format (should have Bearer prefix):
```
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

#### Issue: 404 Not Found for API endpoints
**Solution:**

1. Verify endpoint exists on backend:
```bash
curl -X GET http://localhost:8000/api/livestock/
```

2. Check endpoint in `app_constants.dart`:
```dart
static const String livestockEndpoint = '/livestock';  // No leading slash
```

3. Verify full URL is correct:
```dart
// Should be: http://baseurl/api/livestock
// Not: http://baseurl/livestock
```

### Authentication Issues

#### Issue: Logout doesn't return to login screen
**Solution:**

In `auth_notifier.dart`, ensure logout clears auth state:
```dart
Future<void> logout() async {
  try {
    await _authRepository.logout();
    state = state.copyWith(
      isAuthenticated: false,
      accessToken: null,
      user: null,
    );
  } catch (e) {
    state = state.copyWith(error: e.toString());
  }
}
```

Verify router redirect in `app_router.dart`:
```dart
redirect: (context, state) {
  final isAuth = ref.watch(isAuthenticatedProvider);
  if (!isAuth && !state.matchedLocation.startsWith('/login')) {
    return '/login';
  }
  return null;
}
```

#### Issue: Login credentials not being sent
**Solution:**

In repositories, verify request body:
```dart
Future<AuthResponse> login(String email, String password) async {
  final response = await _httpClient.post<Map<String, dynamic>>(
    '/auth/login',
    data: {
      'email': email,      // ✓ Include data
      'password': password,
    },
  );
  return AuthResponse.fromJson(response);
}
```

#### Issue: Token not refreshing after expiry
**Solution:**

Implement refresh in http client interceptor:
```dart
void _onError(DioException e, ErrorInterceptorHandler handler) {
  if (e.response?.statusCode == 401) {
    // Attempt refresh
    _refreshToken().then((_) {
      // Retry request
    });
  }
}
```

### UI/Display Issues

#### Issue: Widgets not styled with farm colors
**Solution:**

1. Check theme is applied in `main.dart`:
```dart
MaterialApp.router(
  theme: AppTheme.lightTheme(),
  darkTheme: AppTheme.darkTheme(),
)
```

2. Use theme colors in widgets:
```dart
// Correct:
Container(
  color: Theme.of(context).primaryColor,
)

// NOT:
Container(
  color: Color(0xFF2D5016),  // Don't hardcode colors
)
```

#### Issue: Text is too small/large
**Solution:**

Check text scaling in `app_theme.dart`:
```dart
// Adjust TextTheme if needed
textTheme: const TextTheme(
  displayLarge: TextStyle(fontSize: 32),
  bodyMedium: TextStyle(fontSize: 14),
)
```

In screens, ensure responsive sizing:
```dart
Text(
  'Hello',
  style: Theme.of(context).textTheme.displayLarge,
)
```

#### Issue: Images not displaying
**Solution:**

For network images:
```dart
Image.network(
  imageUrl,
  errorBuilder: (context, error, stackTrace) {
    return Container(
      color: Colors.grey[300],
      child: Icon(Icons.image_not_supported),
    );
  },
)
```

#### Issue: Bottom navigation bar not working
**Solution:**

In `_BottomNavigation` widget:
```dart
BottomNavigationBar(
  currentIndex: _selectedIndex,
  onTap: (index) {
    setState(() => _selectedIndex = index);
    // Navigate based on index
    switch (index) {
      case 0:
        context.go('/dashboard');
      case 1:
        context.go('/livestock');
      // ...
    }
  },
)
```

## 🐛 Debugging Tools & Techniques

### Enable Verbose Logging

```bash
# Run with full logging
flutter run -v --debug

# See all HTTP requests
# Enable in http_client.dart:
dio.interceptors.add(
  PrettyDioLogger(
    requestHeader: true,
    requestBody: true,
    responseBody: true,
    responseHeader: true,
  ),
);
```

### Use Flutter DevTools

```bash
# Start app with observer
flutter run --observe=localhost:8000

# In another terminal
flutter pub global activate devtools
flutter pub global run devtools

# Opens at http://localhost:6100
```

DevTools features:
- Inspector: Inspect widget tree
- Performance: Check frame rates
- Debugger: Set breakpoints
- Network: Inspect HTTP requests
- Logging: View app logs

### Android Studio Debugger

```bash
# Set breakpoint in Android Studio
# Run with debugging
flutter run

# Or attach debugger to running app
flutter attach
```

### Check Logs

```bash
# View system logs
flutter logs

# Filter by tag
flutter logs | grep "farmsense"

# Or in Android Studio
adb logcat
```

### Print Debugging

```dart
// Simple debugging
print('Email: $email');  // Avoid in production
debugPrint('Email: $email');  // Better - respects debug output limits

// Use logger package
import 'package:logger/logger.dart';
final logger = Logger();
logger.i('Login clicked');
logger.e('Error occurred', error: e);
```

### Check State Values

```dart
// In ConsumerWidget
ref.listen(authProvider, (previous, next) {
  debugPrint('Auth state changed: ${next.isAuthenticated}');
});

// Log state changes
@override
Widget build(BuildContext context, WidgetRef ref) {
  final authState = ref.watch(authProvider);
  debugPrint('Building with auth: ${authState.isAuthenticated}');
  
  return /* ... */;
}
```

## 🔍 Testing for Debugging

### Unit Tests

Create `test/models_test.dart`:
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:farmsense_mobile/models/livestock_model.dart';

void main() {
  test('Livestock.fromJson creates instance', () {
    final json = {
      'id': 1,
      'tag_id': 'COW-001',
      'breed': 'Holstein',
    };
    
    final livestock = Livestock.fromJson(json);
    expect(livestock.tagId, 'COW-001');
  });
}
```

Run tests:
```bash
flutter test
```

### Widget Tests

Create `test/screens_test.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:farmsense_mobile/main.dart';

void main() {
  testWidgets('Login screen has email field', (tester) async {
    await tester.pumpWidget(FarmSenseApp());
    
    expect(find.byType(TextField), findsWidgets);
  });
}
```

### Integration Tests

Create `integration_test/app_test.dart`:
```dart
import 'package:integration_test/integration_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:farmsense_mobile/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Login flow', (tester) async {
    app.main();
    await tester.pumpAndSettle();
    
    // Enter email
    await tester.tap(find.byType(TextField).first);
    await tester.enterText(find.byType(TextField).first, 'test@example.com');
    
    // Enter password
    await tester.tap(find.byType(TextField).at(1));
    await tester.enterText(find.byType(TextField).at(1), 'password');
    
    // Click login
    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();
    
    // Verify navigation
    expect(find.text('Welcome back!'), findsOneWidget);
  });
}
```

Run integration tests:
```bash
flutter test integration_test/app_test.dart
```

## 📋 Performance Debugging

### Check Frame Rates

```bash
flutter run --profile  # Better performance metrics
```

In DevTools Performance tab:
- Smooth should be 60fps (120fps on high refresh displays)
- If below 60fps, check:
  - Heavy computations in build()
  - Unnecessary rebuilds (not using watch/read correctly)
  - Large ListViews without lazy loading

### Memory Usage

```bash
# In DevTools Memory tab
# Check for memory leaks
# Watch memory graph during operations
```

### Slow Network Simulation

In DevTools Network tab:
- Throttle network to test on slower connections
- Test app responsiveness during 3G/4G

## ✅ Debugging Checklist

- [ ] Verbose logging enabled (`flutter run -v`)
- [ ] DevTools open and monitoring
- [ ] Breakpoints set at suspicious code
- [ ] HTTP requests visible in logs
- [ ] State changes logged
- [ ] No errors in logcat
- [ ] Frame rate maintained (60fps)
- [ ] Memory usage stable
- [ ] Backend actually running
- [ ] Correct API URL configured
- [ ] Token properly stored and sent
- [ ] CORS configured if needed

## 🆘 Still Stuck?

### Check These Resources

1. **Official Documentation**
   - Flutter Docs: https://flutter.dev/docs
   - Riverpod Docs: https://riverpod.dev
   - GoRouter Docs: https://pub.dev/packages/go_router
   - Dio Docs: https://pub.dev/packages/dio

2. **Search for Error Message**
   - Copy exact error message
   - Search on StackOverflow
   - Check GitHub issues in related packages

3. **Create Minimal Reproduction**
   - Isolate the problem
   - Create simple test case
   - Run without other code

4. **Ask for Help**
   - Include error message
   - Include code snippet
   - Include steps to reproduce
   - Include versions (Flutter, Dart, packages)

---

**Last Updated:** February 2026

For more help:
- See `SETUP_GUIDE.md` for installation issues
- See `CONFIGURATION_GUIDE.md` for configuration issues
- See `API_INTEGRATION.md` for API issues
