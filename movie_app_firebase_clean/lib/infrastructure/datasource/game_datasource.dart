import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:movie_app/data/interfaces/firebase_game_datasource.dart';
import 'package:movie_app/domain/game.dart';

class FirebaseGameDataSourceImpl implements FirebaseGameDataSource {
  final FirebaseFirestore db = FirebaseFirestore.instance;

  CollectionReference<Game> get _games =>
      db.collection('games').withConverter(
            fromFirestore: Game.fromFirestore,
            toFirestore: (Game game, _) => game.toFirestore(),
          );

  @override
  Future<void> addGame(Game game) async {
    final doc = _games.doc();
    await doc.set(game.copyWith(id: doc.id));
  }

  @override
  Future<void> deleteGame(String id) {
    return _games.doc(id).delete();
  }

  @override
  Future<Game?> getGame(String id) async {
    final doc = await _games.doc(id).get();
    return doc.data();
  }

  @override
  Future<List<Game>> getGames() async {
    final snapshot = await _games.orderBy('name').get();
    return snapshot.docs.map((d) => d.data()).toList();
  }

  @override
  Future<List<Game>> searchGames(String term) async {
    if (term.isEmpty) return getGames();

    final end = '$term\uf8ff';
    final snapshot = await _games
        .where('name', isGreaterThanOrEqualTo: term)
        .where('name', isLessThanOrEqualTo: end)
        .get();
    return snapshot.docs.map((d) => d.data()).toList();
  }

  @override
  Future<void> updateGame(Game game) async {
    await _games.doc(game.id).set(game);
  }
}
