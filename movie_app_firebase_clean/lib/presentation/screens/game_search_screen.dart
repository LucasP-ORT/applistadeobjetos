import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:movie_app/presentation/providers/game_provider.dart';

class GameSearchScreen extends ConsumerStatefulWidget {
  static const String name = 'game_search_screen';
  const GameSearchScreen({super.key});

  @override
  ConsumerState<GameSearchScreen> createState() => _GameSearchScreenState();
}

class _GameSearchScreenState extends ConsumerState<GameSearchScreen> {
  final TextEditingController _queryController = TextEditingController();

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _queryController.text.trim();
    final searchAsync = ref.watch(gameSearchProvider(query));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Buscar juegos'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _queryController,
              decoration: const InputDecoration(
                hintText: 'Buscar por nombre...',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          Expanded(
            child: searchAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (games) {
                if (games.isEmpty) {
                  return const Center(child: Text('Sin resultados'));
                }
                return ListView.builder(
                  itemCount: games.length,
                  itemBuilder: (context, index) {
                    final game = games[index];
                    return ListTile(
                      title: Text(game.name),
                      subtitle: Text('${game.genre} • ${game.year}'),
                      onTap: () => context.push('/games/${game.id}'),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
