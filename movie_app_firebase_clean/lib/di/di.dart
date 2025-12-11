import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:movie_app/data/game_repository_impl.dart';
import 'package:movie_app/infrastructure/datasource/game_datasource.dart';
import 'package:movie_app/usecases/interfaces/game_repository.dart';

final gameDataSourceProvider = Provider<FirebaseGameDataSourceImpl>((ref) {
  return FirebaseGameDataSourceImpl();
});

final gameRepositoryProvider =
    Provider<GameRepository>((ref) => GameRepositoryImpl(
          dataSource: ref.read(gameDataSourceProvider),
        ));
