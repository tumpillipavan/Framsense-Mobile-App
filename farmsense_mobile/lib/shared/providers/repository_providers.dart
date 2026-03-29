import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../core/services/http_client.dart';
import '../../core/services/repositories.dart';

/// Secure storage provider
final secureStorageProvider = Provider((ref) {
  return const FlutterSecureStorage();
});

/// HTTP Client provider
final httpClientProvider = Provider((ref) {
  final secureStorage = ref.watch(secureStorageProvider);
  return HttpClient(secureStorage: secureStorage);
});

/// Authentication Repository provider
final authRepositoryProvider = Provider((ref) {
  final httpClient = ref.watch(httpClientProvider);
  return AuthRepository(httpClient: httpClient);
});

/// Livestock Repository provider
final livestockRepositoryProvider = Provider((ref) {
  final httpClient = ref.watch(httpClientProvider);
  return LivestockRepository(httpClient: httpClient);
});

/// Feed Repository provider
final feedRepositoryProvider = Provider((ref) {
  final httpClient = ref.watch(httpClientProvider);
  return FeedRepository(httpClient: httpClient);
});

/// Yield Repository provider
final yieldRepositoryProvider = Provider((ref) {
  final httpClient = ref.watch(httpClientProvider);
  return YieldRepository(httpClient: httpClient);
});

/// Drug Repository provider
final drugRepositoryProvider = Provider((ref) {
  final httpClient = ref.watch(httpClientProvider);
  return DrugRepository(httpClient: httpClient);
});

/// Insight Repository provider
final insightRepositoryProvider = Provider((ref) {
  final httpClient = ref.watch(httpClientProvider);
  return InsightRepository(httpClient: httpClient);
});

/// Health Repository provider
final healthRepositoryProvider = Provider((ref) {
  final httpClient = ref.watch(httpClientProvider);
  return HealthRepository(httpClient: httpClient);
});

/// Farm Repository provider
final farmRepositoryProvider = Provider((ref) {
  final httpClient = ref.watch(httpClientProvider);
  return FarmRepository(httpClient: httpClient);
});

/// Labourer Repository provider
final labourerRepositoryProvider = Provider((ref) {
  final httpClient = ref.watch(httpClientProvider);
  return LabourerRepository(httpClient: httpClient);
});

/// Drug Catalog provider
final drugCatalogProvider = FutureProvider((ref) async {
  return ref.read(drugRepositoryProvider).getDrugCatalog();
});

/// Livestock List provider
final livestockListProvider = FutureProvider((ref) async {
  return ref.read(livestockRepositoryProvider).getAllLivestock();
});
