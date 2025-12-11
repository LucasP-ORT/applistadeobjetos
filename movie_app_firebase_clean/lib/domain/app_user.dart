import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String id;
  final String name;
  final String username;
  final String email;
  final String? photoUrl;
  final String? password;

  AppUser({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    this.photoUrl,
    this.password,
  });

  AppUser copyWith({
    String? id,
    String? name,
    String? username,
    String? email,
    String? photoUrl,
    String? password,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      username: username ?? this.username,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      password: password ?? this.password,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'name': name,
      'username': username,
      'email': email,
      'photoUrl': photoUrl,
      'password': password,
    };
  }

  static AppUser fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
    SnapshotOptions? options,
  ) {
    final data = snapshot.data();
    return AppUser(
      id: data?['id'] ?? snapshot.id,
      name: data?['name'] ?? '',
      username: data?['username'] ?? '',
      email: data?['email'] ?? '',
      photoUrl: data?['photoUrl'],
      password: data?['password'],
    );
  }
}
