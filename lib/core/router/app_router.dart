import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/admin/devotee_detail_screen.dart';
import '../../features/admin/entry_review_screen.dart';
import '../../features/admin/marathon_screen.dart';
import '../../features/announcements/inbox_screen.dart';
import '../../features/auth/domain/app_user.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/profile_setup_screen.dart';
import '../../features/auth/providers/auth_providers.dart';
import '../../features/debug/design_preview_screen.dart';
import '../../features/devotee/add_entry_screen.dart';
import '../../features/devotee/devotee_home_screen.dart';
import '../../features/devotee/my_entries_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/leaderboard/leaderboard_screen.dart';
import '../../features/reports/report_preview_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/splash/splash_screen.dart';
import '../constants/user_role.dart';
import '../theme/app_theme.dart';

abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String profileSetup = '/profile-setup';
  static const String devoteeHome = '/home/devotee';
  static const String teamLeaderHome = '/home/team-leader';
  static const String adminHome = '/home/admin';
  static const String addEntry = '/add-entry';
  static const String myEntries = '/my-entries';
  static const String leaderboard = '/leaderboard';
  static const String reportPreview = '/report-preview';
  static const String devoteeDetail = '/devotee';
  static const String entryReview = '/entry-review';
  static const String inbox = '/inbox';
  static const String marathons = '/marathons';
  static const String settings = '/settings';
  static const String designPreview = '/design-preview';

  static String homeForRole(UserRole role) {
    return switch (role) {
      UserRole.devotee => devoteeHome,
      UserRole.teamLeader => teamLeaderHome,
      UserRole.admin => adminHome,
    };
  }
}

class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(Ref ref) {
    ref.listen<AsyncValue<AuthSession?>>(
      authStateProvider,
      (_, _) => notifyListeners(),
    );
    ref.listen<AsyncValue<AppUser?>>(
      currentUserProvider,
      (_, _) => notifyListeners(),
    );
  }
}

CustomTransitionPage<void> _gentlePage({
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: AppDesign.gentleMotion,
    reverseTransitionDuration: AppDesign.gentleMotion,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: AppDesign.gentleCurve,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.03),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier(ref);
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final location = state.matchedLocation;
      if (location == AppRoutes.splash) return null;
      if (kDebugMode && location == AppRoutes.designPreview) return null;

      final authAsync = ref.read(authStateProvider);
      if (authAsync.isLoading) return null;

      final session = authAsync.asData?.value;
      if (session == null) {
        return location == AppRoutes.login ? null : AppRoutes.login;
      }

      final userAsync = ref.read(currentUserProvider);
      if (userAsync.isLoading) return null;

      final user = userAsync.asData?.value;
      if (user == null) {
        return location == AppRoutes.profileSetup
            ? null
            : AppRoutes.profileSetup;
      }

      final targetHome = AppRoutes.homeForRole(user.role);
      if (location == AppRoutes.login ||
          location == AppRoutes.profileSetup ||
          location == '/home') {
        return targetHome;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        pageBuilder: (context, state) => _gentlePage(
          state: state,
          child: const SplashScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.login,
        pageBuilder: (context, state) => _gentlePage(
          state: state,
          child: const LoginScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.profileSetup,
        pageBuilder: (context, state) => _gentlePage(
          state: state,
          child: const ProfileSetupScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.devoteeHome,
        pageBuilder: (context, state) => _gentlePage(
          state: state,
          child: const DevoteeHomeScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.teamLeaderHome,
        pageBuilder: (context, state) => _gentlePage(
          state: state,
          child: const TeamLeaderHomeScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.adminHome,
        pageBuilder: (context, state) => _gentlePage(
          state: state,
          child: const AdminHomeScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.addEntry,
        pageBuilder: (context, state) => _gentlePage(
          state: state,
          child: const AddEntryScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.myEntries,
        pageBuilder: (context, state) => _gentlePage(
          state: state,
          child: const MyEntriesScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.leaderboard,
        pageBuilder: (context, state) => _gentlePage(
          state: state,
          child: const LeaderboardScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.reportPreview,
        pageBuilder: (context, state) {
          final extra = state.extra as ({String title, String text})?;
          return _gentlePage(
            state: state,
            child: ReportPreviewScreen(
              title: extra?.title ?? '',
              initialText: extra?.text ?? '',
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.entryReview,
        pageBuilder: (context, state) => _gentlePage(
          state: state,
          child: const EntryReviewScreen(),
        ),
      ),
      GoRoute(
        path: '${AppRoutes.devoteeDetail}/:uid',
        pageBuilder: (context, state) => _gentlePage(
          state: state,
          child: DevoteeDetailScreen(
            devoteeUid: state.pathParameters['uid'] ?? '',
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.inbox,
        pageBuilder: (context, state) => _gentlePage(
          state: state,
          child: const InboxScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.marathons,
        pageBuilder: (context, state) => _gentlePage(
          state: state,
          child: const MarathonScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.settings,
        pageBuilder: (context, state) => _gentlePage(
          state: state,
          child: const SettingsScreen(),
        ),
      ),
      if (kDebugMode)
        GoRoute(
          path: AppRoutes.designPreview,
          pageBuilder: (context, state) => _gentlePage(
            state: state,
            child: const DesignPreviewScreen(),
          ),
        ),
    ],
  );
});
