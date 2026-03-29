import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/register_screen.dart';
import '../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../features/dashboard/presentation/screens/labour_dashboard_screen.dart';
import '../features/livestock/presentation/screens/livestock_list_screen.dart';
import '../features/livestock/presentation/screens/livestock_detail_screen.dart';
import '../features/livestock/presentation/screens/add_livestock_screen.dart';
import '../features/feed/presentation/screens/feed_screen.dart';
import '../features/yield/presentation/screens/yield_screen.dart';
import '../features/drugs/presentation/screens/drug_screen.dart';
import '../features/insights/presentation/screens/insights_screen.dart';
import '../features/farm_management/presentation/screens/manage_labourers_screen.dart';
import '../features/farm_management/presentation/screens/join_farm_screen.dart';
import '../features/auth/domain/auth_notifier.dart';
import '../shared/widgets/placeholder_screen.dart';
import '../features/voice_demo/presentation/screens/voice_demo_screen.dart';
import '../features/profile/presentation/screens/profile_screen.dart';
import '../features/insights/presentation/screens/amu_insights_screen.dart';
import '../features/insights/presentation/screens/feed_insights_screen.dart';
import '../features/insights/presentation/screens/feed_insights_screen.dart';
import '../features/drugs/presentation/screens/amu_monitoring_screen.dart';
import '../features/insights/presentation/screens/yield_insights_screen.dart';
import '../features/feed/presentation/screens/feeds_list_screen.dart';
import '../features/feed/presentation/screens/feed_form_screen.dart';
import '../features/insights/presentation/screens/yield_insights_screen.dart';
import '../features/drugs/presentation/screens/drugs_list_screen.dart';
import '../features/drugs/presentation/screens/drug_form_screen.dart';
import '../features/health/presentation/screens/health_records_screen.dart';
import '../features/auth/presentation/screens/forgot_password_screen.dart';
import '../features/auth/presentation/screens/reset_password_screen.dart';

/// Route paths
class RoutePaths {
  static const String login = '/login';
  static const String register = '/register';
  static const String dashboard = '/dashboard';
  static const String labourDashboard = '/labour-dashboard';
  static const String livestock = '/livestock';
  static const String livestockDetail = '/livestock/:id';
  static const String addLivestock = '/livestock/add';
  static const String editLivestock = '/livestock/edit/:id';
  static const String feed = '/feed';
  static const String yield = '/yield';
  static const String drugs = '/drugs';
  static const String addDrug = '/add-drug-item';
  static const String insights = '/insights';
  static const String manageLabourers = '/manage-labourers';
  static const String joinFarm = '/join-farm';
  
  // New Drawer Routes
  static const String healthRecords = '/health-records';
  static const String amuMonitoring = '/amu-monitoring';
  static const String feeds = '/feeds-catalog'; // distinct from /feed (management)
  static const String addFeed = '/add-feed-item'; // Completely distinct path
  static const String amuInsights = '/insights/amu';
  static const String feedInsights = '/insights/feed';
  static const String yieldInsights = '/insights/yield';
  static const String voiceDemo = '/voice-demo';
  static const String profile = '/profile'; // Using existing logic but explicit route useful
  
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';

  static const String splash = '/splash';
}

/// Router provider
/// Router provider
final routerProvider = Provider<GoRouter>((ref) {
  // Use a ValueNotifier to notify GoRouter of auth changes
  final authNotifier = ValueNotifier(ref.read(authProvider));

  // Update the notifier when auth state changes
  ref.listen<AuthState>(
    authProvider,
    (_, next) {
      authNotifier.value = next;
    },
  );

  return GoRouter(
    initialLocation: RoutePaths.login,
    refreshListenable: authNotifier,
    debugLogDiagnostics: true, // Enable Router logs
    redirect: (context, state) {
      // Read the *current* state (triggering this callback via refreshListenable)
      final authState = ref.read(authProvider);
      final isAuthenticated = authState.isAuthenticated;
      final isLoggingIn = state.matchedLocation == RoutePaths.login;
      final isRegistering = state.matchedLocation == RoutePaths.register;
      final isForgot = state.matchedLocation == RoutePaths.forgotPassword;
      final isReset = state.matchedLocation == RoutePaths.resetPassword;
      final user = ref.read(authProvider).user;
      print('Redirect Check: Auth=${authState.isAuthenticated}, Loc=${state.uri.path}, OwnedFarm=${user?.ownedFarm}, Labourer=${user?.labourerProfile}, Status=${user?.status}');

      if (!isAuthenticated && !isLoggingIn && !isRegistering && !isForgot && !isReset) {
        return RoutePaths.login;
      }

      if (isAuthenticated) {
        // If logged in and trying to access auth pages, redirect to dashboard
        if (isLoggingIn || isRegistering) {
          print('Redirecting logged in user. OwnedFarm: ${authState.user?.ownedFarm}, LabourerProfile: ${authState.user?.labourerProfile}');
          
          return RoutePaths.dashboard;
        }
      }

      return null;
    },
    routes: [
      // Auth routes
      GoRoute(
        path: RoutePaths.login,
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: RoutePaths.register,
        name: 'register',
        builder: (context, state) {
          final role = state.extra is String ? state.extra as String : null;
          return RegisterScreen(userRole: role);
        },
      ),
      GoRoute(
        path: RoutePaths.forgotPassword,
        name: 'forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: RoutePaths.resetPassword,
        name: 'reset-password',
        builder: (context, state) {
          final email = state.uri.queryParameters['email'];
          return ResetPasswordScreen(email: email);
        },
      ),

      // Dashboard routes
      GoRoute(
        path: RoutePaths.dashboard,
        name: 'dashboard',
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: RoutePaths.labourDashboard,
        name: 'labour-dashboard',
        builder: (context, state) => const LabourDashboardScreen(),
      ),

      // Livestock routes
      GoRoute(
        path: RoutePaths.livestock,
        name: 'livestock',
        builder: (context, state) => const LivestockListScreen(),
      ),
      GoRoute(
        path: RoutePaths.addLivestock,
        name: 'add-livestock',
        builder: (context, state) => const AddLivestockScreen(),
      ),
      GoRoute(
        path: RoutePaths.livestockDetail,
        name: 'livestock-detail',
        builder: (context, state) {
          final id = state.pathParameters['id'];
          return LivestockDetailScreen(livestockId: int.parse(id!));
        },
      ),
      GoRoute(
        path: RoutePaths.editLivestock,
        name: 'edit-livestock',
        builder: (context, state) {
          final id = state.pathParameters['id'];
          return AddLivestockScreen(livestockId: int.parse(id!));
        },
      ),

      // Feed route
      GoRoute(
        path: RoutePaths.feed,
        name: 'feed',
        builder: (context, state) => const FeedScreen(),
      ),

      // Yield route
      GoRoute(
        path: RoutePaths.yield,
        name: 'yield',
        builder: (context, state) => const YieldScreen(),
      ),

      // Drug route
      GoRoute(
        path: RoutePaths.drugs,
        name: 'drugs',
        builder: (context, state) => const DrugsListScreen(),
      ),
      GoRoute(
        path: RoutePaths.addDrug,
        name: 'add-drug',
        builder: (context, state) => const DrugFormScreen(),
      ),

      // Insights route
      GoRoute(
        path: RoutePaths.insights,
        name: 'insights',
        builder: (context, state) => const InsightsScreen(),
      ),

      // Farm Management routes
      GoRoute(
        path: RoutePaths.manageLabourers,
        name: 'manage-labourers',
        builder: (context, state) => const ManageLabourersScreen(),
      ),
      GoRoute(
        path: RoutePaths.joinFarm,
        name: 'join-farm',
        builder: (context, state) => const JoinFarmScreen(),
      ),

      // New Drawer Feature Routes (Placeholders for now)
      GoRoute(
        path: RoutePaths.healthRecords,
        name: 'health-records',
        builder: (context, state) => const HealthRecordsScreen(),
      ),
      GoRoute(
        path: RoutePaths.amuMonitoring,
        name: 'amu-monitoring',
        builder: (context, state) => const AMUMonitoringScreen(),
      ),
      GoRoute(
        path: RoutePaths.feeds, // Catalog
        name: 'feeds-catalog', 
        builder: (context, state) => const FeedsListScreen(),
      ),
      GoRoute(
        path: RoutePaths.addFeed,
        name: 'add-feed',
        builder: (context, state) => const FeedFormScreen(),
      ),
      GoRoute(
        path: RoutePaths.amuInsights,
        name: 'amu-insights',
        builder: (context, state) => const AMUInsightsScreen(),
      ),
      GoRoute(
        path: RoutePaths.feedInsights,
        name: 'feed-insights',
        builder: (context, state) => const FeedInsightsScreen(),
      ),
      GoRoute(
        path: RoutePaths.yieldInsights,
        name: 'yield-insights',
        builder: (context, state) => const YieldInsightsScreen(),
      ),
      GoRoute(
        path: RoutePaths.voiceDemo,
        name: 'voice-demo',
        builder: (context, state) => const VoiceDemoScreen(),
      ),
      GoRoute(
        path: RoutePaths.profile,
        name: 'profile',
        builder: (context, state) => const ProfileScreen(),
      ),
    ],
  );
});
