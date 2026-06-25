import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:presen_app/features/attendance/presentation/screens/attendance_screen.dart';
import 'package:presen_app/features/attendance/presentation/screens/full_map_screen.dart';
import 'package:presen_app/features/auth/presentation/screens/signin_screen.dart';
import 'package:presen_app/features/auth/presentation/screens/signup_screen.dart';
import 'package:presen_app/features/history/presentation/screens/history_screen.dart';
import 'package:presen_app/features/profile/domain/entities/profile.dart';
import 'package:presen_app/features/profile/presentation/screens/profile_screen.dart';
import 'package:presen_app/features/splash/splash_screen.dart';
import 'package:presen_app/main_wrapper.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

class AppRoute {
  static final String splashScreen = 'splash';
  static final String signinScreen = 'signin';
  static final String signupScreen = 'signup';
  static final String historyScreen = 'history';
  static final String attendanceScreen = 'attendance';
  static final String fullMapScreen = 'fullMap';
  static final String profileScreen = 'profile';

  static final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    routes: [
      GoRoute(
        name: splashScreen,
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        name: signinScreen,
        path: '/signin',
        pageBuilder: (context, state) {
          return CustomTransitionPage(
            key: state.pageKey,
            child: const SignInScreen(),

            transitionsBuilder:
                (context, animation, secondaryAnimation, child) =>
                    FadeTransition(
                      opacity: CurveTween(
                        curve: Curves.easeIn,
                      ).animate(animation),
                      child: child,
                    ),
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        name: signupScreen,
        path: '/signup',
        pageBuilder: (context, state) {
          return CustomTransitionPage(
            key: state.pageKey,
            child: const SignUpScreen(),

            transitionsBuilder:
                (context, animation, secondaryAnimation, child) =>
                    FadeTransition(
                      opacity: CurveTween(
                        curve: Curves.easeIn,
                      ).animate(animation),
                      child: child,
                    ),
          );
        },
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainWrapper(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                name: historyScreen,
                path: '/history',
                builder: (context, state) => const HistoryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                name: attendanceScreen,
                path: '/attendance',
                builder: (context, state) => const AttendanceScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        name: fullMapScreen,
        path: '/full-map',
        pageBuilder: (context, state) {
          final data = state.extra as Map<String, dynamic>;

          final initialLocation = data['initial_location'] as Position;

          final markers = data['markers'] as Set<Marker>;

          final onPressed = data['on_pressed'] as VoidCallback;

          return CustomTransitionPage(
            key: state.pageKey,
            child: FullMapScreen(
              initialLocation: initialLocation,
              markers: markers,
              onPressed: onPressed,
            ),

            transitionsBuilder:
                (context, animation, secondaryAnimation, child) =>
                    FadeTransition(
                      opacity: CurveTween(
                        curve: Curves.easeIn,
                      ).animate(animation),
                      child: child,
                    ),
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        name: profileScreen,
        path: '/profile',
        pageBuilder: (context, state) {
          final profile = state.extra as Profile;
          return CustomTransitionPage(
            key: state.pageKey,
            child: ProfileScreen(profile: profile),

            transitionsBuilder:
                (context, animation, secondaryAnimation, child) =>
                    FadeTransition(
                      opacity: CurveTween(
                        curve: Curves.easeIn,
                      ).animate(animation),
                      child: child,
                    ),
          );
        },
      ),
    ],
  );
}
