import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'theme/app_theme.dart';
import 'routes/app_router.dart';
import 'features/auth/domain/auth_notifier.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: FarmSenseApp()));
}

class FarmSenseApp extends ConsumerStatefulWidget {
  const FarmSenseApp({super.key});

  @override
  ConsumerState<FarmSenseApp> createState() => _FarmSenseAppState();
}

class _FarmSenseAppState extends ConsumerState<FarmSenseApp> {
  late Future<void> _authCheckFuture;

  @override
  void initState() {
    super.initState();
    // Check auth status on app startup
    _authCheckFuture = ref.read(authProvider.notifier).checkAuthStatus();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _authCheckFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          // Show a splash screen while checking auth
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Scaffold(
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/images/app_icon.png',
                      height: 120,
                      width: 120,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'FarmSense',
                      style: Theme.of(context).textTheme.displayMedium,
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        // Auth check complete, now build the app with router
        final router = ref.watch(routerProvider);

        return MaterialApp.router(
          title: 'FarmSense',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme(),
          darkTheme: AppTheme.darkTheme(),
          themeMode: ThemeMode.light,
          routerDelegate: router.routerDelegate,
          routeInformationParser: router.routeInformationParser,
          routeInformationProvider: router.routeInformationProvider,
        );
      },
    );
  }
}
