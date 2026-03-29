# FarmSense - Configuration Guide

This guide explains how to configure the FarmSense Flutter app for different environments and backends.

## 🔧 Environment Configuration

### Production Build
```bash
flutter build apk --release
flutter build appbundle --release  # For Google Play
```

### Development Build
```bash
flutter run
flutter run -d emulator  # Specific emulator
flutter run -d chrome    # Web preview (limited support)
```

## 🌐 API Endpoint Configuration

### 1. Update Backend URL

Edit `lib/core/constants/app_constants.dart`:

```dart
// Change this line:
static const String baseUrl = 'http://192.168.1.100:8000/api';
// To your actual backend URL:
// Development: http://192.168.1.100:8000/api
// Production: https://api.farmsense.com/api
```

### 2. Environment Variables Setup

Create `.env` file in project root (optional):

```env
API_BASE_URL=http://your-backend.com/api
API_TIMEOUT=30
DEBUG_MODE=true
LOG_LEVEL=debug
```

To implement env support, add `flutter_dotenv` to `pubspec.yaml`:

```yaml
dependencies:
  flutter_dotenv: ^5.1.0
```

Update `lib/main.dart`:

```dart
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  await dotenv.load();
  runApp(
    ProviderScope(
      child: FarmSenseApp(),
    ),
  );
}
```

Update `AppConstants.baseUrl`:

```dart
static const String baseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://192.168.1.100:8000/api',
);
```

## 📱 Device Network Configuration

### Android Emulator to Local Backend

If running Django backend on `localhost:8000`:

```dart
// Use this IP for Android emulator
static const String baseUrl = 'http://10.0.2.2:8000/api';
```

### Physical Android Device to Local Backend

1. Get your machine's local IP:
   - Windows: `ipconfig` → Look for IPv4 Address (e.g., 192.168.x.x)
   - Mac/Linux: `ifconfig` → Look for inet (e.g., 192.168.x.x)

2. Update config:
```dart
static const String baseUrl = 'http://192.168.x.x:8000/api';
```

3. Ensure both device and backend are on same WiFi network

### Production Server

```dart
static const String baseUrl = 'https://api.farmsense.io/api';
```

## 🔒 Security Configuration

### CORS Setup (Django Backend)

```python
# settings.py
INSTALLED_APPS = [
    ...
    'corsheaders',
]

MIDDLEWARE = [
    'corsheaders.middleware.CorsMiddleware',
    'django.middleware.common.CommonMiddleware',
    ...
]

CORS_ALLOWED_ORIGINS = [
    'http://localhost:8000',
    'http://10.0.2.2:8000',
    'http://192.168.1.100:8000',
    'https://api.farmsense.io',
]
```

### SSL Certificate Verification

For development with self-signed certificates:

```dart
// In http_client.dart - NOT RECOMMENDED for production
dio.httpClientAdapter = HttpClientAdapter()
  ..onHttpClientCreate = (HttpClient client) {
    client.badCertificateCallback = (X509Certificate cert, String host, int port) => true;
    return client;
  };
```

⚠️ **WARNING:** Only use above in development. For production, use proper SSL certificates.

## 🗝️ JWT Token Configuration

### Token Storage

The app uses `flutter_secure_storage` to securely store JWT tokens locally.

Current tokens stored:
- `access_token` - Used for API requests
- `refresh_token` - Used to get new access token

### Token Refresh Strategy

The HTTP client automatically:
1. Injects Bearer token in Authorization header
2. On 401 response, attempts to refresh token
3. Retries original request with new token
4. On refresh failure, redirects to login

### Manual Token Management

```dart
// Get stored token
final token = await _httpClient.getToken();

// Set new token (auto-called after login)
await _httpClient.setToken('new_access_token');

// Check if token exists
final hasToken = await _httpClient.hasToken();

// Clear tokens (logout)
await _httpClient.clearToken();
```

## 📊 API Response Handling

### Error Response Structure

All errors follow this format:

```json
{
  "status": "error",
  "message": "Error description",
  "error_code": "ERROR_CODE",
  "details": {}
}
```

### Custom Error Handling

In `lib/core/services/http_client.dart`, the Dio interceptor handles:

```dart
void _onError(DioException e, ErrorInterceptorHandler handler) {
  if (e.response?.statusCode == 401) {
    // Handle unauthorized - refresh token
  } else if (e.response?.statusCode == 429) {
    // Handle rate limiting
  }
  // ... other status codes
}
```

## 🧪 Testing Configuration

### Mock API Testing

To test without backend, modify `lib/core/services/http_client.dart`:

```dart
// Add at top of class
bool useMockData = true;

// In get() method, add before real request:
if (useMockData && path.contains('/livestock')) {
  return Future.delayed(Duration(milliseconds: 500), () => mockData);
}
```

### Integration Testing Setup

Create `test/integration_test/api_test.dart`:

```dart
import 'package:integration_test/integration_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:farmsense_mobile/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Login flow test', (WidgetTester tester) async {
    app.main();
    await tester.pumpAndSettle();
    
    // Test login
    await tester.enterText(find.byType(TextField).first, 'test@example.com');
    await tester.enterText(find.byType(TextField).last, 'password123');
    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();
    
    // Verify dashboard appears
    expect(find.text('Welcome back!'), findsOneWidget);
  });
}
```

Run tests:
```bash
flutter test integration_test/api_test.dart
```

## 🐛 Debugging Configuration

### Enable Detailed Logging

Update `lib/core/services/http_client.dart`:

```dart
// In Dio initialization
dio.interceptors.add(LoggingInterceptor(
  requestHeader: true,
  requestBody: true,
  responseHeader: true,
  responseBody: true,
  compact: false,
));
```

### Enable Flutter Dev Tools

```bash
flutter pub global activate devtools
flutter pub global run devtools
```

Then run app with DevTools:
```bash
flutter run --observe=localhost:8000
```

### Check Network Requests

Use CharlesProxy or Fiddler to inspect network traffic:

1. Configure proxy in Android settings
2. Install certificate in Settings → Security → Install certificate
3. Review all API requests/responses

## 🚀 Build Configuration

### Build Variants

Create `android/app/build.gradle`:

```gradle
flavorDimensions "default"

productFlavors {
    dev {
        dimension "default"
        applicationIdSuffix ".dev"
        versionNameSuffix "-dev"
    }
    prod {
        dimension "default"
    }
}
```

Build specific flavor:
```bash
flutter build apk --flavor dev -t lib/main_dev.dart
flutter build apk --flavor prod -t lib/main_prod.dart
```

### Release Configuration

For Google Play release:

```bash
# Generate keystore
keytool -genkey -v -keystore ~/farmsense-release-key.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias farmsense-key

# Build signed release
flutter build appbundle --release
```

## 📋 Configuration Checklist

**Development:**
- [ ] Backend running locally on port 8000
- [ ] CORS configured to allow localhost
- [ ] baseUrl set to development server IP
- [ ] Enable console logging
- [ ] Use HTTP (not HTTPS)

**Staging:**
- [ ] Backend deployed to staging server
- [ ] CORS configured for staging domain
- [ ] baseUrl set to staging URL
- [ ] HTTPS with valid certificate
- [ ] Logging enabled but limited
- [ ] Rate limiting configured

**Production:**
- [ ] Backend deployed to production
- [ ] CORS restrictive (only specific origins)
- [ ] baseUrl set to production URL
- [ ] HTTPS with valid certificate
- [ ] Logging minimal (errors only)
- [ ] Rate limiting enforced
- [ ] Token refresh configured
- [ ] Error tracking (Sentry, Crashlytics)

## 🔄 Hot Reload Configuration

For faster development iteration:

```bash
# Run with hot reload enabled
flutter run --hot

# Run with additional debugging
flutter run --debug --verbose

# Run on specific emulator
flutter run -d emulator-5554
```

## 📱 Device-Specific Configuration

### iOS Configuration

Update `ios/Runner/Info.plist`:

```xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsArbitraryLoads</key>
    <true/>
    <key>NSExceptionDomains</key>
    <dict>
        <key>192.168.1.100</key>
        <dict>
            <key>NSIncludesSubdomains</key>
            <true/>
            <key>NSTemporaryExceptionAllowsInsecureHTTPLoads</key>
            <true/>
        </dict>
    </dict>
</dict>
```

### Android Configuration

Update `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
```

## ⚙️ Advanced Configuration

### Proxy Configuration

For corporate network with proxy:

```dart
// In http_client.dart
dio.httpClientAdapter = HttpClientAdapter()
  ..onHttpClientCreate = (HttpClient client) {
    client.findProxy = (uri) {
      return "PROXY your-proxy.com:port";
    };
    return client;
  };
```

### Request Timeout Customization

```dart
// In app_constants.dart
static const Duration connectTimeout = Duration(seconds: 30);
static const Duration receiveTimeout = Duration(seconds: 30);
static const Duration sendTimeout = Duration(seconds: 30);
```

## 🆘 Troubleshooting

### Connection Refused
```
Error: Connection refused
Solution: Verify backend is running and IP/port are correct
```

### CORS Error
```
Error: CORS policy error
Solution: Configure CORS in Django settings to allow app origin
```

### SSL Certificate Error
```
Error: CERTIFICATE_VERIFY_FAILED
Solution: For dev, use HTTP or add certificate exception (dev only!)
```

### Token Expired
```
Error: 401 Unauthorized
Solution: App automatically refreshes token; if fails, user returns to login
```

### Timeout Error
```
Error: Connect timeout
Solution: Increase timeout constants or check backend performance
```

---

**Last Updated:** February 2026

For Django backend setup, see `API_INTEGRATION.md`

For app setup, see `SETUP_GUIDE.md`
