import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/auth_provider.dart';
import '../../ui/screens/auth/auth_screen.dart';
import '../../ui/screens/home/home_screen.dart';
import '../../ui/screens/search/search_screen.dart';
import '../../ui/screens/cookbook/cookbook_screen.dart';
import '../../ui/screens/history/history_screen.dart';
import '../../ui/screens/settings/settings_screen.dart';
import '../../ui/screens/pantry_input/pantry_input_screen.dart';
import '../../ui/screens/ai_results/ai_results_screen.dart';
import '../../ui/screens/onboarding/onboarding_screen.dart';
import '../../ui/screens/cooking_mode/cooking_mode_screen.dart';
import '../../ui/screens/dish_detail/dish_detail_screen.dart';
import '../../ui/screens/splash/splash_screen.dart';
import '../../ui/widgets/scaffold_with_nav_bar.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorHome = GlobalKey<NavigatorState>(debugLabel: 'shellHome');
final _shellNavigatorSearch = GlobalKey<NavigatorState>(debugLabel: 'shellSearch');
final _shellNavigatorCook = GlobalKey<NavigatorState>(debugLabel: 'shellCook');
final _shellNavigatorCookbook = GlobalKey<NavigatorState>(debugLabel: 'shellCookbook');
final _shellNavigatorProfile = GlobalKey<NavigatorState>(debugLabel: 'shellProfile');

class RouterNotifier extends ChangeNotifier {
  final Ref _ref;
  AuthState _lastState = AuthState.loading;

  RouterNotifier(this._ref) {
    _ref.listen<AuthState>(authProvider, (_, next) {
      if (_lastState != next) {
        _lastState = next;
        notifyListeners();
      }
    });
    _lastState = _ref.read(authProvider);
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final notifier = RouterNotifier(ref);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    refreshListenable: notifier,
    redirect: (context, state) {
      final authState = ref.read(authProvider);
      
      final isAuthScreen = state.uri.path == '/auth';
      final isSplashScreen = state.uri.path == '/splash';
      final isOnboardingScreen = state.uri.path == '/onboarding';
      
      if (authState == AuthState.loading || isSplashScreen) {
        return null;
      }
      
      if (authState == AuthState.unauthenticated && !isAuthScreen) {
        return '/auth';
      }
      
      if (authState == AuthState.authenticated || authState == AuthState.guest) {
        if (isAuthScreen) {
          // Check if onboarding is done
          // Note: In a real app we might read this from a provider, but for simplicity here
          return '/onboarding'; 
        }
      }
      
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/auth',
        builder: (context, state) => const AuthScreen(),
      ),
      // Cooking Mode Screen is full-screen, outside the shell
      GoRoute(
        path: '/cooking-mode',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const CookingModeScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return ScaffoldWithNavBar(navigationShell: navigationShell);
        },
        branches: [
          // Branch 0: Home
          StatefulShellBranch(
            navigatorKey: _shellNavigatorHome,
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
                routes: [
                  GoRoute(
                    path: 'dish/:id',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => DishDetailScreen(
                      id: state.pathParameters['id'],
                    ),
                  ),
                ]
              ),
            ],
          ),
          // Branch 1: Search
          StatefulShellBranch(
            navigatorKey: _shellNavigatorSearch,
            routes: [
              GoRoute(
                path: '/search',
                builder: (context, state) => const SearchScreen(),
              ),
            ],
          ),
          // Branch 2: Cook (Pantry Input)
          StatefulShellBranch(
            navigatorKey: _shellNavigatorCook,
            routes: [
              GoRoute(
                path: '/cook',
                builder: (context, state) => const PantryInputScreen(),
                routes: [
                  GoRoute(
                    path: 'results',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => const AiResultsScreen(),
                  ),
                ]
              ),
            ],
          ),
          // Branch 3: Cookbook
          StatefulShellBranch(
            navigatorKey: _shellNavigatorCookbook,
            routes: [
              GoRoute(
                path: '/cookbook',
                builder: (context, state) => const CookbookScreen(),
              ),
            ],
          ),
          // Branch 4: Profile/Settings (History used in previous iteration, using Settings as profile here)
          StatefulShellBranch(
            navigatorKey: _shellNavigatorProfile,
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});