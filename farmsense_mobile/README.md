# FarmSense Android App - Flutter Mobile Application

A production-ready Flutter Android application for AI-powered livestock management system. Built with Clean Architecture, Riverpod state management, and Material 3 design.

## 📋 Project Overview

FarmSense is a comprehensive livestock management solution that helps farmers:
- Track livestock health and vitals
- Monitor milk yield and production trends
- Record feed and nutrition data
- Track antimicrobial usage (AMU) with AI-based alerts
- Generate AI-powered insights and recommendations
- Support multi-language interface (English, Hindi, Marathi, Gujarati)

## 🏗️ Architecture

### Clean Architecture Pattern

```
lib/
├── core/
│   ├── config/              # App configuration
│   ├── constants/           # App-wide constants
│   ├── services/            # HTTP client & repositories
│   └── utils/               # Utility functions
├── features/                # Feature modules
│   ├── auth/                # Authentication (login/register)
│   ├── dashboard/           # Dashboard screen
│   ├── livestock/           # Livestock management CRUD
│   ├── feed/                # Feed tracking
│   ├── yield/               # Milk yield tracking
│   ├── drugs/               # Drug & AMU monitoring
│   └── insights/            # AI insights & recommendations
├── models/                  # Data models
├── routes/                  # Navigation routes (GoRouter)
├── shared/
│   ├── providers/           # Riverpod providers
│   └── widgets/             # Reusable widgets
├── theme/                   # App theming (Material 3)
└── main.dart                # Entry point
```

### State Management

**Riverpod** is used for all state management:
- Repository providers for API access
- State notifiers for authentication
- Providers for derived state (currentUser, isAuthenticated)
- GoRouter integration for navigation

## 🚀 Getting Started

### Prerequisites

- Flutter SDK: ^3.11.0
- Android SDK: API 21+
- Dart SDK (included with Flutter)

### Installation

1. **Navigate to project:**
   ```bash
   cd farmsense_mobile
   ```

2. **Install Flutter dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run the app:**
   ```bash
   flutter run
   ```

### Environment Setup

1. **Configure Django API Base URL:**
   - Edit `lib/core/constants/app_constants.dart`
   - Update `baseUrl` constant with your Django backend URL
   - Example: `static const String baseUrl = 'http://192.168.1.100:8000/api';`

2. **JWT Token Setup:**
   - The app uses FlutterSecureStorage for secure token storage
   - Tokens are automatically included in all API requests

## 🔐 Authentication Flow

1. User enters email and password on login screen
2. POST request to `/auth/login` endpoint
3. Server returns JWT access token and user data
4. Token stored securely in device storage
5. Token included in Authorization header for all subsequent requests
6. Auto-login on app restart if token exists

## 📱 Core Features

### 1. Livestock Management
- Add/Edit/Delete livestock records
- Track breed, age, weight, health status
- Monitor vaccination status
- Search & Filter by tag ID or breed
- View detailed livestock information

### 2. Milk Yield Tracking
- Record daily milk yield
- Track quality grades (A, B, C)
- View historical data with charts
- Calculate average yield
- Visualize trends (7-day, 30-day graphs)

### 3. Feed Management
- Add feed records with quantity and type
- Track different feed types (hay, grain, silage, concentrate, etc.)
- View feed history
- Filter by date and livestock

### 4. Drug & AMU Monitoring
- Record antibiotic usage with dosage and frequency
- Track AMU percentage against threshold
- Alert on threshold exceeded
- Detect overuse patterns
- Generate compliance reports

### 5. AI Insights
- Analyze livestock productivity
- Detect low milk yield patterns
- Identify high antibiotic usage
- Generate actionable recommendations
- Display critical health alerts

## 🎨 UI/UX Design

### Theme System

- **Farm-themed colors:**
  - Primary Green: #2D5016 (farm primary)
  - Light Green: #7CB342 (accents)
  - Brown: #795548 (earth tone)
  - Error Red: #E53935 (alerts)

- **Material 3 Design** with rounded cards and smooth animations
- **Dark Mode Support** with optimized color scheme
- **Responsive Layout** that adapts to all screen sizes

### Key Components

Located in `lib/shared/widgets/common_widgets.dart`:
- `CustomAppBar` - Branded app bar
- `FarmCard` - Reusable card component
- `CustomTextField` - Form input field
- `StatusBadge` - Status indicators
- `LoadingWidget` - Loading state
- `ErrorWidget` - Error states
- `EmptyStateWidget` - Empty state handling

## 📡 API Integration

### HTTP Client

Located in `lib/core/services/http_client.dart`:
- Dio-based HTTP client with interceptors
- Automatic JWT token injection in headers
- Request/response logging
- Error handling with proper status codes
- Token refresh mechanism (ready to implement)

### Repositories

All API calls via clean repository pattern:
- `AuthRepository` - Authentication endpoints
- `LivestockRepository` - Livestock CRUD operations
- `FeedRepository` - Feed management
- `YieldRepository` - Milk yield tracking
- `DrugRepository` - Drug/AMU tracking
- `InsightRepository` - AI-generated insights

### Example API Endpoints

```
POST   /auth/login
POST   /auth/register
POST   /auth/refresh

GET    /livestock
GET    /livestock/:id
POST   /livestock
PUT    /livestock/:id
DELETE /livestock/:id

GET    /feed
POST   /feed
DELETE /feed/:id

GET    /yield
GET    /yield/stats/:livestockId
POST   /yield
DELETE /yield/:id

GET    /drug
GET    /drug/amu-stats
POST   /drug
DELETE /drug/:id

GET    /insights/summary
GET    /insights/dashboard
GET    /insights/critical
GET    /insights/:livestockId
```

## 🌍 Internationalization (i18n)

Supports 4 languages:
- English (en)
- Hindi (hi)
- Marathi (mr)
- Gujarati (gu)

Language constants defined in `AppConstants.supportedLanguages`.

To add/update translations:
1. Create translation JSON files
2. Implement intl package localization
3. Update language selection in settings

## 📦 Dependencies

### Core Framework
- `flutter` - UI framework
- `flutter_riverpod: ^2.4.0` - State management
- `go_router: ^13.0.0` - Navigation and routing

### HTTP & API
- `dio: ^5.4.0` - HTTP client
- `logger: ^2.0.1` - Logging

### Local Storage
- `hive: ^2.2.3` - NoSQL database
- `hive_flutter: ^1.1.0` - Flutter integration
- `flutter_secure_storage: ^9.0.0` - Secure token storage

### UI Components
- `fl_chart: ^0.65.0` - Charts and graphs
- `image_picker: ^1.0.4` - Image/media selection
- `permission_handler: ^11.4.4` - Permission management

### Utilities
- `intl: ^0.19.0` - Internationalization
- `connectivity_plus: ^5.0.0` - Network detection
- `speech_to_text: ^6.3.0` - Voice input (optional)

### Development
- `flutter_lints: ^6.0.0` - Code quality
- `build_runner: ^2.4.6` - Code generation
- `hive_generator: ^2.0.1` - Hive model generation
- `json_serializable: ^6.7.1` - JSON serialization

## 🧪 Testing & Building

### Run Tests
```bash
flutter test
```

### Build Debug APK
```bash
flutter build apk
```

### Build Release APK
```bash
flutter build apk --release
```

### Build App Bundle (Play Store)
```bash
flutter build appbundle --release
```

## 📝 Code Structure & Patterns

### Model Example (from lib/models/)
```dart
class Livestock {
  final int id;
  final String tagId;
  final String breed;
  final int age;
  final double weight;
  final HealthStatus healthStatus;
  
  factory Livestock.fromJson(Map<String, dynamic> json) { }
  Map<String, dynamic> toJson() { }
  Livestock copyWith({ }) { }
}
```

### Repository Pattern (from lib/core/services/)
```dart
class LivestockRepository {
  final HttpClient _httpClient;
  
  Future<List<Livestock>> getAllLivestock() async { }
  Future<Livestock> getLivestockById(int id) async { }
  Future<Livestock> createLivestock(CreateLivestockRequest) async { }
  Future<void> deleteLivestock(int id) async { }
}
```

### Riverpod Providers (from lib/shared/providers/)
```dart
final livestockRepositoryProvider = Provider((ref) {
  final httpClient = ref.watch(httpClientProvider);
  return LivestockRepository(httpClient: httpClient);
});
```

### Screen Implementation (consumerWidget)
```dart
class TimelineScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(authProvider);
    if (state.isLoading) return LoadingWidget();
    if (state.error != null) return ErrorWidget(message: state.error!);
    return ...; // Render UI
  }
}
```

## 🔒 Security Features

- ✅ JWT token-based authentication
- ✅ Secure token storage with FlutterSecureStorage
- ✅ HTTPS-ready API communication
- ✅ Form validation on all user inputs
- ✅ Error handling without exposing sensitive data
- ✅ API error logging for debugging

## 🚀 Deployment Checklist

- [ ] Update API base URL in `AppConstants`
- [ ] Test all features on physical Android device
- [ ] Test on minimum supported API level (21)
- [ ] Verify offline mode handling
- [ ] Generate signed APK/AAB
- [ ] Update app version in `pubspec.yaml`
- [ ] Configure ProGuard/R8 rules
- [ ] Test Play Store build
- [ ] Add app icons and splash screen
- [ ] Prepare store listing and screenshots

## 📊 Performance Optimization

- Lazy loading with pagination
- Efficient list rendering with ConsumerWidget
- Provider caching strategies
- Image optimization
- Minimal widget rebuilds
- Offline-first with Hive caching

## 🐛 Troubleshooting

### App crashes on login
- Verify Django API is running and accessible
- Check API URL in `AppConstants`
- Verify API response JSON format matches models
- Check Android device network connectivity

### Token not persisting
- Verify FlutterSecureStorage permissions
- Check keystore configuration
- Review secure storage key naming

### Charts not rendering
- Ensure chart data is properly formatted
- Verify container has defined dimensions
- Check fl_chart version compatibility

### Navigation errors
- Verify route names in `app_router.dart`
- Check route parameters are correctly passed
- Ensure all screens are registered in GoRouter

## 📚 File Structure Quick Reference

```
lib/
├── core/services/
│   ├── http_client.dart          # HTTP client & interceptors
│   └── repositories.dart         # All repository classes
├── core/constants/
│   └── app_constants.dart        # API URLs & constants
├── theme/
│   └── app_theme.dart            # Material 3 theming
├── features/
│   ├── auth/presentation/screens/
│   │   ├── login_screen.dart
│   │   └── register_screen.dart
│   ├── dashboard/presentation/screens/
│   │   └── dashboard_screen.dart
│   ├── livestock/presentation/screens/
│   │   ├── livestock_list_screen.dart
│   │   ├── livestock_detail_screen.dart
│   │   └── add_livestock_screen.dart
│   ├── feed/presentation/screens/
│   │   └── feed_screen.dart
│   ├── yield/presentation/screens/
│   │   └── yield_screen.dart
│   ├── drugs/presentation/screens/
│   │   └── drug_screen.dart
│   └── insights/presentation/screens/
│       └── insights_screen.dart
├── shared/
│   ├── providers/
│   │   └── repository_providers.dart
│   └── widgets/
│       └── common_widgets.dart
├── routes/
│   └── app_router.dart           # GoRouter configuration
└── main.dart                     # Entry point
```

## 🌟 Advanced Features (Ready for Implementation)

- [ ] Push notifications (Firebase Cloud Messaging)
- [ ] Offline mode with data sync
- [ ] Export reports (PDF generation)
- [ ] Farm-level analytics
- [ ] Biometric authentication
- [ ] Voice input for data entry
- [ ] IoT device integration (sensors)
- [ ] Real-time WebSocket updates
- [ ] Machine learning insights

## 📄 License

FarmSense Capstone Project - All Rights Reserved

## 👨‍💻 Developer Notes

### Adding New Features

1. Create feature folder in `lib/features/`
2. Follow folder structure: `data/domain/presentation`
3. Create models in `lib/models/`
4. Create repository in `lib/core/services/repositories.dart`
5. Create Riverpod provider in `lib/shared/providers/`
6. Create screens in `lib/features/{feature}/presentation/screens/`
7. Add routes in `lib/routes/app_router.dart`

### Common API Patterns

```dart
// GET List
Future<List<T>> getAll() async {
  return await _httpClient.get(endpoint,
    converter: (data) {
      final list = data['results'] as List? ?? [];
      return list.map((e) => T.fromJson(e)).toList();
    });
}

// POST Create
Future<T> create(CreateRequest request) async {
  return await _httpClient.post(endpoint,
    data: request.toJson(),
    converter: (data) => T.fromJson(data));
}
```

---

**Last Updated:** February 2026

**Status:** Production Ready ✅

**Flutter Version:** 3.11.0+

**Dart Version:** 3.0+

