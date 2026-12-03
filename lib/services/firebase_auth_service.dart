import 'dart:async';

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
  Completer<void>? _registrationInProgress;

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
  ) async {
    if (_registrationInProgress != null) {
      throw const AuthException('Account creation is already in progress.');
    }
    final registrationCompletion = Completer<void>();
    _registrationInProgress = registrationCompletion;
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
      );
      await _firestore.runTransaction<void>((transaction) async {
        final usernameReference = _usernames.doc(normalizedUsername);
        final usernameSnapshot = await transaction.get(usernameReference);
        if (usernameSnapshot.exists) {
          throw const AuthException('That username is already taken.');
        }
        transaction.set(usernameReference, {
          'uid': firebaseUser.uid,
          'email': user.email,
        });
        transaction.set(_users.doc(firebaseUser.uid), {
          'uid': firebaseUser.uid,
          'name': user.name,
          'username': user.username,
          'usernameLowercase': normalizedUsername,
          'email': user.email,
          'createdAt': FieldValue.serverTimestamp(),
        });
      });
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
        'Registration Firestore error code: ${error.code}; '
        'message: ${error.message}',
      );
      if (createdUser != null) {
        await _rollbackCreatedAccount(createdUser);
      }
      if (error.code == 'permission-denied') {
        throw AuthException(
          'Firestore denied account creation (permission-denied): '
          '${error.message ?? 'No additional details were provided.'} '
          'Check the users and usernames security rules.',
        );
      }
      if (error.code == 'already-exists') {
        throw AuthException(
          'That username is already taken (already-exists): '
          '${error.message ?? 'The username record already exists.'}',
        );
      }
      throw AuthException(
        'Firestore account creation failed (${error.code}): '
        '${error.message ?? _firestoreErrorMessage(error)}',
      );
    } finally {
      if (identical(_registrationInProgress, registrationCompletion)) {
        _registrationInProgress = null;
        registrationCompletion.complete();
      }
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
      return loadOrRepairUser(firebaseUser);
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
      return loadOrRepairUser(firebaseUser);
    } on AuthException {
      rethrow;
    } on firebase_auth.FirebaseAuthException catch (error) {
      throw AuthException(_authErrorMessage(error.code));
    } on FirebaseException catch (error) {
      throw AuthException(_firestoreErrorMessage(error));
    } catch (error) {
      debugPrint('Google sign-in unexpected error: $error');
      throw const AuthException('Google sign-in failed. Please try again.');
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
    } catch (error) {
      debugPrint('Logout unexpected error: $error');
      throw const AuthException('Could not sign out. Please try again.');
    }
  }

  Future<AuthUser> loadOrRepairUser(firebase_auth.User firebaseUser) async {
    final registration = _registrationInProgress;
    if (registration != null && !registration.isCompleted) {
      await registration.future;
    }

    final userDocument = _users.doc(firebaseUser.uid);
    const retryDelays = [
      Duration(milliseconds: 500),
      Duration(seconds: 1),
      Duration(seconds: 2),
    ];
    DocumentSnapshot<Map<String, dynamic>> snapshot;
    for (var attempt = 0; ; attempt++) {
      try {
        snapshot = await userDocument.get();
      } on FirebaseException catch (error) {
        _logFirestoreError('Profile read', error);
        rethrow;
      }
      if (_isCompleteProfile(snapshot.data(), firebaseUser.uid) ||
          attempt == retryDelays.length) {
        break;
      }
      await Future<void>.delayed(retryDelays[attempt]);
    }

    try {
      return await _firestore.runTransaction<AuthUser>((transaction) async {
        final latestSnapshot = await transaction.get(userDocument);
        final latestData = latestSnapshot.data() ?? const <String, dynamic>{};
        if (_isCompleteProfile(latestData, firebaseUser.uid)) {
          return _authUserFromData(latestData, firebaseUser);
        }

        final name =
            _nonEmptyString(latestData['name']) ??
            _nonEmptyString(firebaseUser.displayName) ??
            'VivaPrep User';
        final email =
            _nonEmptyString(latestData['email']) ??
            _nonEmptyString(firebaseUser.email) ??
            '';
        final preferredUsername =
            _validUsername(_nonEmptyString(latestData['username'])) ??
            _usernameFromEmail(email);
        final username = await _reserveRepairUsername(
          transaction,
          firebaseUser.uid,
          email,
          preferredUsername,
        );
        final profile = <String, dynamic>{
          'uid': firebaseUser.uid,
          'name': name,
          'username': username,
          'usernameLowercase': username.toLowerCase(),
          'email': email,
        };
        if (latestData['createdAt'] is! Timestamp) {
          profile['createdAt'] = FieldValue.serverTimestamp();
        }
        transaction.set(userDocument, profile, SetOptions(merge: true));
        return AuthUser(name: name, username: username, email: email);
      });
    } on FirebaseException catch (error) {
      _logFirestoreError('Profile repair', error);
      rethrow;
    } on StateError catch (error) {
      debugPrint('Profile repair StateError: $error');
      throw AuthException('Could not prepare your profile. Please try again.');
    } catch (error) {
      debugPrint('Profile repair unexpected error: $error');
      throw AuthException('Could not prepare your profile. Please try again.');
    }
  }

  bool _isCompleteProfile(Map<String, dynamic>? data, String uid) {
    if (data == null) return false;
    return data['uid'] == uid &&
        _nonEmptyString(data['name']) != null &&
        _validUsername(_nonEmptyString(data['username'])) != null &&
        data['usernameLowercase'] ==
            (data['username'] as String).toLowerCase() &&
        _nonEmptyString(data['email']) != null &&
        data['createdAt'] is Timestamp;
  }

  AuthUser _authUserFromData(
    Map<String, dynamic> data,
    firebase_auth.User firebaseUser,
  ) {
    return AuthUser(
      name:
          _nonEmptyString(data['name']) ??
          _nonEmptyString(firebaseUser.displayName) ??
          'VivaPrep User',
      username: _nonEmptyString(data['username']) ?? '',
      email: _nonEmptyString(data['email']) ?? firebaseUser.email ?? '',
    );
  }

  Future<String> _reserveRepairUsername(
    Transaction transaction,
    String uid,
    String email,
    String preferredUsername,
  ) async {
    final uidPart = uid.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');
    final suffix = uidPart.length > 8 ? uidPart.substring(0, 8) : uidPart;
    final candidates = <String>{
      preferredUsername,
      'student_$suffix',
      for (var index = 1; index <= 5; index++) 'student_${suffix}_$index',
    };

    for (final candidate in candidates) {
      final reference = _usernames.doc(candidate.toLowerCase());
      final reservation = await transaction.get(reference);
      if (!reservation.exists) {
        if (email.isNotEmpty) {
          transaction.set(reference, {'uid': uid, 'email': email});
        }
        return candidate;
      }
      if (reservation.data()?['uid'] == uid) return candidate;
    }
    throw StateError('Could not reserve a unique username for this account.');
  }

  String _usernameFromEmail(String email) {
    final localPart = email.split('@').first.toLowerCase();
    final normalized = localPart
        .replaceAll(RegExp(r'[^a-z0-9_]'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    final value = normalized.length < 3 ? 'student' : normalized;
    return value.length > 20 ? value.substring(0, 20) : value;
  }

  String? _validUsername(String? value) {
    if (value == null || !RegExp(r'^[A-Za-z0-9_]{3,20}$').hasMatch(value)) {
      return null;
    }
    return value;
  }

  String? _nonEmptyString(Object? value) {
    if (value is! String || value.trim().isEmpty) return null;
    return value.trim();
  }

  void _logFirestoreError(String operation, FirebaseException error) {
    debugPrint(
      '$operation FirebaseException [${error.plugin}/${error.code}]: '
      '${error.message}',
    );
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
