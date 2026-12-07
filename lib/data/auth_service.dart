import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../app/format.dart';
import '../l10n/l10n.dart';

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

  /// The reset e-mail is written in the app language.
  Future<void> sendPasswordReset(String email) => _guard(() async {
    await _auth.setLanguageCode(AppFormat.lang);
    await _auth.sendPasswordResetEmail(email: email.trim());
  });

  /// Returns false when the user closed the Google account picker.
  Future<bool> signInWithGoogle() async {
    final google = GoogleSignIn.instance;
    try {
      await (_googleReady ??= google.initialize());
      final account = await google.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) throw AuthFailure(tr.authGoogleNoIdentity);
      await _guard(() => _auth.signInWithCredential(GoogleAuthProvider.credential(idToken: idToken)));
      return true;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled || e.code == GoogleSignInExceptionCode.interrupted) return false;
      throw AuthFailure(tr.authGoogleFailed(e.code.name));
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
    'invalid-email' => tr.authInvalidEmail,
    'user-disabled' => tr.authUserDisabled,
    'user-not-found' || 'wrong-password' || 'invalid-credential' => tr.authWrongCredentials,
    'email-already-in-use' => tr.authEmailInUse,
    'weak-password' => tr.authWeakPassword,
    'account-exists-with-different-credential' => tr.authOtherMethod,
    'too-many-requests' => tr.authTooMany,
    'network-request-failed' => tr.authNetwork,
    'operation-not-allowed' => tr.authNotEnabled,
    _ => tr.authUnknown(code),
  };
}
