import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:movie_app/domain/app_user.dart';

class AuthState {
  final AppUser? user;
  final bool loading;
  final String? error;

  const AuthState({this.user, this.loading = false, this.error});

  AuthState copyWith({
    AppUser? user,
    bool? loading,
    String? error,
  }) {
    return AuthState(
      user: user ?? this.user,
      loading: loading ?? this.loading,
      error: error,
    );
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState());

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  CollectionReference<AppUser> get _users => _db.collection('user').withConverter(
        fromFirestore: AppUser.fromFirestore,
        toFirestore: (AppUser user, _) => user.toFirestore(),
      );

  Future<void> signInWithEmailPassword(String email, String password) async {
    state = state.copyWith(loading: true, error: null);
    try {
      final query = await _users
          .where('email', isEqualTo: email)
          .where('password', isEqualTo: password)
          .limit(1)
          .get();

      if (query.docs.isEmpty) {
        state = state.copyWith(
          loading: false,
          error: 'Usuario o contraseña inválidos',
        );
        return;
      }

      final user = query.docs.first.data();
      state = AuthState(user: user, loading: false);
    } catch (e) {
      state = state.copyWith(
        loading: false,
        error: 'No se pudo iniciar sesión: $e',
      );
    }
  }

  Future<void> signInWithGoogle() async {
    state = state.copyWith(loading: true, error: null);
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        state = state.copyWith(loading: false);
        return;
      }
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final userCredential = await _auth.signInWithCredential(credential);
      final firebaseUser = userCredential.user;
      if (firebaseUser == null) {
        state = state.copyWith(
          loading: false,
          error: 'No se pudo obtener el usuario de Google',
        );
        return;
      }

      final doc = await _users.doc(firebaseUser.uid).get();
      AppUser profile;
      if (doc.exists) {
        profile = doc.data()!;
      } else {
        profile = AppUser(
          id: firebaseUser.uid,
          name: firebaseUser.displayName ?? '',
          username: firebaseUser.email?.split('@').first ?? firebaseUser.uid,
          email: firebaseUser.email ?? '',
          photoUrl: firebaseUser.photoURL,
        );
        await _users.doc(firebaseUser.uid).set(profile);
      }

      state = AuthState(user: profile, loading: false);
    } catch (e) {
      state = state.copyWith(
        loading: false,
        error: 'No se pudo iniciar sesión con Google: $e',
      );
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    await _googleSignIn.signOut();
    state = const AuthState();
  }
}
