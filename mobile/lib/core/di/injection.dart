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
import '../../features/nexus/chat/data/datasources/chat_remote_datasource.dart';
import '../../features/nexus/chat/data/repositories/chat_repository_impl.dart';
import '../../features/nexus/chat/domain/repositories/chat_repository.dart';
import '../../features/nexus/chat/presentation/cubit/chat_cubit.dart';
import '../../features/nexus/chat/presentation/cubit/conversations_cubit.dart';
import '../../features/nexus/deals/data/datasources/deals_remote_datasource.dart';
import '../../features/nexus/deals/data/repositories/deals_repository_impl.dart';
import '../../features/nexus/deals/domain/repositories/deals_repository.dart';
import '../../features/nexus/deals/presentation/cubit/deal_cubit.dart';
import '../../features/nexus/deals/presentation/cubit/offer_cubit.dart';
import '../../features/nexus/listings/data/datasources/listings_remote_datasource.dart';
import '../../features/nexus/listings/data/repositories/listings_repository_impl.dart';
import '../../features/nexus/listings/domain/repositories/listings_repository.dart';
import '../../features/nexus/listings/presentation/cubit/create_listing_cubit.dart';
import '../../features/nexus/listings/presentation/cubit/listing_detail_cubit.dart';
import '../../features/nexus/listings/presentation/cubit/listings_feed_cubit.dart';
import '../../features/nexus/listings/presentation/cubit/my_listings_cubit.dart';
import '../../features/nexus/meetup/data/datasources/meetup_remote_datasource.dart';
import '../../features/nexus/meetup/data/repositories/meetup_repository_impl.dart';
import '../../features/nexus/meetup/domain/repositories/meetup_repository.dart';
import '../../features/nexus/meetup/presentation/cubit/meetup_cubit.dart';
import '../../features/nexus/profile/data/datasources/seller_profile_remote_datasource.dart';
import '../../features/nexus/profile/data/repositories/seller_profile_repository_impl.dart';
import '../../features/nexus/profile/domain/repositories/seller_profile_repository.dart';
import '../../features/nexus/profile/presentation/cubit/seller_profile_cubit.dart';
import '../../features/nexus/reviews/data/datasources/reviews_remote_datasource.dart';
import '../../features/nexus/reviews/data/repositories/reviews_repository_impl.dart';
import '../../features/nexus/reviews/domain/repositories/reviews_repository.dart';
import '../../features/nexus/reviews/presentation/cubit/review_cubit.dart';
import '../../features/hardware_explorer/data/datasources/hardware_explorer_remote_datasource.dart';
import '../../features/hardware_explorer/data/repositories/hardware_explorer_repository_impl.dart';
import '../../features/hardware_explorer/domain/repositories/hardware_explorer_repository.dart';
import '../../features/smart_builder/data/datasources/smart_builder_remote_datasource.dart';
import '../../features/smart_builder/data/repositories/smart_builder_repository_impl.dart';
import '../../features/smart_builder/domain/repositories/smart_builder_repository.dart';
import '../../features/smart_builder/presentation/cubit/can_i_run_it_cubit.dart';
import '../../features/smart_builder/presentation/cubit/compare_builds_cubit.dart';
import '../../features/smart_builder/presentation/cubit/compatible_picker_cubit.dart';
import '../../features/smart_builder/presentation/cubit/laptop_finder_cubit.dart';
import '../../features/smart_builder/presentation/cubit/report_cubit.dart';
import '../../features/smart_builder/presentation/cubit/smart_builder_cubit.dart';
import '../../features/hardware_explorer/presentation/cubit/hardware_detail_cubit.dart';
import '../../features/hardware_explorer/presentation/cubit/hardware_explorer_cubit.dart';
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

  // Nexus P2P Listings Feature
  sl.registerLazySingleton<ListingsRemoteDataSource>(
    () => ListingsRemoteDataSourceImpl(apiClient: sl<ApiClient>()),
  );
  sl.registerLazySingleton<ListingsRepository>(
    () => ListingsRepositoryImpl(
      remoteDataSource: sl<ListingsRemoteDataSource>(),
    ),
  );
  sl.registerFactory<ListingsFeedCubit>(
    () => ListingsFeedCubit(repository: sl<ListingsRepository>()),
  );
  sl.registerFactory<ListingDetailCubit>(
    () => ListingDetailCubit(repository: sl<ListingsRepository>()),
  );
  sl.registerFactory<CreateListingCubit>(
    () => CreateListingCubit(repository: sl<ListingsRepository>()),
  );
  sl.registerFactory<MyListingsCubit>(
    () => MyListingsCubit(repository: sl<ListingsRepository>()),
  );

  // Nexus P2P Chat & Inbox Feature
  sl.registerLazySingleton<ChatRemoteDataSource>(
    () => ChatRemoteDataSourceImpl(apiClient: sl<ApiClient>()),
  );
  sl.registerLazySingleton<ChatRepository>(
    () => ChatRepositoryImpl(
      remoteDataSource: sl<ChatRemoteDataSource>(),
    ),
  );
  sl.registerFactory<ConversationsCubit>(
    () => ConversationsCubit(repository: sl<ChatRepository>()),
  );
  sl.registerFactory<ChatCubit>(
    () => ChatCubit(repository: sl<ChatRepository>()),
  );

  // Nexus P2P Offers & Deals Feature
  sl.registerLazySingleton<DealsRemoteDataSource>(
    () => DealsRemoteDataSourceImpl(apiClient: sl<ApiClient>()),
  );
  sl.registerLazySingleton<DealsRepository>(
    () => DealsRepositoryImpl(
      remoteDataSource: sl<DealsRemoteDataSource>(),
    ),
  );
  sl.registerFactory<OfferCubit>(
    () => OfferCubit(repository: sl<DealsRepository>()),
  );
  sl.registerFactory<DealCubit>(
    () => DealCubit(repository: sl<DealsRepository>()),
  );

  // Nexus P2P Meetup & Handshake Feature
  sl.registerLazySingleton<MeetupRemoteDataSource>(
    () => MeetupRemoteDataSourceImpl(apiClient: sl<ApiClient>()),
  );
  sl.registerLazySingleton<MeetupRepository>(
    () => MeetupRepositoryImpl(
      remoteDataSource: sl<MeetupRemoteDataSource>(),
    ),
  );
  sl.registerFactory<MeetupCubit>(
    () => MeetupCubit(repository: sl<MeetupRepository>()),
  );

  // Nexus P2P Reviews Feature
  sl.registerLazySingleton<ReviewsRemoteDataSource>(
    () => ReviewsRemoteDataSourceImpl(apiClient: sl<ApiClient>()),
  );
  sl.registerLazySingleton<ReviewsRepository>(
    () => ReviewsRepositoryImpl(
      remoteDataSource: sl<ReviewsRemoteDataSource>(),
    ),
  );
  sl.registerFactory<ReviewCubit>(
    () => ReviewCubit(repository: sl<ReviewsRepository>()),
  );

  // Nexus P2P Seller Profile, Block & Report Feature
  sl.registerLazySingleton<SellerProfileRemoteDataSource>(
    () => SellerProfileRemoteDataSourceImpl(apiClient: sl<ApiClient>()),
  );
  sl.registerLazySingleton<SellerProfileRepository>(
    () => SellerProfileRepositoryImpl(
      remoteDataSource: sl<SellerProfileRemoteDataSource>(),
    ),
  );
  sl.registerFactory<SellerProfileCubit>(
    () => SellerProfileCubit(
      repository: sl<SellerProfileRepository>(),
      reviewsRepository: sl<ReviewsRepository>(),
    ),
  );

  // Hardware Knowledge Base & Explorer Feature
  sl.registerLazySingleton<HardwareExplorerRemoteDataSource>(
    () => HardwareExplorerRemoteDataSourceImpl(apiClient: sl<ApiClient>()),
  );
  sl.registerLazySingleton<HardwareExplorerRepository>(
    () => HardwareExplorerRepositoryImpl(
      remoteDataSource: sl<HardwareExplorerRemoteDataSource>(),
    ),
  );
  sl.registerFactory<HardwareExplorerCubit>(
    () => HardwareExplorerCubit(repository: sl<HardwareExplorerRepository>()),
  );
  sl.registerFactory<HardwareDetailCubit>(
    () => HardwareDetailCubit(repository: sl<HardwareExplorerRepository>()),
  );

  // Smart Builder Feature (Sub-phase G)
  sl.registerLazySingleton<SmartBuilderRemoteDataSource>(
    () => SmartBuilderRemoteDataSourceImpl(apiClient: sl<ApiClient>()),
  );
  sl.registerLazySingleton<SmartBuilderRepository>(
    () => SmartBuilderRepositoryImpl(
      remoteDataSource: sl<SmartBuilderRemoteDataSource>(),
    ),
  );
  sl.registerFactory<SmartBuilderCubit>(
    () => SmartBuilderCubit(repository: sl<SmartBuilderRepository>()),
  );
  sl.registerFactory<CompatiblePickerCubit>(
    () => CompatiblePickerCubit(repository: sl<SmartBuilderRepository>()),
  );
  sl.registerFactory<ReportCubit>(
    () => ReportCubit(repository: sl<SmartBuilderRepository>()),
  );
  sl.registerFactory<CompareBuildsCubit>(
    () => CompareBuildsCubit(repository: sl<SmartBuilderRepository>()),
  );
  sl.registerFactory<LaptopFinderCubit>(
    () => LaptopFinderCubit(repository: sl<SmartBuilderRepository>()),
  );
  sl.registerFactory<CanIRunItCubit>(
    () => CanIRunItCubit(repository: sl<SmartBuilderRepository>()),
  );
}
