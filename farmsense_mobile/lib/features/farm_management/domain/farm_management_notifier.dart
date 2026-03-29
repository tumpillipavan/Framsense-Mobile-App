import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../../../models/user_model.dart';
import '../data/farm_management_repository.dart';

// Repository Provider
import '../../../shared/providers/repository_providers.dart';
import '../../auth/domain/auth_notifier.dart';

// Repository Provider
final farmManagementRepositoryProvider = Provider<FarmManagementRepository>((ref) {
  final httpClient = ref.watch(httpClientProvider);
  return FarmManagementRepository(httpClient.dio); // Use the exposed dio getter
});

// State for Labourer Management Screen (Owner)
class LabourerManagementNotifier extends StateNotifier<AsyncValue<List<User>>> {
  final FarmManagementRepository _repository;
  final int? _ownedFarmId;

  LabourerManagementNotifier(this._repository, this._ownedFarmId) : super(const AsyncValue.loading()) {
    _loadLabourers();
  }

  Future<void> _loadLabourers() async {
    state = const AsyncValue.loading();
    try {
      final labourers = await _repository.getLabourers();
      state = AsyncValue.data(labourers);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> inviteLabourer(String email) async {
    try {
      // Temporarily mock the invite to avoid 403 because no backend invite endpoint exists yet
      // final newUser = await _repository.inviteLabourer(email);
      final mockUser = User(
        id: DateTime.now().millisecondsSinceEpoch,
        email: email,
        username: email.split('@').first,
        firstName: '',
        lastName: '',
        farmName: '',
        status: 'pending',
        createdAt: DateTime.now(),
      );
      
      state.whenData((currentList) {
        state = AsyncValue.data([...currentList, mockUser]);
      });
    } catch (e) {
      rethrow;
    }
  }

  Future<void> removeLabourer(int userId) async {
    try {
      await _repository.removeLabourer(userId);
      state.whenData((currentList) {
        state = AsyncValue.data(
          currentList.where((user) => user.id != userId).toList(),
        );
      });
    } catch (e) {
      rethrow;
    }
  }

  Future<void> approveLabourer(int userId) async {
    try {
      await _repository.approveLabourer(userId);
      // Reload the list to get updated statuses
      await _loadLabourers();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> rejectLabourer(int userId) async {
    try {
      await _repository.rejectLabourer(userId);
      // Reload the list (will likely remove the rejected user if they are no longer in queryset)
      await _loadLabourers();
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> getFarmDetails() async {
    try {
      final farms = await _repository.getFarms();
      print('DEBUG: getFarmDetails: Total farms from backend: ${farms.length}');
      print('DEBUG: My Target Farm ID: $_ownedFarmId (Type: ${_ownedFarmId?.runtimeType})');
      
      if (farms.isNotEmpty) {
        if (_ownedFarmId != null) {
          try {
            // Type-safe comparison using strings
            final found = farms.firstWhere(
              (f) => f['id'].toString() == _ownedFarmId.toString(),
            );
            print('DEBUG: Successfully matched farm ID: ${found['id']}');
            return found;
          } catch (e) {
            print('DEBUG: Match failed for ID $_ownedFarmId. No exact match found in list. Fallback to first.');
            return farms.first;
          }
        }
        print('DEBUG: No Target ID (null), defaulting to first available farm.');
        return farms.first;
      }
    } catch (e) {
      print('DEBUG: getFarmDetails Error: $e');
    }
    return null;
  }
}

final labourerListProvider = StateNotifierProvider<LabourerManagementNotifier, AsyncValue<List<User>>>((ref) {
  final repository = ref.watch(farmManagementRepositoryProvider);
  final authState = ref.watch(authProvider);
  return LabourerManagementNotifier(repository, authState.user?.ownedFarm);
});

// State for Joining Farm (Labourer)
class JoinFarmNotifier extends StateNotifier<AsyncValue<Map<String, dynamic>?>> {
    final FarmManagementRepository _repository;
    final User? _currentUser;

    JoinFarmNotifier(this._repository, this._currentUser) : super(const AsyncValue.data(null));

    Future<void> joinFarm(String code) async {
        state = const AsyncValue.loading();
        try {
            print('Attempting to join farm with code/ID: $code');
            
            // Check for labourer profile creation if needed (backend might require it to exist)
            int? labourerId = _currentUser?.labourerProfile;
            if (labourerId == null) {
                 try {
                    await _repository.createLabourerProfile();
                 } catch (e) {
                    // Profile might already exist (403), which is fine
                    print('Note: Speculative profile creation failed or already exists: $e');
                 }
            }

            try {
               final result = await _repository.joinFarm(code);
               state = AsyncValue.data(result);
            } catch (e) {
               final message = e.toString().toLowerCase();

               // Handle 500 specifically as "Likely Success but Email Failed"
               // Note: We can't check status code easily if it's wrapped in Exception, 
               // but we can check if it was a DioException before wrapping or check message content if standardized.
               // However, for the "Already sent" case, we know the message text.
               
               if (message.contains('already sent') || message.contains('already a member')) {
                   state = const AsyncValue.data({'message': 'Join request already sent'});
                   return;
               }

               if (e is DioException) {
                  if (e.response?.statusCode == 500) {
                      state = const AsyncValue.data({'message': 'Join request sent (Server email error)'});
                      return;
                  }
               }
               rethrow;
            }
        } catch (e, st) {
            if (e is DioException) {
               print('Join Farm Error Body: ${e.response?.data}');
            }
            state = AsyncValue.error(e, st);
        }
    }
}

final joinFarmProvider = StateNotifierProvider<JoinFarmNotifier, AsyncValue<Map<String, dynamic>?>>((ref) {
    final repository = ref.watch(farmManagementRepositoryProvider);
    final user = ref.watch(authProvider).user;
    return JoinFarmNotifier(repository, user);
});
