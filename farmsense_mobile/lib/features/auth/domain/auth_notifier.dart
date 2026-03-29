import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart'; // Add this import for DioException
import '../../../models/user_model.dart';
import '../../../models/farm_model.dart'; // Added
import '../../../models/labourer_model.dart'; // Added
import '../../../core/services/repositories.dart';
import '../../../shared/providers/repository_providers.dart';

/// Authentication state
class AuthState {
  final User? user;
  final String? accessToken;
  final bool isLoading;
  final String? error;
  final Map<String, dynamic>? fieldErrors;
  final bool isAuthenticated;

  AuthState({
    this.user,
    this.accessToken,
    this.isLoading = false,
    this.error,
    this.fieldErrors, // Structured field errors
    this.isAuthenticated = false,
  });

  /// Get error for specific field
  String? getFieldError(String field) {
    if (fieldErrors == null) return null;
    final error = fieldErrors![field];
    if (error is List) return error.join(', ');
    return error?.toString();
  }

  AuthState copyWith({
    User? user,
    String? accessToken,
    bool? isLoading,
    String? error,
    Map<String, dynamic>? fieldErrors,
    bool? isAuthenticated,
  }) {
    return AuthState(
      user: user ?? this.user,
      accessToken: accessToken ?? this.accessToken,
      isLoading: isLoading ?? this.isLoading,
      error: error, // General error
      fieldErrors: fieldErrors, // Replace field errors if provided
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
    );
  }
}

/// Authentication State Notifier
class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _authRepository;
  final FarmRepository _farmRepository;
  final LabourerRepository _labourerRepository;

  AuthNotifier(this._authRepository, this._farmRepository, this._labourerRepository) : super(AuthState());

  /// Login user
  /// Login user
  Future<void> login(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _authRepository.login(
        email: email,
        password: password,
      );

      // Save tokens to secure storage
      await _authRepository.saveTokens(
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
      );
      
      // Fetch user profile
      final user = await _authRepository.getCurrentUser();

      state = AuthState(
        user: user,
        accessToken: response.accessToken,
        isLoading: false,
        isAuthenticated: true,
      );
    } catch (e) {
      String errorMessage = 'Login failed';
      Map<String, dynamic>? fieldErrors;
      
      if (e is DioException) {
         if (e.response?.data is Map<String, dynamic>) {
            final data = e.response!.data as Map<String, dynamic>;
            if (data.containsKey('detail')) {
               errorMessage = data['detail'];
            } else {
               // It's likely field errors
               fieldErrors = data;
               errorMessage = 'Please check the fields below';
            }
         } else {
            errorMessage = e.message ?? 'Unknown error';
         }
      } else {
        errorMessage = e.toString();
      }
      state = state.copyWith(isLoading: false, error: errorMessage, fieldErrors: fieldErrors);
      rethrow;
    }
  }

  /// Register user
  /// Register user
  /// Register user
  Future<void> register({
    required String username,
    required String email,
    required String password,
    String? phoneNumber,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _authRepository.register(
        username: username,
        email: email,
        password: password,
        phoneNumber: phoneNumber,
      );
      
      // Automatically login after registration to get tokens
      await login(email, password);
      
    } catch (e) {
      _handleError(e, 'Registration failed');
    }
  }

  /// Register Farm Owner (create user -> login -> create farm)
  Future<void> registerFarmOwner({
    required String username,
    required String email,
    required String password,
    required String farmName,
    required String farmLocation,
    String? phoneNumber,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      // 1. Register User
      await _authRepository.register(
        username: username,
        email: email,
        password: password,
        phoneNumber: phoneNumber,
      );

      // 2. Login to get token
      final authResponse = await _authRepository.login(
        email: email,
        password: password,
      );
      // Save tokens
      await _authRepository.saveTokens(
        accessToken: authResponse.accessToken,
        refreshToken: authResponse.refreshToken,
      );

      // 3. Create Farm
      // Note: We need to set the token on httpClient in repository implies it reads from storage or we set it manually.
      // The login method in AuthNotifier sets calls saveTokens which sets it on httpClient in AuthRepo,
      // but FarmRepo has its own HttpClient instance? No, they share the same HttpClient instance 
      // via the provider (singleton-ish).
      
      await _farmRepository.createMyFarm(
        CreateFarmRequest(name: farmName, location: farmLocation),
      );

      // 4. Refresh User Profile to get 'owned_farm' field populated
      final user = await _authRepository.getCurrentUser();
      
      state = AuthState(
        user: user,
        accessToken: authResponse.accessToken,
        isLoading: false,
        isAuthenticated: true,
      );

    } catch (e) {
      _handleError(e, 'Farm Owner Registration failed');
    }
  }

  /// Register Labourer (create user -> login -> create labourer profile)
  Future<void> registerLabourer({
    required String username,
    required String email,
    required String password,
    String? phoneNumber,
    List<String> skills = const [],
    int? yearsExperience,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      // 1. Register
      await _authRepository.register(
        username: username,
        email: email,
        password: password,
        phoneNumber: phoneNumber,
      );

      // 2. Login
      final authResponse = await _authRepository.login(
        email: email,
        password: password,
      );
       await _authRepository.saveTokens(
        accessToken: authResponse.accessToken,
        refreshToken: authResponse.refreshToken,
      );

      // 3. Create Labourer Profile
      await _labourerRepository.createLabourerProfile(
        CreateLabourerRequest(skills: skills, yearsExperience: yearsExperience),
      );

      // 4. Refresh User Profile
      final user = await _authRepository.getCurrentUser();

      state = AuthState(
        user: user,
        accessToken: authResponse.accessToken,
        isLoading: false,
        isAuthenticated: true,
      );

    } catch (e) {
      _handleError(e, 'Labourer Registration failed');
    }
  }

  void _handleError(Object e, String defaultMessage) {
       String errorMessage = defaultMessage;
      Map<String, dynamic>? fieldErrors;
      
      if (e is DioException) {
         if (e.response?.data != null) {
            if (e.response?.data is Map<String, dynamic>) {
               final data = e.response!.data as Map<String, dynamic>;
               if (data.containsKey('detail')) {
                  errorMessage = data['detail'];
               } else {
                  fieldErrors = data;
                  errorMessage = 'Please check the fields below';
               }
            } else {
               errorMessage = '${e.response?.data}';
            }
         } else {
            errorMessage = e.message ?? 'Unknown error';
         }
      } else {
        errorMessage = e.toString();
      }
      state = state.copyWith(isLoading: false, error: errorMessage, fieldErrors: fieldErrors);
      // rethrow; // Don't rethrow, strictly handle state
  }

  /// Logout user
  Future<void> logout() async {
    state = state.copyWith(isLoading: true);
    try {
      await _authRepository.logout();
      state = AuthState();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  /// Check if user is already logged in
  Future<void> checkAuthStatus() async {
    try {
      // Check if we have stored tokens in secure storage
      final accessToken = await _authRepository.getToken();
      // We don't strictly need refresh token to start, but good to check
      
      if (accessToken != null && accessToken.isNotEmpty) {
        final token = accessToken;
        
        // Validate token and get user details
        try {
          // Add a short timeout for the initial check to prevent hanging
          // If backend is sleeping/down, we want to fail fast and let user see login screen
          final user = await _authRepository
              .getCurrentUser()
              .timeout(const Duration(seconds: 5));
          
          state = state.copyWith(
            accessToken: token, 
            isAuthenticated: true,
            user: user,
          );
        } catch (e) {
          // If fetching user fails (likely 401 that couldn't be refreshed) OR TIMEOUT,
          // logout to clear potentially bad state and let user login again
          print('Auth check failed or timed out: $e');
          await logout();
        }
      }
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  /// Request password reset
  Future<void> resetPassword(String email) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _authRepository.resetPassword(email);
      state = state.copyWith(isLoading: false);
    } catch (e) {
      _handleError(e, 'Reset request failed');
      rethrow;
    }
  }

  /// Confirm password reset
  Future<void> resetPasswordConfirm({
    required String uid,
    required String token,
    required String newPassword,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _authRepository.resetPasswordConfirm(
        uid: uid,
        token: token,
        newPassword: newPassword,
      );
      state = state.copyWith(isLoading: false);
    } catch (e) {
      _handleError(e, 'Password reset failed');
      rethrow;
    }
  }

  /// Clear error
  void clearError() {
    state = state.copyWith(error: null, fieldErrors: null);
  }
}

/// Auth state provider using StateNotifier
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  final farmRepository = ref.watch(farmRepositoryProvider);
  final labourerRepository = ref.watch(labourerRepositoryProvider);
  return AuthNotifier(authRepository, farmRepository, labourerRepository);
});

/// Check if user is authenticated
final isAuthenticatedProvider = Provider<bool>((ref) {
  final authState = ref.watch(authProvider);
  return authState.isAuthenticated;
});

/// Get current user
final currentUserProvider = Provider<User?>((ref) {
  final authState = ref.watch(authProvider);
  return authState.user;
});
