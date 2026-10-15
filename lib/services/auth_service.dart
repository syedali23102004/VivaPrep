/// User information returned by the mock authentication service.
class AuthUser {
  const AuthUser({
    required this.name,
    required this.username,
    required this.email,
    required this.role,
  });

  final String name;
  final String username;
  final String email;
  final String role;
}

/// Authentication contract used by the app screens.
abstract class AuthService {
  Future<AuthUser> login(String identifier, String password);

  Future<void> sendPasswordReset(String email);

  Future<bool> isUsernameAvailable(String username);

  Future<AuthUser> register(
    String name,
    String username,
    String email,
    String password,
    String role,
  );

  Future<AuthUser> signInWithGoogle();

  Future<void> logout();
}

/// In-memory implementation for trying the authentication flow without a backend.
class MockAuthService implements AuthService {
  MockAuthService();

  static final MockAuthService instance = MockAuthService();
  static const Duration _mockDelay = Duration(milliseconds: 1500);

  final Map<String, _StoredUser> _usersByUsername = {};
  final Map<String, _StoredUser> _usersByEmail = {};

  @override
  Future<AuthUser> login(String identifier, String password) async {
    await Future<void>.delayed(_mockDelay);
    final normalized = identifier.trim().toLowerCase();
    final user = normalized.contains('@')
        ? _usersByEmail[normalized]
        : _usersByUsername[normalized];
    if (user == null || user.password != password) {
      throw const AuthException('Incorrect username/email or password.');
    }
    return user.toAuthUser();
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    await Future<void>.delayed(_mockDelay);
  }

  @override
  Future<bool> isUsernameAvailable(String username) async {
    await Future<void>.delayed(_mockDelay);
    return !_usersByUsername.containsKey(username.trim().toLowerCase());
  }

  @override
  Future<AuthUser> register(
    String name,
    String username,
    String email,
    String password,
    String role,
  ) async {
    await Future<void>.delayed(_mockDelay);
    // TODO: replace with Firebase/real API.
    final normalizedUsername = username.trim().toLowerCase();
    final normalizedEmail = email.trim().toLowerCase();
    if (_usersByUsername.containsKey(normalizedUsername)) {
      throw const AuthException('That username is already registered.');
    }
    if (_usersByEmail.containsKey(normalizedEmail)) {
      throw const AuthException('That email is already registered.');
    }

    final user = _StoredUser(
      name: name.trim(),
      username: username.trim(),
      email: normalizedEmail,
      password: password,
      role: role,
    );
    _usersByUsername[normalizedUsername] = user;
    _usersByEmail[normalizedEmail] = user;
    return user.toAuthUser();
  }

  @override
  Future<AuthUser> signInWithGoogle() async {
    await Future<void>.delayed(_mockDelay);
    // TODO: replace with Firebase/real API.
    return const AuthUser(
      name: 'Google User',
      username: 'google_user',
      email: 'google@example.com',
      role: 'Student',
    );
  }

  @override
  Future<void> logout() async {}
}

/// A user-facing authentication failure.
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

class _StoredUser {
  const _StoredUser({
    required this.name,
    required this.username,
    required this.email,
    required this.password,
    required this.role,
  });

  final String name;
  final String username;
  final String email;
  final String password;
  final String role;

  AuthUser toAuthUser() =>
      AuthUser(name: name, username: username, email: email, role: role);
}
