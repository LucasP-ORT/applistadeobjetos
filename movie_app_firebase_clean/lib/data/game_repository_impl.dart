import 'package:movie_app/data/interfaces/firebase_game_datasource.dart';
import 'package:movie_app/domain/game.dart';
import 'package:movie_app/usecases/interfaces/game_repository.dart';

class GameRepositoryImpl implements GameRepository {
  final FirebaseGameDataSource dataSource;

  GameRepositoryImpl({required this.dataSource});

  @override
  Future<void> addGame(Game game) {
    return dataSource.addGame(game);
  }

  @override
  Future<void> deleteGame(String id) {
    return dataSource.deleteGame(id);
  }

  @override
  Future<Game?> getGame(String id) {
    return dataSource.getGame(id);
  }

  @override
  Future<List<Game>> getGames() {
    return dataSource.getGames();
  }

  @override
  Future<List<Game>> searchGames(String term) {
    return dataSource.searchGames(term);
  }

  @override
  Future<void> updateGame(Game game) {
    return dataSource.updateGame(game);
  }
}
