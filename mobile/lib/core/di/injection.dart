import 'package:get_it/get_it.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/catalog/data/datasources/catalog_remote_data_source.dart';
import '../../features/catalog/data/repositories/catalog_repository_impl.dart';
import '../../features/catalog/domain/repositories/catalog_repository.dart';
import '../../features/catalog/presentation/cubit/catalog_cubit.dart';
import '../../features/catalog/presentation/cubit/search_cubit.dart';
import '../../features/cart/data/datasources/cart_remote_datasource.dart';
import '../../features/cart/data/repositories/cart_repository_impl.dart';
import '../../features/cart/domain/repositories/cart_repository.dart';
import '../../features/cart/presentation/cubit/cart_cubit.dart';
import '../../features/checkout/data/datasources/checkout_remote_datasource.dart';
import '../../features/checkout/data/repositories/checkout_repository_impl.dart';
import '../../features/checkout/domain/repositories/checkout_repository.dart';
import '../../features/checkout/presentation/cubit/address_cubit.dart';
import '../../features/checkout/presentation/cubit/checkout_cubit.dart';
import '../../features/checkout/presentation/cubit/order_tracking_cubit.dart';
import '../../features/notifications/data/datasources/notifications_remote_datasource.dart';
import '../../features/notifications/data/repositories/notifications_repository_impl.dart';
import '../../features/notifications/domain/repositories/notifications_repository.dart';
import '../../features/notifications/presentation/cubit/notifications_cubit.dart';
import '../../features/pc_builder/data/datasources/builder_remote_data_source.dart';
import '../../features/pc_builder/data/repositories/builder_repository_impl.dart';
import '../../features/pc_builder/domain/repositories/builder_repository.dart';
import '../../features/pc_builder/presentation/cubit/builder_cubit.dart';
import '../network/api_client.dart';
import '../storage/secure_storage_service.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // Storage
  sl.registerLazySingleton<SecureStorageService>(() => SecureStorageService());

  // Network Client
  sl.registerLazySingleton<ApiClient>(
    () => ApiClient(secureStorage: sl<SecureStorageService>()),
  );

  // Auth Feature
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(apiClient: sl<ApiClient>()),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl<AuthRemoteDataSource>(),
      secureStorage: sl<SecureStorageService>(),
    ),
  );
  sl.registerFactory<AuthCubit>(
    () => AuthCubit(repository: sl<AuthRepository>()),
  );

  // Catalog & Search Feature
  sl.registerLazySingleton<CatalogRemoteDataSource>(
    () => CatalogRemoteDataSourceImpl(apiClient: sl<ApiClient>()),
  );
  sl.registerLazySingleton<CatalogRepository>(
    () => CatalogRepositoryImpl(remoteDataSource: sl<CatalogRemoteDataSource>()),
  );
  sl.registerFactory<CatalogCubit>(
    () => CatalogCubit(repository: sl<CatalogRepository>()),
  );
  sl.registerFactory<SearchCubit>(
    () => SearchCubit(repository: sl<CatalogRepository>()),
  );

  // Cart Feature
  sl.registerLazySingleton<CartRemoteDataSource>(
    () => CartRemoteDataSourceImpl(
      client: sl<ApiClient>(),
      secureStorage: sl<SecureStorageService>(),
    ),
  );
  sl.registerLazySingleton<CartRepository>(
    () => CartRepositoryImpl(remoteDataSource: sl<CartRemoteDataSource>()),
  );
  sl.registerLazySingleton<CartCubit>(
    () => CartCubit(repository: sl<CartRepository>()),
  );

  // Checkout & Order Tracking
  sl.registerLazySingleton<CheckoutRemoteDataSource>(
    () => CheckoutRemoteDataSourceImpl(client: sl<ApiClient>()),
  );
  sl.registerLazySingleton<CheckoutRepository>(
    () => CheckoutRepositoryImpl(remoteDataSource: sl<CheckoutRemoteDataSource>()),
  );
  sl.registerFactory<CheckoutCubit>(
    () => CheckoutCubit(repository: sl<CheckoutRepository>()),
  );
  sl.registerFactory<AddressCubit>(
    () => AddressCubit(repository: sl<CheckoutRepository>()),
  );
  sl.registerFactory<OrderTrackingCubit>(
    () => OrderTrackingCubit(repository: sl<CheckoutRepository>()),
  );

  // Notifications Feature
  sl.registerLazySingleton<NotificationsRemoteDataSource>(
    () => NotificationsRemoteDataSourceImpl(client: sl<ApiClient>()),
  );
  sl.registerLazySingleton<NotificationsRepository>(
    () => NotificationsRepositoryImpl(remoteDataSource: sl<NotificationsRemoteDataSource>()),
  );
  sl.registerLazySingleton<NotificationsCubit>(
    () => NotificationsCubit(repository: sl<NotificationsRepository>()),
  );

  // PC Builder Feature
  sl.registerLazySingleton<BuilderRemoteDataSource>(
    () => BuilderRemoteDataSourceImpl(apiClient: sl<ApiClient>()),
  );
  sl.registerLazySingleton<BuilderRepository>(
    () => BuilderRepositoryImpl(remoteDataSource: sl<BuilderRemoteDataSource>()),
  );
  sl.registerLazySingleton<BuilderCubit>(
    () => BuilderCubit(repository: sl<BuilderRepository>()),
  );
}
