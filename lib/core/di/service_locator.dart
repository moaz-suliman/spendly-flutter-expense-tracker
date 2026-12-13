import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:spendly/core/services/api_client.dart';
import 'package:spendly/core/services/secure_storage_service.dart';
import 'package:spendly/feature/analytics/data/repositories/analytics_repositories.dart';
import 'package:spendly/feature/analytics/data/repositories/analytics_repositories_implementation.dart';
import 'package:spendly/feature/analytics/data/services/analytics_service.dart';
import 'package:spendly/feature/analytics/presentation/provider/analytics_provider.dart';
import 'package:spendly/feature/auth/data/repositories/user_repositories.dart';
import 'package:spendly/feature/auth/data/repositories/user_repositories_implementation.dart';
import 'package:spendly/feature/auth/data/services/auth_service.dart';
import 'package:spendly/feature/auth/presentation/provider/auth_provider.dart';
import 'package:spendly/feature/budgets/data/repositories/budgets_repositories.dart';
import 'package:spendly/feature/budgets/data/repositories/budgets_repositories_implementation.dart';
import 'package:spendly/feature/budgets/data/services/budgets_service.dart';
import 'package:spendly/feature/budgets/presentation/provider/budgets_provider.dart';
import 'package:spendly/feature/categories/data/repositories/categories_repositories.dart';
import 'package:spendly/feature/categories/data/repositories/categories_repositories_implementation.dart';
import 'package:spendly/feature/categories/data/services/categories_service.dart';
import 'package:spendly/feature/categories/presentation/provider/categories_provider.dart';
import 'package:spendly/feature/home_page/data/model/repositories/home_repositories.dart';
import 'package:spendly/feature/home_page/data/model/repositories/home_repositories_implementation.dart';
import 'package:spendly/feature/home_page/data/model/services/home_service.dart';

import 'package:spendly/feature/home_page/presentation/provider/home_provider.dart';
import 'package:spendly/feature/transactions/data/repositories/transactions_repositories.dart';
import 'package:spendly/feature/transactions/data/repositories/transactions_repositories_implementation.dart';
import 'package:spendly/feature/transactions/data/services/transactions_service.dart';
import 'package:spendly/feature/transactions/presentation/provider/transactions_provider.dart';

final GetIt getIt = GetIt.instance;

/// Registers all dependencies. Called once, before runApp().
void setupServiceLocator() {
  // ── Core ────────────────────────────────────────────────────
  getIt.registerLazySingleton<http.Client>(() => http.Client());
  getIt.registerLazySingleton<SecureStorageService>(
    () => SecureStorageService(),
  );
  getIt.registerLazySingleton<ApiClient>(
    () => ApiClient(
      httpClient: getIt<http.Client>(),
      storage: getIt<SecureStorageService>(),
    ),
  );

  // ── Auth ────────────────────────────────────────────────────
  getIt.registerLazySingleton<AuthService>(
    () => AuthService(getIt<ApiClient>()),
  );
  getIt.registerLazySingleton<UserRepositories>(
    () => UserRepositoriesImplementation(
      service: getIt<AuthService>(),
      storage: getIt<SecureStorageService>(),
    ),
  );
  // App-wide state, so it is a singleton.
  getIt.registerLazySingleton<AuthProvider>(
    () => AuthProvider(getIt<UserRepositories>()),
  );

  // ── Categories ──────────────────────────────────────────────
  getIt.registerLazySingleton<CategoriesService>(
    () => CategoriesService(getIt<ApiClient>()),
  );
  getIt.registerLazySingleton<CategoriesRepositories>(
    () => CategoriesRepositoriesImplementation(
      service: getIt<CategoriesService>(),
      storage: getIt<SecureStorageService>(),
    ),
  );
  // Shared by Categories, Add Transaction and Budgets, so it is a singleton.
  getIt.registerLazySingleton<CategoriesProvider>(
    () => CategoriesProvider(getIt<CategoriesRepositories>()),
  );

  // ── Transactions ────────────────────────────────────────────
  getIt.registerLazySingleton<TransactionsService>(
    () => TransactionsService(getIt<ApiClient>()),
  );
  getIt.registerLazySingleton<TransactionsRepositories>(
    () => TransactionsRepositoriesImplementation(
      service: getIt<TransactionsService>(),
      storage: getIt<SecureStorageService>(),
    ),
  );
  // Shared by the list and the Add/Edit screen, so it is a singleton.
  getIt.registerLazySingleton<TransactionsProvider>(
    () => TransactionsProvider(
      getIt<TransactionsRepositories>(),
      getIt<CategoriesProvider>(),
    ),
  );

  // ── Home ────────────────────────────────────────────────────
  getIt.registerLazySingleton<HomeService>(
    () => HomeService(getIt<ApiClient>()),
  );
  getIt.registerLazySingleton<HomeRepositories>(
    () => HomeRepositoriesImplementation(
      service: getIt<HomeService>(),
      transactions: getIt<TransactionsRepositories>(),
    ),
  );
  getIt.registerLazySingleton<HomeProvider>(
    () => HomeProvider(
      getIt<HomeRepositories>(),
      getIt<TransactionsProvider>(),
    ),
  );

  // ── Budgets ─────────────────────────────────────────────────
  getIt.registerLazySingleton<BudgetsService>(
    () => BudgetsService(getIt<ApiClient>()),
  );
  getIt.registerLazySingleton<BudgetsRepositories>(
    () => BudgetsRepositoriesImplementation(
      service: getIt<BudgetsService>(),
      storage: getIt<SecureStorageService>(),
    ),
  );
  getIt.registerLazySingleton<BudgetsProvider>(
    () => BudgetsProvider(
      getIt<BudgetsRepositories>(),
      getIt<CategoriesProvider>(),
      getIt<TransactionsProvider>(),
    ),
  );

  // ── Analytics ───────────────────────────────────────────────
  getIt.registerLazySingleton<AnalyticsService>(
    () => AnalyticsService(getIt<ApiClient>()),
  );
  getIt.registerLazySingleton<AnalyticsRepositories>(
    () => AnalyticsRepositoriesImplementation(getIt<AnalyticsService>()),
  );
  getIt.registerLazySingleton<AnalyticsProvider>(
    () => AnalyticsProvider(
      getIt<AnalyticsRepositories>(),
      getIt<TransactionsProvider>(),
    ),
  );

  // TODO: register Profile settings (currency and theme) when we build them.
}