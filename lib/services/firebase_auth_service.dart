import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'auth_service.dart';

/// Firebase Authentication and Firestore implementation of the app auth flow.
class FirebaseAuthService implements AuthService {
  FirebaseAuthService({
    firebase_auth.FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    GoogleSignIn? googleSignIn,
  }) : _auth = auth ?? firebase_auth.FirebaseAuth.instance,
       _firestore = firestore ?? FirebaseFirestore.instance,
       _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  static final FirebaseAuthService instance = FirebaseAuthService();
  static const String _usersCollection = 'users';
  static const String _usernamesCollection = 'usernames';

  final firebase_auth.FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final GoogleSignIn _googleSignIn;
  Future<void>? _googleSignInInitialization;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection(_usersCollection);

  CollectionReference<Map<String, dynamic>> get _usernames =>
      _firestore.collection(_usernamesCollection);

  @override
  Future<bool> isUsernameAvailable(String username) async {
    final normalizedUsername = username.trim().toLowerCase();
    try {
      final snapshot = await _usernames.doc(normalizedUsername).get();
      return !snapshot.exists;
    } on FirebaseException catch (error) {
      debugPrint(
        'Username availability FirebaseException '
        '[${error.plugin}/${error.code}]: ${error.message}',
      );
      throw AuthException(_firestoreErrorMessage(error));
    }
  }

  @override
  Future<AuthUser> register(
    String name,
    String username,
    String email,
    String password,
    String role,
  ) async {
    final normalizedUsername = username.trim().toLowerCase();
    final normalizedEmail = email.trim().toLowerCase();
    firebase_auth.User? createdUser;
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: normalizedEmail,
        password: password,
      );
      final firebaseUser = credential.user;
      if (firebaseUser == null) {
        throw const AuthException('Could not create your account. Try again.');
      }
      createdUser = firebaseUser;
      await firebaseUser.updateDisplayName(name.trim());

      final user = AuthUser(
        name: name.trim(),
        username: username.trim(),
        email: firebaseUser.email?.trim().toLowerCase() ?? normalizedEmail,
        role: role,
      );
      final batch = _firestore.batch();
      batch.set(_usernames.doc(normalizedUsername), {
        'uid': firebaseUser.uid,
        'email': user.email,
      });
      batch.set(_users.doc(firebaseUser.uid), {
        'uid': firebaseUser.uid,
        'name': user.name,
        'username': user.username,
        'usernameLowercase': normalizedUsername,
        'email': user.email,
        'role': user.role,
      });
      await batch.commit();
      return user;
    } on AuthException {
      if (createdUser != null) {
        await _rollbackCreatedAccount(createdUser);
      }
      rethrow;
    } on firebase_auth.FirebaseAuthException catch (error) {
      debugPrint(
        'Registration FirebaseAuthException [${error.code}]: ${error.message}',
      );
      if (createdUser != null) {
        await _rollbackCreatedAccount(createdUser);
      }
      throw AuthException(_authErrorMessage(error.code));
    } on FirebaseException catch (error) {
      debugPrint(
        'Registration FirebaseException [${error.plugin}/${error.code}]: '
        '${error.message}',
      );
      if (createdUser != null) {
        await _rollbackCreatedAccount(createdUser);
      }
      if (error.code == 'permission-denied' || error.code == 'already-exists') {
        throw const AuthException(
          'That username may already be taken, or Firestore denied account '
          'creation. Check the username and Firestore security rules.',
        );
      }
      throw AuthException(_firestoreErrorMessage(error));
    }
  }

  @override
  Future<AuthUser> login(String identifier, String password) async {
    try {
      final trimmedIdentifier = identifier.trim();
      var email = trimmedIdentifier.toLowerCase();
      if (!trimmedIdentifier.contains('@')) {
        final usernameSnapshot = await _usernames
            .doc(trimmedIdentifier.toLowerCase())
            .get();
        final mappedEmail = usernameSnapshot.data()?['email'];
        if (!usernameSnapshot.exists ||
            mappedEmail is! String ||
            mappedEmail.trim().isEmpty) {
          throw const AuthException('Incorrect username/email or password.');
        }
        email = mappedEmail.trim().toLowerCase();
      }
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final firebaseUser = credential.user;
      if (firebaseUser == null) {
        throw const AuthException('Could not sign in. Please try again.');
      }
      return _loadOrCreateUser(firebaseUser);
    } on AuthException {
      rethrow;
    } on firebase_auth.FirebaseAuthException catch (error) {
      debugPrint(
        'Login FirebaseAuthException [${error.code}]: ${error.message}',
      );
      throw AuthException(_authErrorMessage(error.code));
    } on FirebaseException catch (error) {
      debugPrint(
        'Login FirebaseException [${error.plugin}/${error.code}]: '
        '${error.message}',
      );
      throw AuthException(_firestoreErrorMessage(error));
    }
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on firebase_auth.FirebaseAuthException catch (error) {
      debugPrint(
        'Password reset FirebaseAuthException [${error.code}]: ${error.message}',
      );
      throw AuthException(switch (error.code) {
        'invalid-email' => 'Enter a valid email address.',
        'too-many-requests' =>
          'Too many attempts. Please wait a while before trying again.',
        'network-request-failed' =>
          'Network error. Check your connection and try again.',
        _ => 'Could not send a password reset email. Please try again.',
      });
    }
  }

  Future<void> _rollbackCreatedAccount(firebase_auth.User user) async {
    try {
      await user.delete();
    } on firebase_auth.FirebaseAuthException catch (error) {
      debugPrint(
        'Registration rollback FirebaseAuthException '
        '[${error.code}]: ${error.message}',
      );
    }
  }

  @override
  Future<AuthUser> signInWithGoogle() async {
    try {
      firebase_auth.UserCredential credential;
      if (kIsWeb) {
        credential = await _auth.signInWithPopup(
          firebase_auth.GoogleAuthProvider(),
        );
      } else {
        _googleSignInInitialization ??= _googleSignIn.initialize(
          serverClientId:
              '272460261662-lctbr7m56gvf50896mn3edqr2r8ig5hr.apps.googleusercontent.com',
        );
        await _googleSignInInitialization;
        final googleUser = await _googleSignIn.authenticate();
        final googleAuthentication = googleUser.authentication;
        final oauthCredential = firebase_auth.GoogleAuthProvider.credential(
          idToken: googleAuthentication.idToken,
        );
        credential = await _auth.signInWithCredential(oauthCredential);
      }

      final firebaseUser = credential.user;
      if (firebaseUser == null) {
        throw const AuthException('Google sign-in did not return an account.');
      }
      return _loadOrCreateUser(firebaseUser);
    } on AuthException {
      rethrow;
    } on firebase_auth.FirebaseAuthException catch (error) {
      throw AuthException(_authErrorMessage(error.code));
    } on FirebaseException catch (error) {
      throw AuthException(_firestoreErrorMessage(error));
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _auth.signOut();
      if (!kIsWeb && _googleSignIn.supportsAuthenticate()) {
        await _googleSignIn.signOut();
      }
    } on firebase_auth.FirebaseAuthException catch (error) {
      throw AuthException(_authErrorMessage(error.code));
    } on FirebaseException catch (error) {
      throw AuthException(_firestoreErrorMessage(error));
    }
  }

  Future<AuthUser> _loadOrCreateUser(firebase_auth.User firebaseUser) async {
    final userDocument = _users.doc(firebaseUser.uid);
    final snapshot = await userDocument.get();
    if (snapshot.exists) {
      final data = snapshot.data()!;
      return AuthUser(
        name:
            (data['name'] as String?) ??
            firebaseUser.displayName ??
            'VivaPrep User',
        username: (data['username'] as String?) ?? '',
        email: (data['email'] as String?) ?? firebaseUser.email ?? '',
        role: (data['role'] as String?) ?? 'Student',
      );
    }

    final name = firebaseUser.displayName?.trim().isNotEmpty == true
        ? firebaseUser.displayName!.trim()
        : 'Google User';
    final email = firebaseUser.email?.trim().toLowerCase() ?? '';
    final username = 'google_${firebaseUser.uid.substring(0, 8)}';
    final user = AuthUser(
      name: name,
      username: username,
      email: email,
      role: 'Student',
    );
    final batch = _firestore.batch();
    batch.set(_usernames.doc(username.toLowerCase()), {
      'uid': firebaseUser.uid,
      'email': user.email,
    });
    batch.set(userDocument, {
      'uid': firebaseUser.uid,
      'name': user.name,
      'username': user.username,
      'usernameLowercase': user.username.toLowerCase(),
      'email': user.email,
      'role': user.role,
    });
    await batch.commit();
    return user;
  }

  String _authErrorMessage(String code) => switch (code) {
    'user-not-found' ||
    'wrong-password' ||
    'invalid-credential' => 'Incorrect username/email or password.',
    'email-already-in-use' => 'That email is already registered.',
    'weak-password' => 'Choose a stronger password (at least 6 characters).',
    'network-request-failed' =>
      'Network error. Check your internet connection and try again.',
    'account-exists-with-different-credential' =>
      'An account already exists with this email using a different sign-in method.',
    'popup-closed-by-user' => 'Google sign-in was cancelled.',
    _ => 'Authentication failed. Please try again.',
  };

  String _firestoreErrorMessage(FirebaseException error) {
    if (error.code == 'unavailable' || error.code == 'network-request-failed') {
      return 'Network error. Check your internet connection and try again.';
    }
    if (error.code == 'permission-denied') {
      return 'Access was denied. Check your Firestore security rules.';
    }
    return 'Could not save or load your account. Please try again.';
  }
}
