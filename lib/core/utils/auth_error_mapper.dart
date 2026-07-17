import 'package:firebase_auth/firebase_auth.dart';

/// Translates raw [FirebaseAuthException] codes into short,
/// user-facing copy so screens never have to show a raw error code
/// like "invalid-credential" to a farmer using the app.
class AuthErrorMapper {
  AuthErrorMapper._();

  static String message(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-email':
          return 'That email address looks invalid.';
        case 'user-disabled':
          return 'This account has been disabled. Contact support.';
        case 'user-not-found':
          return 'No account found with this email.';
        case 'wrong-password':
        case 'invalid-credential':
          return 'Incorrect email or password.';
        case 'email-already-in-use':
          return 'An account already exists with this email.';
        case 'weak-password':
          return 'Please choose a stronger password (6+ characters).';
        case 'too-many-requests':
          return 'Too many attempts. Please try again in a moment.';
        case 'network-request-failed':
          return 'No internet connection. Please check your network.';
        case 'requires-recent-login':
          return 'Please log in again to continue.';
        case 'operation-not-allowed':
          return 'This sign-in method is currently disabled.';
        default:
          return error.message ?? 'Something went wrong. Please try again.';
      }
    }
    return 'Something went wrong. Please try again.';
  }
}
