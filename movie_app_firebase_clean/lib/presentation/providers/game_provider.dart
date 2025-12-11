import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:movie_app/di/di.dart';
import 'package:movie_app/domain/game.dart';
import 'package:movie_app/usecases/interfaces/game_repository.dart';

final gameProvider =
    StateNotifierProvider<GameNotifier, AsyncValue<List<Game>>>((ref) {
  return GameNotifier(repository: ref.read(gameRepositoryProvider));
});

final gameByIdProvider = FutureProvider.family<Game?, String>((ref, id) {
  return ref.read(gameProvider.notifier).getGame(id);
});

final gameSearchProvider = FutureProvider.family<List<Game>, String>((ref, q) {
  return ref.read(gameProvider.notifier).searchGames(q);
});

class GameNotifier extends StateNotifier<AsyncValue<List<Game>>> {
  final GameRepository repository;

  GameNotifier({required this.repository}) : super(const AsyncValue.loading()) {
    loadGames();
  }

  Future<void> loadGames() async {
    try {
      final games = await repository.getGames();
      state = AsyncValue.data(games);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addGame(Game game) async {
    try {
      await repository.addGame(game);
      await loadGames();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateGame(Game game) async {
    try {
      await repository.updateGame(game);
      await loadGames();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> deleteGame(String id) async {
    try {
      await repository.deleteGame(id);
      await loadGames();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<Game?> getGame(String id) {
    return repository.getGame(id);
  }

  Future<List<Game>> searchGames(String term) {
    return repository.searchGames(term);
  }
}
