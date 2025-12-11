import 'package:go_router/go_router.dart';
import 'package:movie_app/presentation/screens/game_detail_screen.dart';
import 'package:movie_app/presentation/screens/game_form_screen.dart';
import 'package:movie_app/presentation/screens/game_search_screen.dart';
import 'package:movie_app/presentation/screens/games_screen.dart';
import 'package:movie_app/presentation/screens/login_screen.dart';
import 'package:movie_app/presentation/screens/profile_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(
      path: '/login',
      name: LoginScreen.name,
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/games',
      name: GamesScreen.name,
      builder: (context, state) => const GamesScreen(),
      routes: [
        GoRoute(
          path: 'new',
          name: GameFormScreen.name,
          builder: (context, state) => const GameFormScreen(),
        ),
        GoRoute(
          path: 'search',
          name: GameSearchScreen.name,
          builder: (context, state) => const GameSearchScreen(),
        ),
        GoRoute(
          path: ':gameId',
          name: GameDetailScreen.name,
          builder: (context, state) => GameDetailScreen(
            gameId: state.pathParameters['gameId']!,
          ),
        ),
      ],
    ),
    GoRoute(
      path: '/profile',
      name: ProfileScreen.name,
      builder: (context, state) => const ProfileScreen(),
    ),
  ],
);
