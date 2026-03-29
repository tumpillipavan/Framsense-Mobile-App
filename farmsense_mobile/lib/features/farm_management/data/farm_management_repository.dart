import 'package:dio/dio.dart';
import '../../../core/constants/app_constants.dart';
import '../../../models/user_model.dart';
import '../../../core/services/http_client.dart'; // Assuming this exists or using Dio directly

/// Repository for Farm Management API
class FarmManagementRepository {
  final Dio _dio;

  FarmManagementRepository(this._dio);

  /// Get labourers for the current farm
  /// 
  /// Endpoint: GET /api/labourers/
  Future<List<User>> getLabourers() async {
    try {
      final response = await _dio.get(AppConstants.labourersEndpoint);
      print('DEBUG: getLabourers response data: ${response.data}');
      // Assuming response is a list of User objects
      // Adjust if response is wrapped e.g. { "count": ..., "results": [...] }
      if (response.data is List) {
        return (response.data as List)
            .map((e) => User.fromJson(e as Map<String, dynamic>))
            .toList();
      } else if (response.data is Map && response.data.containsKey('results')) {
         // Pagination support
         return (response.data['results'] as List)
            .map((e) => User.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Invite a labourer
  /// 
  /// Endpoint: POST /api/labourers/invite/ (Guessed, will adjust if needed)
  /// Or POST /api/labourers/ to create?
  /// Let's assume a dedicated invite action on farms if possible, or creating a labourer profile.
  /// Given the structure, likely: POST /api/labourers/ with email.
  Future<User> inviteLabourer(String email) async {
    try {
      final response = await _dio.post(
        AppConstants.labourersEndpoint, 
        data: {'email': email},
      );
      return User.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Remove a labourer
  Future<void> removeLabourer(int userId) async {
    try {
      await _dio.delete('${AppConstants.labourersEndpoint}$userId/');
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Approve a labourer request
  Future<void> approveLabourer(int userId) async {
    try {
      await _dio.post('${AppConstants.labourersEndpoint}$userId/approve/');
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Reject a labourer request
  Future<void> rejectLabourer(int userId) async {
    try {
      await _dio.post('${AppConstants.labourersEndpoint}$userId/reject/');
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Join a farm
  /// 
  /// Endpoint: POST /api/farms/{id}/join/
  Future<Map<String, dynamic>> joinFarm(String code) async {
    try {
      // Using custom action: POST /api/labourers/{farm_id}/join_farm/
      // Backend Quirk: The URL parameter is used as the Farm ID, not Labourer ID.
      final response = await _dio.post(
        '${AppConstants.labourersEndpoint}$code/join_farm/',
        data: {},
      );
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Get farms
  /// 
  /// Endpoint: GET /api/farms/
  Future<List<Map<String, dynamic>>> getFarms() async {
    try {
      final response = await _dio.get(AppConstants.farmsEndpoint);
      print('DEBUG: getFarms response: ${response.data}');
      if (response.data is List) {
        final farms = List<Map<String, dynamic>>.from(response.data);
        print('DEBUG: getFarms found ${farms.length} farms: $farms');
        return farms;
      } else if (response.data is Map && response.data.containsKey('results')) {
         final farms = List<Map<String, dynamic>>.from(response.data['results']);
         print('DEBUG: getFarms found ${farms.length} farms: $farms');
         return farms;
      }
      return [];
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Join a farm (PATCH approach)
  /// 
  /// Endpoint: PATCH /api/labourers/{id}/
  Future<Map<String, dynamic>> joinFarmByPatch(int labourerId, int farmId) async {
    try {
      final response = await _dio.patch(
        '${AppConstants.labourersEndpoint}$labourerId/',
        data: {'farm': farmId},
      );
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Create a labourer profile for the current user
  /// 
  /// Endpoint: POST /api/labourers/
  Future<Map<String, dynamic>> createLabourerProfile() async {
    try {
      final response = await _dio.post(
        AppConstants.labourersEndpoint,
        data: {}, // Usually infers user from token
      );
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Exception _handleError(dynamic e) {
    if (e is DioException) {
      // Extract error message
      final msg = e.response?.data is Map 
          ? (e.response?.data as Map)['detail'] ?? e.message 
          : e.message;
      return Exception(msg ?? 'Unknown error');
    }
    return Exception(e.toString());
  }
}
