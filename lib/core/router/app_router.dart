import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../screen_page/main_wrapper.dart';
import '../../screen_page/home_page.dart';
import '../../screen_page/cart_page.dart';
import '../../screen_page/favorites_page.dart';
import '../../screen_page/search_page.dart';
import '../../screen_page/settings_page.dart';
import '../../screen_page/product_detail_page.dart';
import '../../login_register/access/access.dart';
import '../../login_register/access/access_2.dart';
import '../../login_register/log_in.dart';
import '../../login_register/register.dart';
import '../../screen_page/payment_success_page.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();
// final GlobalKey<NavigatorState> _shellNavigatorKey = GlobalKey<NavigatorState>(); // Unused


class AppRouter {
  static final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    routes: [
      // Splash Screen
      GoRoute(
        path: '/',
        builder: (context, state) => const Access(),
      ),
      // Login/Register Selection
      GoRoute(
        path: '/access',
        builder: (context, state) => const Access2(),
      ),
      // Login
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      // Register
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterPage(),
      ),
      // Payment Success
      GoRoute(
        path: '/payment-success',
        builder: (context, state) => const PaymentSuccessPage(),
      ),
      // Detail Page (without bottom nav)
      GoRoute(
        path: '/product/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return ProductDetailPage(id: id);
        },
      ),

      // Bottom Navigation Shell
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainWrapper(navigationShell: navigationShell);
        },
        branches: [
          // Home
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomePage(),
              ),
            ],
          ),
          // Cart
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/cart',
                builder: (context, state) => const CartPage(),
              ),
            ],
          ),
          // Favorites
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/favorite',
                builder: (context, state) => const FavoritesPage(),
              ),
            ],
          ),
           // Search
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/search',
                builder: (context, state) => const SearchPage(),
              ),
            ],
          ),
          // Settings
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsPage(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
