import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';

enum AuthState { loading, authenticated, unauthenticated, guest }

class AuthNotifier extends Notifier<AuthState> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    clientId: kIsWeb ? '407315187297-bpqmikkvlgv8t6asloe7253c85p09alt.apps.googleusercontent.com' : null,
  );

  @override
  AuthState build() {
    _auth.authStateChanges().listen((User? user) {
      if (state == AuthState.guest) return; // Ignore if in guest mode
      if (user != null) {
        state = AuthState.authenticated;
      } else {
        state = AuthState.unauthenticated;
      }
    });
    return AuthState.loading;
  }

  Future<void> signInWithGoogle() async {
    state = AuthState.loading;
    try {
      if (kIsWeb) {
        final GoogleAuthProvider googleProvider = GoogleAuthProvider();
        googleProvider.addScope('email');
        googleProvider.addScope('profile');
        await _auth.signInWithPopup(googleProvider);
      } else {
        final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
        if (googleUser == null) {
          state = AuthState.unauthenticated;
          return;
        }
        final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
        final AuthCredential credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );
        await _auth.signInWithCredential(credential);
      }
      state = AuthState.authenticated;
    } catch (e, stack) {
      print('Google Sign-In Error: $e');
      print(stack);
      state = AuthState.unauthenticated;
    }
  }

  void signInAsGuest() {
    state = AuthState.guest;
  }

  Future<void> signOut() async {
    state = AuthState.loading;
    await _googleSignIn.signOut();
    await _auth.signOut();
    state = AuthState.unauthenticated;
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(() {
  return AuthNotifier();
});
