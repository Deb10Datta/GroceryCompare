import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../blocs/profile_bloc.dart';
import '../../presentation/screens/account/account_screen.dart';
import '../../presentation/screens/bookmarks/bookmarks_screen.dart';
import '../../presentation/screens/cart/cart_screen.dart';
import '../../presentation/screens/dashboard/dashboard_screen.dart';
import '../../presentation/screens/home/home_shell.dart';
import '../../presentation/screens/onboarding/onboarding_screen.dart';
import '../../presentation/screens/product_detail/product_detail_screen.dart';
import '../../presentation/screens/products/product_list_screen.dart';

/// [refreshListenable] is created and disposed by the caller (see
/// `_CompareGroceryAppState`) — GoRouter listens to it but never owns it,
/// so building it inline here would leak its stream subscription.
GoRouter buildAppRouter(
  ProfileBloc profileBloc, {
  required Listenable refreshListenable,
}) {
  return GoRouter(
    initialLocation: '/',
    refreshListenable: refreshListenable,
    redirect: (context, state) {
      final onboardingComplete = profileBloc.state.onboardingComplete;
      final goingToOnboarding = state.matchedLocation == '/onboarding';

      if (!onboardingComplete && !goingToOnboarding) return '/onboarding';
      if (onboardingComplete && (state.matchedLocation == '/' || goingToOnboarding)) {
        return '/home/dashboard';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const SizedBox.shrink()),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => HomeShell(child: child),
        routes: [
          GoRoute(
            path: '/home/products',
            builder: (context, state) => const ProductListScreen(),
          ),
          GoRoute(
            path: '/home/cart',
            builder: (context, state) => const CartScreen(),
          ),
          GoRoute(
            path: '/home/bookmarks',
            builder: (context, state) => const BookmarksScreen(),
          ),
          GoRoute(
            path: '/home/dashboard',
            builder: (context, state) => const DashboardScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/product/:id',
        builder: (context, state) =>
            ProductDetailScreen(productId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/account',
        builder: (context, state) => const AccountScreen(),
      ),
    ],
  );
}
