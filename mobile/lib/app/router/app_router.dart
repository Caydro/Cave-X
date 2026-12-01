import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/di/injection.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/otp_verification_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/cart/presentation/cubit/cart_cubit.dart';
import '../../features/cart/presentation/cubit/cart_state.dart';
import '../../features/cart/presentation/screens/cart_screen.dart';
import '../../features/checkout/presentation/cubit/address_cubit.dart';
import '../../features/checkout/presentation/screens/checkout_screen.dart';
import '../../features/checkout/presentation/screens/order_tracking_screen.dart';
import '../../features/checkout/presentation/screens/orders_list_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/catalog/presentation/screens/catalog_screen.dart';
import '../../features/catalog/presentation/screens/product_details_screen.dart';
import '../../features/hardware_explorer/presentation/pages/hardware_detail_page.dart';
import '../../features/hardware_explorer/presentation/pages/hardware_explorer_page.dart';
import '../../features/smart_builder/presentation/pages/build_report_page.dart';
import '../../features/smart_builder/presentation/pages/can_i_run_it_page.dart';
import '../../features/smart_builder/presentation/pages/compare_builds_page.dart';
import '../../features/smart_builder/presentation/pages/laptop_finder_page.dart';
import '../../features/smart_builder/presentation/pages/smart_builder_page.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/nexus/chat/domain/entities/conversation_entity.dart';
import '../../features/nexus/chat/presentation/pages/nexus_chat_room_page.dart';
import '../../features/nexus/chat/presentation/pages/nexus_inbox_page.dart';
import '../../features/nexus/listings/presentation/pages/create_listing_page.dart';
import '../../features/nexus/listings/presentation/pages/listing_detail_page.dart';
import '../../features/nexus/listings/presentation/pages/my_listings_page.dart';
import '../../features/nexus/listings/presentation/pages/nexus_feed_page.dart';
import '../../features/nexus/meetup/domain/entities/meetup_entity.dart';
import '../../features/nexus/meetup/presentation/pages/nexus_location_picker_page.dart';
import '../../features/nexus/meetup/presentation/pages/nexus_meetup_detail_page.dart';
import '../../features/nexus/profile/presentation/pages/seller_profile_page.dart';
import '../../features/pc_builder/presentation/screens/pc_builder_screen.dart';
import '../../features/profile/presentation/screens/addresses_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/profile/presentation/screens/saved_builds_screen.dart';
import '../../features/splash/presentation/screens/splash_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

class AppRouter {
  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    routes: [
      // Splash / Loading Screen Route
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),

      // Auth Routes
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/otp-verify',
        builder: (context, state) {
          final identifier = state.extra as String? ?? '';
          return OtpVerificationScreen(identifier: identifier);
        },
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),

      // Product Details Route
      GoRoute(
        path: '/product/:slug',
        builder: (context, state) {
          final slug = state.pathParameters['slug'] ?? '';
          return ProductDetailsScreen(slugOrId: slug);
        },
      ),

      // Checkout Route
      GoRoute(
        path: '/checkout',
        builder: (context, state) => const CheckoutScreen(),
      ),

      // Order History & Tracking
      GoRoute(
        path: '/orders',
        builder: (context, state) => const OrdersListScreen(),
      ),
      GoRoute(
        path: '/orders/:identifier',
        builder: (context, state) {
          final id = state.pathParameters['identifier'] ?? '';
          return OrderTrackingScreen(identifier: id);
        },
      ),

      // Notifications Route
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),

      // Shipping Addresses Route
      GoRoute(
        path: '/addresses',
        builder: (context, state) => BlocProvider(
          create: (_) => sl<AddressCubit>(),
          child: const AddressesScreen(),
        ),
      ),

      // Saved Rig Builds Route
      GoRoute(
        path: '/saved-builds',
        builder: (context, state) => const SavedBuildsScreen(),
      ),

      // Hardware Encyclopedia & Explorer Routes
      GoRoute(
        path: '/hardware-explorer',
        builder: (context, state) {
          final type = state.uri.queryParameters['type'];
          return HardwareExplorerPage(initialType: type);
        },
      ),
      GoRoute(
        path: '/hardware/:type/:slug',
        builder: (context, state) {
          final type = state.pathParameters['type'] ?? 'cpu';
          final slug = state.pathParameters['slug'] ?? '';
          return HardwareDetailPage(typeCode: type, slug: slug);
        },
      ),

      // Smart Builder & Suitability Report Routes (Sub-phase G)
      GoRoute(
        path: '/smart-builder',
        builder: (context, state) => const SmartBuilderPage(),
      ),
      GoRoute(
        path: '/smart-builder/report',
        builder: (context, state) {
          final extra = state.extra is Map
              ? Map<String, dynamic>.from(state.extra as Map)
              : const <String, dynamic>{};
          final rawIds = extra['componentIds'];
          final componentIds = rawIds is List
              ? rawIds.whereType<int>().toList()
              : const <int>[];
          final laptopConfigurationId =
              extra['laptopConfigurationId'] as int?;
          final workloadCode = extra['workloadCode'] as String?;
          final shareToken = state.uri.queryParameters['share_token'] ??
              (extra['shareToken'] as String?);
          return BuildReportPage(
            componentIds: componentIds,
            laptopConfigurationId: laptopConfigurationId,
            workloadCode: workloadCode,
            shareToken: shareToken,
          );
        },
      ),
      GoRoute(
        path: '/laptop-finder',
        builder: (context, state) {
          final category = state.uri.queryParameters['category'];
          return LaptopFinderPage(initialCategory: category);
        },
      ),
      GoRoute(
        path: '/can-i-run',
        builder: (context, state) {
          final extra = state.extra is Map
              ? Map<String, dynamic>.from(state.extra as Map)
              : const <String, dynamic>{};
          final rawIds = extra['componentIds'];
          final componentIds = rawIds is List
              ? rawIds.whereType<int>().toList()
              : const <int>[];
          final laptopConfigurationId =
              extra['laptopConfigurationId'] as int?;
          final targetLabel = extra['targetLabel'] as String?;
          return CanIRunItPage(
            componentIds: componentIds,
            laptopConfigurationId: laptopConfigurationId,
            targetLabel: targetLabel,
          );
        },
      ),
      GoRoute(
        path: '/smart-builder/compare',
        builder: (context, state) {
          final extra = state.extra is Map
              ? Map<String, dynamic>.from(state.extra as Map)
              : const <String, dynamic>{};
          final buildA = extra['buildAIds'] is List
              ? (extra['buildAIds'] as List).whereType<int>().toList()
              : const <int>[];
          final buildB = extra['buildBIds'] is List
              ? (extra['buildBIds'] as List).whereType<int>().toList()
              : const <int>[];
          final workloadCode = extra['workloadCode'] as String?;
          return CompareBuildsPage(
            buildAIds: buildA,
            buildBIds: buildB,
            workloadCode: workloadCode,
          );
        },
      ),

      // Nexus P2P Marketplace Routes
      GoRoute(
        path: '/nexus/create',
        builder: (context, state) => const CreateListingPage(),
      ),
      GoRoute(
        path: '/nexus/my-listings',
        builder: (context, state) => const MyListingsPage(),
      ),
      GoRoute(
        path: '/nexus/listings/:id',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
          return ListingDetailPage(listingId: id);
        },
      ),
      GoRoute(
        path: '/nexus/inbox',
        builder: (context, state) => const NexusInboxPage(),
      ),
      GoRoute(
        path: '/nexus/chat/:id',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
          final extra = state.extra;
          return NexusChatRoomPage(
            conversationId: id,
            initialConversation:
                extra is ConversationEntity ? extra : null,
          );
        },
      ),
      GoRoute(
        path: '/nexus/location-picker',
        builder: (context, state) {
          final extra = state.extra;
          final queryDealId =
              int.tryParse(state.uri.queryParameters['dealId'] ?? '');
          final dealId = extra is int ? extra : (queryDealId ?? 0);
          return NexusLocationPickerPage(dealId: dealId);
        },
      ),
      GoRoute(
        path: '/nexus/meetup/:dealId',
        builder: (context, state) {
          final dealId =
              int.tryParse(state.pathParameters['dealId'] ?? '') ?? 0;
          final extra = state.extra;
          return NexusMeetupDetailPage(
            dealId: dealId,
            initialMeetup: extra is MeetupEntity ? extra : null,
          );
        },
      ),
      GoRoute(
        path: '/nexus/seller/:userId',
        builder: (context, state) {
          final userId =
              int.tryParse(state.pathParameters['userId'] ?? '') ?? 0;
          return SellerProfilePage(userId: userId);
        },
      ),

      // App Main Shell
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) {
          return ScaffoldWithNavBar(child: child);
        },
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/catalog',
            builder: (context, state) => const CatalogScreen(),
          ),
          GoRoute(
            path: '/pc-builder',
            builder: (context, state) => const PcBuilderScreen(),
          ),
          GoRoute(
            path: '/nexus',
            builder: (context, state) => const NexusFeedPage(),
          ),
          GoRoute(
            path: '/cart',
            builder: (context, state) => const CartScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
    ],
  );
}

class ScaffoldWithNavBar extends StatelessWidget {
  final Widget child;

  const ScaffoldWithNavBar({required this.child, super.key});

  int _calculateSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    if (location.startsWith('/catalog')) return 1;
    if (location.startsWith('/pc-builder')) return 2;
    if (location.startsWith('/nexus')) return 3;
    if (location.startsWith('/cart')) return 4;
    if (location.startsWith('/profile')) return 5;
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/');
        break;
      case 1:
        context.go('/catalog');
        break;
      case 2:
        context.go('/pc-builder');
        break;
      case 3:
        context.go('/nexus');
        break;
      case 4:
        context.go('/cart');
        break;
      case 5:
        context.go('/profile');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: BlocBuilder<CartCubit, CartState>(
        builder: (context, state) {
          final count = context.read<CartCubit>().totalItemCount;
          return BottomNavigationBar(
            currentIndex: _calculateSelectedIndex(context),
            onTap: (index) => _onItemTapped(index, context),
            items: [
              const BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined),
                activeIcon: Icon(Icons.home),
                label: 'Home',
              ),
              const BottomNavigationBarItem(
                icon: Icon(Icons.grid_view_outlined),
                activeIcon: Icon(Icons.grid_view),
                label: 'Catalog',
              ),
              const BottomNavigationBarItem(
                icon: Icon(Icons.memory_outlined),
                activeIcon: Icon(Icons.memory),
                label: 'Builder',
              ),
              const BottomNavigationBarItem(
                icon: Icon(Icons.hub_outlined),
                activeIcon: Icon(Icons.hub),
                label: 'Nexus',
              ),
              BottomNavigationBarItem(
                icon: Badge(
                  isLabelVisible: count > 0,
                  label: Text('$count', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                  backgroundColor: AppColors.secondaryOrange,
                  child: const Icon(Icons.shopping_cart_outlined),
                ),
                activeIcon: Badge(
                  isLabelVisible: count > 0,
                  label: Text('$count', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                  backgroundColor: AppColors.secondaryOrange,
                  child: const Icon(Icons.shopping_cart),
                ),
                label: 'Cart',
              ),
              const BottomNavigationBarItem(
                icon: Icon(Icons.person_outline),
                activeIcon: Icon(Icons.person),
                label: 'Profile',
              ),
            ],
          );
        },
      ),
    );
  }
}
