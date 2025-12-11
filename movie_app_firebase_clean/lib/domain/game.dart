import 'package:cloud_firestore/cloud_firestore.dart';

class Game {
  final String id;
  final String name;
  final String genre;
  final int year;
  final String? imageUrl;

  Game({
    required this.id,
    required this.name,
    required this.genre,
    required this.year,
    this.imageUrl,
  });

  Game copyWith({
    String? id,
    String? name,
    String? genre,
    int? year,
    String? imageUrl,
  }) {
    return Game(
      id: id ?? this.id,
      name: name ?? this.name,
      genre: genre ?? this.genre,
      year: year ?? this.year,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'name': name,
      'genre': genre,
      'year': year,
      'imageUrl': imageUrl,
    };
  }

  static Game fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
    SnapshotOptions? options,
  ) {
    final data = snapshot.data();
    final rawYear = data?['year'];

    return Game(
      id: data?['id'] ?? snapshot.id,
      name: data?['name'] ?? '',
      genre: data?['genre'] ?? '',
      year: rawYear is num ? rawYear.toInt() : int.tryParse('$rawYear') ?? 0,
      imageUrl: data?['imageUrl'],
    );
  }
}
