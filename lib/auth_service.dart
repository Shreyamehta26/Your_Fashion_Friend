import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Check if user is currently logged in
  static bool get isLoggedIn => _auth.currentUser != null;

  /// Get current user
  static User? get currentUser => _auth.currentUser;

  /// Sign up new user
  // MODIFIED: Returns the User object directly
  static Future<User?> signUp({
    required String email,
    required String password,
  }) async {
    final UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
    // Return the User object which will have null displayName initially
    return userCredential.user;
  }

  /// Log in existing user
  // MODIFIED: Returns the User object directly
  static Future<User?> login({
    required String email,
    required String password,
  }) async {
    final UserCredential userCredential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
    // Return the authenticated User object
    return userCredential.user;
  }

  /// Log out current user
  static Future<void> logout() async {
    await _auth.signOut();
  }

  // NEW: Dedicated method for updating the user's profile details
  static Future<void> updateProfile({
    String? displayName,
    String? photoURL,
  }) async {
    final User? user = _auth.currentUser;
    if (user != null) {
      if (displayName != null) {
        await user.updateDisplayName(displayName);
      }
      if (photoURL != null) {
        await user.updatePhotoURL(photoURL);
      }
      // Reload user to ensure profile changes are immediately available
      await user.reload();
    } else {
      // Throw an error if no user is logged in
      throw FirebaseAuthException(
        code: 'no-current-user',
        message: 'Cannot update profile: no user is currently logged in.',
      );
    }
  }

  /// Listen to authentication state changes
  static Stream<User?> get authStateChanges => _auth.authStateChanges();
}