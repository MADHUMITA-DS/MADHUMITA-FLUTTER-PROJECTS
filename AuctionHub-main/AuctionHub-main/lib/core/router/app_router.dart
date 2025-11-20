import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../features/auth/data/repositories/auth_repository.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/onboarding_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/buyer/presentation/screens/buyer_dashboard.dart';
import '../../features/buyer/presentation/screens/auction_detail_screen.dart';
import '../../features/buyer/presentation/screens/my_bids_screen.dart';
import '../../features/buyer/presentation/screens/favorites_screen.dart';
import '../../features/buyer/presentation/screens/buyer_profile_screen.dart';
import '../../features/seller/presentation/screens/seller_dashboard.dart';
import '../../features/seller/presentation/screens/create_auction_screen.dart';
import '../../features/seller/presentation/screens/edit_auction_screen.dart';
import '../../features/seller/presentation/screens/sales_history_screen.dart';
import '../../features/seller/presentation/screens/seller_profile_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/shared/screens/help_screen.dart';
import '../../features/shared/screens/faq_screen.dart';
import '../constants/app_routes.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: true,
    refreshListenable: GoRouterRefreshStream(authRepository.authStateChanges()),
    redirect: (context, state) async {
      // Use Firebase Auth directly since currentUser returns null
      final firebaseUser = FirebaseAuth.instance.currentUser;
      final isLoggedIn = firebaseUser != null;

      debugPrint('🔍 Router redirect - Path: ${state.matchedLocation}');
      debugPrint('🔍 User logged in: $isLoggedIn');
      if (isLoggedIn) {
        debugPrint('🔍 User email: ${firebaseUser.email}');
      }

      // Public routes
      final isPublicRoute = state.matchedLocation == AppRoutes.splash ||
          state.matchedLocation == AppRoutes.onboarding ||
          state.matchedLocation == AppRoutes.login ||
          state.matchedLocation == AppRoutes.register;

      // If not logged in and trying to access protected route
      if (!isLoggedIn && !isPublicRoute) {
        debugPrint('🔄 Redirecting to login (not logged in)');
        return AppRoutes.login;
      }

      // If logged in and on auth routes, redirect to dashboard
      if (isLoggedIn && isPublicRoute) {
        try {
          // Fetch user role from Firestore
          final userDoc = await FirebaseFirestore.instance
              .collection('users')
              .doc(firebaseUser.uid)
              .get();

          if (!userDoc.exists) {
            debugPrint('⚠️ User document not found, staying on auth page');
            return null;
          }

          final role = userDoc.data()?['role'] as String?;
          debugPrint('✅ User role: $role');

          if (role == 'buyer') {
            debugPrint('🔄 Redirecting to buyer home');
            return AppRoutes.buyerHome;
          } else if (role == 'seller') {
            debugPrint('🔄 Redirecting to seller home');
            return AppRoutes.sellerHome;
          }
        } catch (e) {
          debugPrint('❌ Error fetching user role: $e');
          return null;
        }
      }

      // Role-based route protection
      if (isLoggedIn) {
        final isBuyerRoute = state.matchedLocation.startsWith('/buyer');
        final isSellerRoute = state.matchedLocation.startsWith('/seller');

        if (isBuyerRoute || isSellerRoute) {
          try {
            final userDoc = await FirebaseFirestore.instance
                .collection('users')
                .doc(firebaseUser.uid)
                .get();

            if (userDoc.exists) {
              final role = userDoc.data()?['role'] as String?;

              if (isBuyerRoute && role != 'buyer') {
                debugPrint('🔄 Wrong role, redirecting to seller home');
                return AppRoutes.sellerHome;
              }

              if (isSellerRoute && role != 'seller') {
                debugPrint('🔄 Wrong role, redirecting to buyer home');
                return AppRoutes.buyerHome;
              }
            }
          } catch (e) {
            debugPrint('❌ Error checking user role: $e');
          }
        }
      }

      debugPrint('✅ Navigation allowed to: ${state.matchedLocation}');
      return null;
    },
    routes: [
      // Splash & Onboarding
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),

      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),

      // Auth Routes
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),

      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),

      // Buyer Routes
      GoRoute(
        path: AppRoutes.buyerHome,
        builder: (context, state) => const BuyerDashboard(),
      ),

      GoRoute(
        path: '/auction/:auctionId',
        builder: (context, state) {
          final auctionId = state.pathParameters['auctionId']!;
          return AuctionDetailScreen(auctionId: auctionId);
        },
      ),

      GoRoute(
        path: AppRoutes.myBids,
        builder: (context, state) => const MyBidsScreen(),
      ),

      GoRoute(
        path: AppRoutes.favorites,
        builder: (context, state) => const FavoritesScreen(),
      ),

      GoRoute(
        path: AppRoutes.buyerProfile,
        builder: (context, state) => const BuyerProfileScreen(),
      ),

      // Seller Routes
      GoRoute(
        path: AppRoutes.sellerHome,
        builder: (context, state) => const SellerDashboard(),
      ),

      GoRoute(
        path: AppRoutes.createAuction,
        builder: (context, state) => const CreateAuctionScreen(),
      ),

      GoRoute(
        path: '/seller/auction/edit/:auctionId',
        builder: (context, state) {
          final auctionId = state.pathParameters['auctionId']!;
          return EditAuctionScreen(auctionId: auctionId);
        },
      ),

      GoRoute(
        path: AppRoutes.salesHistory,
        builder: (context, state) => const SalesHistoryScreen(),
      ),

      GoRoute(
        path: AppRoutes.sellerProfile,
        builder: (context, state) => const SellerProfileScreen(),
      ),

      // Shared Routes
      GoRoute(
        path: AppRoutes.notifications,
        builder: (context, state) => const NotificationsScreen(),
      ),

      GoRoute(
        path: AppRoutes.help,
        builder: (context, state) => const HelpScreen(),
      ),

      GoRoute(
        path: AppRoutes.faq,
        builder: (context, state) => const FAQScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Page Not Found')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Page not found',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text('${state.matchedLocation}'),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go(AppRoutes.login),
              child: const Text('Go to Login'),
            ),
          ],
        ),
      ),
    ),
  );
});

// Helper class for router refresh
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) {
      debugPrint('🔄 Auth state changed - refreshing router');
      notifyListeners();
    });
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
