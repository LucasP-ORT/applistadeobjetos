import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:movie_app/domain/game.dart';
import 'package:movie_app/presentation/providers/game_provider.dart';

class GameFormScreen extends ConsumerStatefulWidget {
  static const String name = 'game_form_screen';
  const GameFormScreen({super.key});

  @override
  ConsumerState<GameFormScreen> createState() => _GameFormScreenState();
}

class _GameFormScreenState extends ConsumerState<GameFormScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _genreController = TextEditingController();
  final TextEditingController _yearController = TextEditingController();
  final TextEditingController _imageController = TextEditingController();
  bool _saving = false;

  Future<void> _saveGame() async {
    setState(() => _saving = true);
    try {
      final game = Game(
        id: '',
        name: _nameController.text.trim(),
        genre: _genreController.text.trim(),
        year: int.tryParse(_yearController.text.trim()) ?? 0,
        imageUrl: _imageController.text.trim(),
      );
      await ref.read(gameProvider.notifier).addGame(game);
      if (mounted) {
        Navigator.pop(context);
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nuevo juego'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saving
                ? null
                : () async {
                    await _saveGame();
                  },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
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
            const SizedBox(height: 24),
            ElevatedButton.icon(
              icon: _saving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check),
              onPressed: _saving
                  ? null
                  : () async {
                      await _saveGame();
                    },
              label: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }
}
