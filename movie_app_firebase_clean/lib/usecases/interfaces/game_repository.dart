import 'package:movie_app/domain/game.dart';

abstract class GameRepository {
  Future<List<Game>> getGames();
  Future<Game?> getGame(String id);
  Future<List<Game>> searchGames(String term);
  Future<void> addGame(Game game);
  Future<void> updateGame(Game game);
  Future<void> deleteGame(String id);
}
