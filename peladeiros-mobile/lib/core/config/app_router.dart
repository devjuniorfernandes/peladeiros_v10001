import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/authentication/presentation/email_auth_screen.dart';
import '../../features/authentication/presentation/phone_login_screen.dart';
import '../../features/authentication/presentation/sms_verification_screen.dart';
import '../../features/authentication/presentation/welcome_screen.dart';
import '../../features/discovery/presentation/discovery_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/invitations/presentation/invitations_screen.dart';
import '../../features/matches/presentation/create_match_screen.dart';
import '../../features/matches/presentation/match_details_screen.dart';
import '../../features/matches/presentation/matches_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/onboarding/presentation/account_type_screen.dart';
import '../../features/onboarding/presentation/player_registration_screen.dart';
import '../../features/onboarding/presentation/registration_success_screen.dart';
import '../../features/onboarding/presentation/team_registration_screen.dart';
import '../../features/players/presentation/edit_player_profile_screen.dart';
import '../../features/players/presentation/player_profile_screen.dart';
import '../../features/profile/presentation/settings_screen.dart';
import '../../features/teams/presentation/edit_team_screen.dart';
import '../../features/teams/presentation/my_teams_screen.dart';
import '../../features/teams/presentation/team_profile_screen.dart';
import '../../features/teams/presentation/team_roster_management_screen.dart';
import '../services/app_providers.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final session = ref.watch(authSessionProvider);

  return GoRouter(
    initialLocation: '/welcome',
    redirect: (context, state) {
      final path = state.uri.path;
      final isAuthRoute = path == '/welcome' || path.startsWith('/auth');
      final isOnboardingRoute = path.startsWith('/onboarding');

      if (session.status == AuthStatus.unauthenticated && !isAuthRoute) {
        return '/welcome';
      }
      if (session.status == AuthStatus.needsOnboarding && !isOnboardingRoute) {
        return '/onboarding/account-type';
      }
      if (session.status == AuthStatus.authenticated && isAuthRoute) {
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/welcome', builder: (_, __) => const WelcomeScreen()),
      GoRoute(
        path: '/auth/login',
        builder: (_, state) => EmailAuthScreen(
          isRegisterIntent: state.uri.queryParameters['intent'] == 'register',
        ),
      ),
      GoRoute(
        path: '/auth/phone',
        builder: (_, state) => PhoneLoginScreen(
          isRegisterIntent: state.uri.queryParameters['intent'] == 'register',
        ),
      ),
      GoRoute(
        path: '/auth/sms',
        builder: (_, state) {
          final extra = (state.extra as Map<String, dynamic>?) ?? const {};
          return SmsVerificationScreen(
            phoneDisplay: extra['phone']?.toString() ?? '',
            phoneE164: extra['phoneE164']?.toString() ?? '',
            verificationId: extra['verificationId']?.toString() ?? '',
            resendToken: extra['resendToken'] as int?,
          );
        },
      ),
      GoRoute(
          path: '/onboarding/account-type',
          builder: (_, __) => const AccountTypeScreen()),
      GoRoute(
          path: '/onboarding/register-player',
          builder: (_, __) => const PlayerRegistrationScreen()),
      GoRoute(
          path: '/onboarding/register-team',
          builder: (_, __) => const TeamRegistrationScreen()),
      GoRoute(
        path: '/onboarding/success',
        builder: (_, state) => RegistrationSuccessScreen(
          type: state.uri.queryParameters['type'] ?? 'player',
          teamId: int.tryParse(state.uri.queryParameters['teamId'] ?? ''),
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return Scaffold(
            body: navigationShell,
            bottomNavigationBar: BottomNavigationBar(
              currentIndex: navigationShell.currentIndex,
              onTap: (index) => navigationShell.goBranch(index),
              items: const [
                BottomNavigationBarItem(
                    icon: Icon(Icons.home_outlined),
                    activeIcon: Icon(Icons.home),
                    label: 'Início'),
                BottomNavigationBarItem(
                    icon: Icon(Icons.explore_outlined),
                    activeIcon: Icon(Icons.explore),
                    label: 'Descobrir'),
                BottomNavigationBarItem(
                    icon: Icon(Icons.groups_outlined),
                    activeIcon: Icon(Icons.groups),
                    label: 'Equipas'),
                BottomNavigationBarItem(
                    icon: Icon(Icons.sports_soccer_outlined),
                    activeIcon: Icon(Icons.sports_soccer),
                    label: 'Confrontos'),
                BottomNavigationBarItem(
                    icon: Icon(Icons.person_outline),
                    activeIcon: Icon(Icons.person),
                    label: 'Perfil'),
              ],
            ),
          );
        },
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: '/home', builder: (_, __) => const HomeScreen())
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
                path: '/discover', builder: (_, __) => const DiscoveryScreen())
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
                path: '/my-teams', builder: (_, __) => const MyTeamsScreen())
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/matches', builder: (_, __) => const MatchesScreen())
          ]),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (_, __) =>
                    const PlayerProfileScreen(isOwnProfile: true),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
          path: '/profile/edit',
          builder: (_, __) => const EditPlayerProfileScreen()),
      GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
      GoRoute(
        path: '/players/:id',
        builder: (_, state) => PlayerProfileScreen(
          userId: int.tryParse(state.pathParameters['id'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/teams/:id',
        builder: (_, state) => TeamProfileScreen(
          teamId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/teams/:id/edit',
        builder: (_, state) => EditTeamScreen(
          teamId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/teams/:id/roster',
        builder: (_, state) => TeamRosterManagementScreen(
          teamId: int.parse(state.pathParameters['id']!),
          initialTab: state.uri.queryParameters['tab'] == 'pedidos' ? 1 : 0,
        ),
      ),
      GoRoute(
        path: '/matches/new',
        redirect: (_, __) {
          final auth = ref.read(authSessionProvider);
          if (auth.managedTeamsCount <= 0) {
            return '/matches';
          }
          return null;
        },
        builder: (_, state) => CreateMatchScreen(
          preselectedHostTeamId:
              int.tryParse(state.uri.queryParameters['hostTeamId'] ?? ''),
          preselectedGuestTeamId:
              int.tryParse(state.uri.queryParameters['guestTeamId'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/matches/:id',
        builder: (_, state) => MatchDetailsScreen(
          matchId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/invitations',
        builder: (_, state) => InvitationsScreen(
          initialTab:
              state.uri.queryParameters['tab'] == 'solicitacoes' ? 1 : 0,
        ),
      ),
      GoRoute(
          path: '/notifications',
          builder: (_, __) => const NotificationsScreen()),
    ],
  );
});
