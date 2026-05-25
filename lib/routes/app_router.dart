import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';
import '../screens/create_trip_screen.dart';
import '../screens/home_screen.dart';
import '../screens/login_screen.dart';
import '../screens/otp_screen.dart';
import '../screens/search_results_screen.dart';
import '../screens/search_screen.dart';
import '../screens/splash_screen.dart';
import '../screens/trip_detail_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // The router rebuilds whenever auth state changes so redirects pick up the
  // new state immediately (e.g. sign in -> jump to /home).
  final authListenable = ValueNotifier<AuthState>(
    ref.read(authControllerProvider),
  );
  ref.listen<AuthState>(authControllerProvider, (_, next) {
    authListenable.value = next;
  });

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: authListenable,
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      final loc = state.matchedLocation;
      final isAuthRoute = loc == '/login' || loc == '/otp';
      // Search + results + trip detail are public; the rest of the app
      // requires sign-in.
      final isPublic = loc == '/trips/search' ||
          loc == '/trips/results' ||
          loc.startsWith('/trips/') && loc != '/trips/new';

      if (auth is AuthLoading) {
        return loc == '/splash' ? null : '/splash';
      }
      if (auth is AuthSignedOut) {
        if (isAuthRoute || isPublic) return null;
        return '/login';
      }
      // SignedIn
      if (loc == '/splash' || isAuthRoute) return '/home';
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (_, _) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (_, _) => const LoginScreen(),
      ),
      GoRoute(
        path: '/otp',
        builder: (ctx, st) {
          final extra = (st.extra as Map?) ?? const {};
          return OtpScreen(
            phone: extra['phone'] as String? ?? '',
            devOtp: extra['devOtp'] as String?,
          );
        },
      ),
      GoRoute(
        path: '/home',
        builder: (_, _) => const HomeScreen(),
      ),
      GoRoute(
        path: '/trips/search',
        builder: (_, _) => const SearchScreen(),
      ),
      GoRoute(
        path: '/trips/new',
        builder: (_, _) => const CreateTripScreen(),
      ),
      GoRoute(
        path: '/trips/results',
        builder: (ctx, st) {
          final extra = (st.extra as Map?) ?? const {};
          return SearchResultsScreen(
            source: extra['source'] as String? ?? '',
            destination: extra['destination'] as String? ?? '',
            date: extra['date'] as DateTime? ?? DateTime.now(),
          );
        },
      ),
      GoRoute(
        path: '/trips/:id',
        builder: (ctx, st) =>
            TripDetailScreen(tripId: st.pathParameters['id']!),
      ),
    ],
  );
});
