import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:movie_app/domain/game.dart';
import 'package:movie_app/presentation/providers/auth_provider.dart';
import 'package:movie_app/presentation/providers/game_provider.dart';

class GamesScreen extends ConsumerWidget {
  static const String name = 'games_screen';
  const GamesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gamesState = ref.watch(gameProvider);
    final user = ref.watch(authProvider).user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Games'),
        actions: [
          IconButton(
            onPressed: () => context.push('/games/search'),
            icon: const Icon(Icons.search),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () => context.push('/profile'),
              child: CircleAvatar(
                backgroundImage:
                    user?.photoUrl != null ? NetworkImage(user!.photoUrl!) : null,
                child: user?.photoUrl == null
                    ? Text(
                        user?.name.isNotEmpty == true
                            ? user!.name.characters.first
                            : '?',
                      )
                    : null,
              ),
            ),
          ),
        ],
      ),
      body: gamesState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (games) => RefreshIndicator(
          onRefresh: () => ref.read(gameProvider.notifier).loadGames(),
          child: games.isEmpty
              ? const Center(child: Text('No hay juegos cargados'))
              : ListView.builder(
                  itemCount: games.length,
                  itemBuilder: (context, index) {
                    final game = games[index];
                    return _GameTile(game: game);
                  },
                ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/games/new'),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _GameTile extends StatelessWidget {
  final Game game;
  const _GameTile({required this.game});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        leading: SizedBox(
          width: 56,
          height: 56,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: game.imageUrl != null && game.imageUrl!.isNotEmpty
                ? Image.network(game.imageUrl!, fit: BoxFit.cover)
                : Container(
                    color: Colors.grey.shade200,
                    child: const Icon(Icons.videogame_asset),
                  ),
          ),
        ),
        title: Text(game.name),
        subtitle: Text('${game.genre} • ${game.year}'),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () => context.push('/games/${game.id}'),
      ),
    );
  }
}
