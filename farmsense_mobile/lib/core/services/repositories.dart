import 'package:flutter/foundation.dart';
import '../constants/app_constants.dart';
import '../../models/user_model.dart';
import '../../models/livestock_model.dart';
import '../../models/feed_model.dart';
import '../../models/yield_model.dart';
import '../../models/drug_model.dart';
import '../../models/insight_model.dart';
import '../../models/feed_catalog_model.dart';
import '../../models/drug_catalog_model.dart';
import '../../models/health_model.dart';
import '../../models/health_model.dart';
import '../../models/farm_model.dart'; // Added
import '../../models/labourer_model.dart'; // Added
import '../../models/health_alert_model.dart'; // Added
import 'http_client.dart';

/// Authentication Repository
class AuthRepository {
  final HttpClient _httpClient;

  AuthRepository({required HttpClient httpClient}) : _httpClient = httpClient;

  /// Login user
  Future<AuthResponse> login({
    required String email,
    required String password,
    String? phoneNumber,
  }) async {
    final request = LoginRequest(email: email, password: password);
    return await _httpClient.post(
      AppConstants.loginEndpoint,
      data: request.toJson(),
      converter: (data) => AuthResponse.fromJson(data as Map<String, dynamic>),
    );
  }

  /// Register new user
  Future<User> register({
    required String username,
    required String email,
    required String password,
    String? phoneNumber,
  }) async {
    final request = RegisterRequest(
      username: username,
      email: email,
      password: password,
      phoneNumber: phoneNumber,
    );
    return await _httpClient.post(
      AppConstants.registerEndpoint,
      data: request.toJson(),
      converter: (data) => User.fromJson(data as Map<String, dynamic>),
    );
  }

  /// Save tokens to secure storage
  Future<void> saveTokens({required String accessToken, required String refreshToken}) async {
    await _httpClient.setToken(accessToken);
    await _httpClient.setRefreshToken(refreshToken);
  }

  /// Save access token only
  Future<void> saveToken(String token) async {
    await _httpClient.setToken(token);
  }

  /// Get stored token
  Future<String?> getToken() async {
    return await _httpClient.getToken();
  }

  /// Check if token exists
  Future<bool> hasToken() async {
    return await _httpClient.hasToken();
  }

  /// Refresh token
  Future<AuthResponse> refreshToken() async {
    final refreshToken = await _httpClient.getRefreshToken();
    if (refreshToken == null) throw Exception('No refresh token available');
    
    final response = await _httpClient.post(
      AppConstants.refreshTokenEndpoint,
      data: {'refresh': refreshToken},
      converter: (data) => AuthResponse.fromJson(data as Map<String, dynamic>),
    );
    await _httpClient.setToken(response.accessToken);
    return response;
  }

  /// Logout
  Future<void> logout() async {
    await _httpClient.clearToken();
  }

  /// Get current user profile
  Future<User> getCurrentUser() async {
    return await _httpClient.get(
      AppConstants.currentUserEndpoint,
      converter: (data) {
        return User.fromJson(data as Map<String, dynamic>);
      },
    );
  }

  /// Request password reset email
  Future<void> resetPassword(String email) async {
    await _httpClient.post(
      AppConstants.resetPasswordEndpoint,
      data: {'email': email},
      converter: (_) => null,
    );
  }

  /// Confirm password reset with token
  Future<void> resetPasswordConfirm({
    required String uid,
    required String token,
    required String newPassword,
  }) async {
    await _httpClient.post(
      AppConstants.resetPasswordConfirmEndpoint,
      data: {
        'uid': uid,
        'token': token,
        'new_password': newPassword,
        're_new_password': newPassword,
      },
      converter: (_) => null,
    );
  }
}

/// Livestock Repository
class LivestockRepository {
  final HttpClient _httpClient;

  LivestockRepository({required HttpClient httpClient})
    : _httpClient = httpClient;

  /// Get all livestock
  Future<List<Livestock>> getAllLivestock({
    int page = 1,
    int pageSize = AppConstants.pageSize,
    String? search,
  }) async {
    final queryParams = {'page': page, 'page_size': pageSize, 'search': search};
    return await _httpClient.get(
      AppConstants.livestockEndpoint,
      queryParameters: queryParams,
      converter: (data) {
        if (data is List) {
           return data
              .map((e) => Livestock.fromJson(e as Map<String, dynamic>))
              .toList();
        }
        final list = (data as Map<String, dynamic>)['results'] as List<dynamic>? ?? [];
        return list
            .map((e) => Livestock.fromJson(e as Map<String, dynamic>))
            .toList();
      },
    );
  }

  /// Get livestock by ID
  Future<Livestock> getLivestockById(int id) async {
    return await _httpClient.get(
      '${AppConstants.livestockEndpoint}/$id',
      converter: (data) => Livestock.fromJson(data as Map<String, dynamic>),
    );
  }

  /// Create livestock
  Future<Livestock> createLivestock(CreateLivestockRequest request) async {
    debugPrint('Creating Livestock Payload: ${request.toJson()}');
    return await _httpClient.post(
      AppConstants.livestockEndpoint,
      data: request.toJson(),
      converter: (data) => Livestock.fromJson(data as Map<String, dynamic>),
    );
  }

  /// Update livestock
  Future<Livestock> updateLivestock(
    int id,
    CreateLivestockRequest request,
  ) async {
    return await _httpClient.put(
      '${AppConstants.livestockEndpoint}$id/', // Ensure trailing slash for Django
      data: request.toJson(),
      converter: (data) => Livestock.fromJson(data as Map<String, dynamic>),
    );
  }

  /// Delete livestock
  Future<void> deleteLivestock(int id) async {
    await _httpClient.delete(
      '${AppConstants.livestockEndpoint}$id/', // Ensure trailing slash for Django
      converter: (_) => null,
    );
  }
}

/// Feed Repository
class FeedRepository {
  final HttpClient _httpClient;

  FeedRepository({required HttpClient httpClient}) : _httpClient = httpClient;

  /// Get feed records
  Future<List<Feed>> getFeedRecords({
    int livestockId = -1,
    int page = 1,
    int pageSize = AppConstants.pageSize,
  }) async {
    final queryParams = {
      'page': page,
      'page_size': pageSize,
      if (livestockId > 0) 'livestock_id': livestockId,
    };
    return await _httpClient.get(
      AppConstants.feedRecordEndpoint, // Updated to correct endpoint
      queryParameters: queryParams,
      converter: (data) {
        if (data is List) {
          return data
              .map((e) => Feed.fromJson(e as Map<String, dynamic>))
              .toList();
        }
        final list = (data as Map<String, dynamic>)['results'] as List<dynamic>? ?? [];
        return list
            .map((e) => Feed.fromJson(e as Map<String, dynamic>))
            .toList();
      },
    );
  }

  /// Create feed record
  Future<Feed> createFeedRecord(CreateFeedRequest request) async {
    return await _httpClient.post(
      AppConstants.feedRecordEndpoint, // Updated to correct endpoint
      data: request.toJson(),
      converter: (data) => Feed.fromJson(data as Map<String, dynamic>),
    );
  }

  /// Delete feed record
  Future<void> deleteFeedRecord(int id) async {
    await _httpClient.delete(
      '${AppConstants.feedRecordEndpoint}$id/', // Updated to correct endpoint and added slash
      converter: (_) => null,
    );
  }

  /// Get feed insights chart data
  Future<Map<String, dynamic>> getFeedInsights(int livestockId) async {
    return await _httpClient.get(
      AppConstants.feedInsightsChartDataEndpoint,
      queryParameters: {'livestock_id': livestockId},
      converter: (data) => data as Map<String, dynamic>,
    );
  }

  /// Get Feed Catalog (List of Feed Types)
  Future<List<FeedCatalogItem>> getFeedCatalog() async {
    try {
      return await _httpClient.get(
        AppConstants.feedEndpoint, // /api/feeds/
        converter: (data) {
          List<dynamic> list;
          if (data is Map<String, dynamic> && data.containsKey('results')) {
            list = data['results'] as List<dynamic>;
          } else if (data is List<dynamic>) {
            list = data;
          } else {
            list = [];
          }

          return list
              .map((e) => FeedCatalogItem.fromJson(e as Map<String, dynamic>))
              .toList();
        },
      );
    } catch (e) {
      debugPrint('Error fetching feed catalog: $e');
      return [];
    }
  }

  /// Create Feed Catalog Item
  Future<FeedCatalogItem> createFeedCatalogItem(CreateFeedCatalogItemRequest request) async {
    final response = await _httpClient.post(
      '/api/feeds/', // Verified endpoint
      data: request.toJson(),
      converter: (data) => data, // Get raw data to process
    );
    return FeedCatalogItem.fromJson(response as Map<String, dynamic>);
  }
}

/// Yield Repository
class YieldRepository {
  final HttpClient _httpClient;

  YieldRepository({required HttpClient httpClient}) : _httpClient = httpClient;

  /// Get yield records
  Future<List<YieldRecord>> getYieldRecords({
    int livestockId = -1,
    int page = 1,
    int pageSize = AppConstants.pageSize,
  }) async {
    final queryParams = {
      'page': page,
      'page_size': pageSize,
      if (livestockId > 0) 'livestock_id': livestockId,
    };
    return await _httpClient.get(
      AppConstants.yieldEndpoint,
      queryParameters: queryParams,
      converter: (data) {
        if (data is List) {
          return data
              .map((e) => YieldRecord.fromJson(e as Map<String, dynamic>))
              .toList();
        } else if (data is Map<String, dynamic>) {
          final list = data['results'] as List<dynamic>? ?? [];
          return list
              .map((e) => YieldRecord.fromJson(e as Map<String, dynamic>))
              .toList();
        }
        return [];
      },
    );
  }

  /// Get yield statistics
  Future<YieldStatistics> getYieldStatistics(int livestockId) async {
    return await _httpClient.get(
      '${AppConstants.yieldEndpoint}/stats/$livestockId',
      converter: (data) =>
          YieldStatistics.fromJson(data as Map<String, dynamic>),
    );
  }

  /// Create yield record
  Future<YieldRecord> createYieldRecord(CreateYieldRequest request) async {
    return await _httpClient.post(
      AppConstants.yieldEndpoint,
      data: request.toJson(),
      converter: (data) => YieldRecord.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<void> deleteYieldRecord(int id) async {
    await _httpClient.delete(
      '${AppConstants.yieldEndpoint}/$id',
      converter: (_) => null,
    );
  }

  /// Get yield insights chart data
  Future<Map<String, dynamic>> getYieldInsights(int livestockId) async {
    return await _httpClient.get(
      AppConstants.yieldInsightsChartDataEndpoint,
      queryParameters: {'livestock_id': livestockId},
      converter: (data) => data as Map<String, dynamic>,
    );
  }
}

/// Drug/Antibiotic Repository
class DrugRepository {
  final HttpClient _httpClient;

  DrugRepository({required HttpClient httpClient}) : _httpClient = httpClient;

  /// Get drug records
  Future<List<DrugUsage>> getDrugRecords({
    int livestockId = -1,
    int page = 1,
    int pageSize = AppConstants.pageSize,
  }) async {
    final queryParams = {
      'page': page,
      'page_size': pageSize,
      'ordering': '-created_at', // Newest first
      if (livestockId > 0) 'livestock_id': livestockId,
    };
    return await _httpClient.get(
      AppConstants.amuEndpoint,
      queryParameters: queryParams,
      converter: (data) {
        if (data is List && data.isNotEmpty) {
           debugPrint('DEBUG: First raw drug record: ${data.first}');
        }
        if (data is List) {
          debugPrint('DEBUG: Standalone AMU Records fetched: ${data.length}');
          return data
              .map((e) => DrugUsage.fromJson(e as Map<String, dynamic>))
              .toList();
        }
        final list = data['results'] as List<dynamic>? ?? [];
        debugPrint('DEBUG: Standalone AMU Records fetched (paginated): ${list.length}');
        return list
            .map((e) => DrugUsage.fromJson(e as Map<String, dynamic>))
            .toList();
      },
    );
  }

  /// Get AMU statistics
  Future<AmuStatistics> getAmuStatistics() async {
    return await _httpClient.get(
      '${AppConstants.amuEndpoint}stats',
      converter: (data) => AmuStatistics.fromJson(data as Map<String, dynamic>),
    );
  }

  /// Create drug record
  Future<DrugUsage> createDrugRecord(CreateDrugUsageRequest request) async {
    return await _httpClient.post(
      AppConstants.amuEndpoint,
      data: request.toJson(),
      converter: (data) => DrugUsage.fromJson(data as Map<String, dynamic>),
    );
  }

  /// Delete drug record
  Future<void> deleteDrugRecord(int id) async {
    await _httpClient.delete(
      '${AppConstants.amuEndpoint}$id/',
      converter: (_) => null,
    );
  }

  /// DEBUG: Check if Health Records endpoint has data
  Future<void> debugFetchHealthRecords(int livestockId) async {
    try {
      await _httpClient.get(
        AppConstants.healthEndpoint,
        queryParameters: {'livestock_id': livestockId},
        converter: (data) {
          debugPrint('DEBUG: Health Records response: $data');
          return data;
        },
      );
    } catch (e) {
      debugPrint('DEBUG: Health Records fetch failed: $e');
    }
  }


  /// Get AMU Chart Data (Matches Desktop App Logic)
  /// Returns a Map with 'chart_data' and 'summary' keys
  Future<Map<String, dynamic>> getAMUChartData(int livestockId) async {
    try {
      final response = await _httpClient.get(
        AppConstants.amuInsightsChartDataEndpoint, // Correct endpoint
        queryParameters: {'livestock_id': livestockId},
        converter: (data) {
          debugPrint('DEBUG: AMU Chart Data response: $data');
          return data as Map<String, dynamic>;
        },
      );
      return response;
    } catch (e) {
      debugPrint('DEBUG: Failed to fetch AMU Chart Data: $e');
      // Pass the error up so the UI knows it was a permission/404 issue
      rethrow;
    }
  }

  /// Get Drug Catalog (List of Drugs)
  Future<List<DrugCatalogItem>> getDrugCatalog() async {
     return await _httpClient.get(
      AppConstants.drugEndpoint, // /api/drugs/
      converter: (data) {
        List<dynamic> list;
        if (data is Map<String, dynamic> && data.containsKey('results')) {
           list = data['results'] as List<dynamic>;
        } else if (data is List<dynamic>) {
           list = data;
        } else {
           list = [];
        }
        
        return list
            .map((e) => DrugCatalogItem.fromJson(e as Map<String, dynamic>))
            .toList();
      },
    );
  }

  /// Create Drug Catalog Item
  Future<DrugCatalogItem> createDrugCatalogItem(CreateDrugCatalogItemRequest request) async {
    return await _httpClient.post(
      AppConstants.drugEndpoint,
      data: request.toJson(),
      converter: (data) => DrugCatalogItem.fromJson(data as Map<String, dynamic>),
    );
  }
}

/// AI Insights Repository
class InsightRepository {
  final HttpClient _httpClient;

  InsightRepository({required HttpClient httpClient})
    : _httpClient = httpClient;

  /// Get farm summary
  Future<FarmSummary> getFarmSummary() async {
    return await _httpClient.get(
      '${AppConstants.insightsEndpoint}/summary',
      converter: (data) => FarmSummary.fromJson(data as Map<String, dynamic>),
    );
  }

  /// Get dashboard stats
  Future<DashboardStats> getDashboardStats() async {
    return await _httpClient.get(
      '${AppConstants.insightsEndpoint}/dashboard',
      converter: (data) =>
          DashboardStats.fromJson(data as Map<String, dynamic>),
    );
  }

  /// Get livestock insights
  Future<List<AiInsight>> getLivestockInsights({
    int livestockId = -1,
    int page = 1,
    int pageSize = AppConstants.pageSize,
  }) async {
    try {
      if (livestockId <= 0) return [];
      
      final response = await _httpClient.post(
        AppConstants.amuInsightsGenerateEndpoint,
        data: {'livestock_id': livestockId},
        converter: (data) => data as Map<String, dynamic>,
      );
      
      if (response.containsKey('insights')) {
        // Wrap the single string response from Gemini into the expected AiInsight model
        return [
           AiInsight(
             id: 1,
             livestockId: livestockId,
             insightType: 'amu',
             title: 'AI Usage Analysis',
             description: response['insights'] as String,
             severity: 'info',
             isResolved: false,
             createdAt: DateTime.now(),
           )
        ];
      }
      return [];
    } catch (e) {
      debugPrint('Error fetching insights: $e');
      return [];
    }
  }

  /// Get critical insights
  Future<List<AiInsight>> getCriticalInsights() async {
    return await _httpClient.get(
      '${AppConstants.insightsEndpoint}/critical',
      converter: (data) {
        final list = data as List<dynamic>? ?? [];
        return list
            .map((e) => AiInsight.fromJson(e as Map<String, dynamic>))
            .toList();
      },
    );
  }

  /// Parse voice transcript using AI
  Future<Map<String, dynamic>> parseVoice({
    required String transcript,
    String formType = 'livestock',
    String language = 'en',
  }) async {
    debugPrint('AI PARSE REQUEST: type=$formType, transcript="$transcript"');
    try {
      final response = await _httpClient.post(
        AppConstants.parseVoiceEndpoint,
        data: {
          'transcript': transcript,
          'form_type': formType,
          'language': language,
        },
        converter: (data) => data as Map<String, dynamic>,
      );
      debugPrint('AI PARSE RESPONSE: $response');
      
      if (response.containsKey('error')) {
        final errorMsg = response['error'].toString();
        debugPrint('AI PARSE BACKEND ERROR: $errorMsg');
        if (errorMsg.contains('429') || errorMsg.contains('Quota exceeded')) {
          throw 'AI Daily limit reached. Please try manual entry or wait a minute.';
        }
        throw errorMsg;
      }
      
      return response;
    } catch (e) {
      debugPrint('AI PARSE ERROR: $e');
      rethrow;
    }
  }
}

/// Health Repository
class HealthRepository {
  final HttpClient _httpClient;

  HealthRepository({required HttpClient httpClient}) : _httpClient = httpClient;

  /// Get health records
  Future<List<HealthRecord>> getHealthRecords({
    int livestockId = -1,
    int page = 1,
    int pageSize = AppConstants.pageSize,
  }) async {
    final queryParams = {
      'page': page,
      'page_size': pageSize,
      'ordering': '-event_date', // Newest first
      if (livestockId > 0) 'livestock_id': livestockId,
    };
    return await _httpClient.get(
      AppConstants.healthEndpoint,
      queryParameters: queryParams,
      converter: (data) {
        if (data is List) {
          debugPrint('DEBUG: Health Records fetched: ${data.length}');
          return data
              .map((e) => HealthRecord.fromJson(e as Map<String, dynamic>))
              .toList();
        }
        final list = data['results'] as List<dynamic>? ?? [];
        debugPrint('DEBUG: Health Records fetched (paginated): ${list.length}');
        return list
            .map((e) => HealthRecord.fromJson(e as Map<String, dynamic>))
            .toList();
      },
    );
  }

  /// Create health record
  Future<HealthRecord> createHealthRecord(CreateHealthRecordRequest request) async {
    return await _httpClient.post(
      AppConstants.healthEndpoint,
      data: request.toJson(),
      converter: (data) => HealthRecord.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<void> deleteHealthRecord(int id) async {
    await _httpClient.delete(
      '${AppConstants.healthEndpoint}$id/',
      converter: (_) => null,
    );
  }

  /// Get Health Alerts (Derived from records for now)
  Future<List<HealthAlert>> getHealthAlerts() async {
    try {
      // Fetch recent health records
      final records = await getHealthRecords(pageSize: 50);
      final alerts = <HealthAlert>[];
      final now = DateTime.now();

      for (var record in records) {
        // High Severity: Sickness
        if (record.eventType.toLowerCase() == 'sickness') {
          // Check if resolved? (Assuming no 'status' field yet, we alert recent sickness)
          // For now, if sickness recorded in last 3 days
          if (now.difference(record.eventDate).inDays <= 3) {
             alerts.add(HealthAlert(
              title: 'Sick Animal',
              subtitle: 'Common symptoms reported for Livestock #${record.livestockId}',
              severity: 'high',
              date: record.eventDate,
              relatedId: record.livestockId,
            ));
          }
        }

        // Medium Severity: Recent Treatment/Vaccination
        if (['treatment', 'vaccination'].contains(record.eventType.toLowerCase())) {
           if (now.difference(record.eventDate).inDays <= 7) {
             alerts.add(HealthAlert(
              title: 'Recent ${record.eventType}',
              subtitle: 'Monitor Livestock #${record.livestockId} for side effects',
              severity: 'medium',
              date: record.eventDate,
              relatedId: record.livestockId,
            ));
           }
        }
      }
      
      // Sort by date descending
      alerts.sort((a, b) => b.date.compareTo(a.date));
      return alerts;

    } catch (e) {
      debugPrint('Error generating health alerts: $e');
      return [];
    }
  }
}

/// Farm Repository
class FarmRepository {
  final HttpClient _httpClient;

  FarmRepository({required HttpClient httpClient}) : _httpClient = httpClient;

  /// Create farm for the authenticated user
  Future<Farm> createMyFarm(CreateFarmRequest request) async {
    return await _httpClient.post(
      AppConstants.farmsEndpoint,
      data: request.toJson(),
      converter: (data) => Farm.fromJson(data as Map<String, dynamic>),
    );
  }
}

/// Labourer Repository
class LabourerRepository {
  final HttpClient _httpClient;

  LabourerRepository({required HttpClient httpClient}) : _httpClient = httpClient;

  /// Create labourer profile for the authenticated user
  Future<Labourer> createLabourerProfile(CreateLabourerRequest request) async {
    return await _httpClient.post(
      AppConstants.labourersEndpoint,
      data: request.toJson(),
      converter: (data) => Labourer.fromJson(data as Map<String, dynamic>),
    );
  }
}
