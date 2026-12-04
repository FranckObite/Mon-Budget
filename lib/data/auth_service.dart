import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Sign-in failure with a message ready to show to the user.
class AuthFailure implements Exception {
  const AuthFailure(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Firebase Authentication: e-mail/password and Google (spec 4, sécurité).
class AuthService {
  AuthService({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;
  Future<void>? _googleReady;

  User? get currentUser => _auth.currentUser;

  /// Emits on sign-in, sign-out and profile changes (display name).
  Stream<User?> get userChanges => _auth.userChanges();

  Future<void> signIn({required String email, required String password}) => _guard(() => _auth.signInWithEmailAndPassword(email: email.trim(), password: password));

  Future<void> signUp({required String name, required String email, required String password}) => _guard(() async {
    final cred = await _auth.createUserWithEmailAndPassword(email: email.trim(), password: password);
    await cred.user?.updateDisplayName(name.trim());
  });

  Future<void> sendPasswordReset(String email) => _guard(() => _auth.sendPasswordResetEmail(email: email.trim()));

  /// Returns false when the user closed the Google account picker.
  Future<bool> signInWithGoogle() async {
    final google = GoogleSignIn.instance;
    try {
      await (_googleReady ??= google.initialize());
      final account = await google.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) throw const AuthFailure('Google n’a pas renvoyé d’identité. Réessayez.');
      await _guard(() => _auth.signInWithCredential(GoogleAuthProvider.credential(idToken: idToken)));
      return true;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled || e.code == GoogleSignInExceptionCode.interrupted) return false;
      throw AuthFailure('Connexion Google impossible (${e.code.name}). Réessayez.');
    }
  }

  Future<void> signOut() async {
    if (_googleReady != null) await GoogleSignIn.instance.signOut();
    await _auth.signOut();
  }

  Future<T> _guard<T>(Future<T> Function() f) async {
    try {
      return await f();
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_message(e.code));
    }
  }

  static String _message(String code) => switch (code) {
    'invalid-email' => 'Cette adresse e-mail n’est pas valide.',
    'user-disabled' => 'Ce compte a été désactivé.',
    'user-not-found' || 'wrong-password' || 'invalid-credential' => 'E-mail ou mot de passe incorrect.',
    'email-already-in-use' => 'Un compte existe déjà avec cet e-mail. Connectez-vous.',
    'weak-password' => 'Mot de passe trop faible : au moins 6 caractères.',
    'account-exists-with-different-credential' => 'Cet e-mail est déjà utilisé avec une autre méthode de connexion.',
    'too-many-requests' => 'Trop de tentatives. Réessayez dans quelques minutes.',
    'network-request-failed' => 'Pas de connexion Internet. La première connexion nécessite le réseau.',
    'operation-not-allowed' => 'Cette méthode de connexion n’est pas activée.',
    _ => 'Connexion impossible ($code). Réessayez.',
  };
}
