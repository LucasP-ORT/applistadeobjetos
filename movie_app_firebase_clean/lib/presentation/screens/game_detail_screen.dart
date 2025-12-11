import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:movie_app/domain/game.dart';
import 'package:movie_app/presentation/providers/game_provider.dart';

class GameDetailScreen extends ConsumerStatefulWidget {
  static const String name = 'game_detail_screen';
  final String gameId;
  const GameDetailScreen({super.key, required this.gameId});

  @override
  ConsumerState<GameDetailScreen> createState() => _GameDetailScreenState();
}

class _GameDetailScreenState extends ConsumerState<GameDetailScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _genreController = TextEditingController();
  final TextEditingController _yearController = TextEditingController();
  final TextEditingController _imageController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _genreController.dispose();
    _yearController.dispose();
    _imageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gameAsync = ref.watch(gameByIdProvider(widget.gameId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle del juego'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Eliminar'),
                  content: const Text('¿Deseas eliminar este juego?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancelar'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Eliminar'),
                    ),
                  ],
                ),
              );
              if (confirm == true) {
                await ref
                    .read(gameProvider.notifier)
                    .deleteGame(widget.gameId);
                if (context.mounted) context.pop();
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: () async {
              final currentGame =
                  gameAsync.asData?.value ?? await ref.read(gameByIdProvider(widget.gameId).future);
              if (currentGame == null) return;
              final updated = currentGame.copyWith(
                name: _nameController.text.trim(),
                genre: _genreController.text.trim(),
                year: int.tryParse(_yearController.text.trim()) ?? currentGame.year,
                imageUrl: _imageController.text.trim(),
              );
              await ref.read(gameProvider.notifier).updateGame(updated);
              ref.invalidate(gameByIdProvider(widget.gameId));
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Juego actualizado')),
                );
              }
            },
          ),
        ],
      ),
      body: gameAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (game) {
          if (game == null) {
            return const Center(child: Text('Juego no encontrado'));
          }

          if (_nameController.text.isEmpty) {
            _nameController.text = game.name;
            _genreController.text = game.genre;
            _yearController.text = '${game.year}';
            _imageController.text = game.imageUrl ?? '';
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: SizedBox(
                      height: 220,
                      width: double.infinity,
                      child: game.imageUrl != null && game.imageUrl!.isNotEmpty
                          ? Image.network(game.imageUrl!, fit: BoxFit.cover)
                          : Container(
                              color: Colors.grey.shade200,
                              child: const Icon(
                                Icons.videogame_asset,
                                size: 80,
                              ),
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nombre',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _genreController,
                  decoration: const InputDecoration(
                    labelText: 'Género',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _yearController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Año de lanzamiento',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _imageController,
                  decoration: const InputDecoration(
                    labelText: 'URL de imagen',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
