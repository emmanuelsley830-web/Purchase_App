import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import '../../../data/database/app_database.dart';
import '../../../providers/database_provider.dart';

final localAuthProvider = Provider<LocalAuthentication>(
  (_) => LocalAuthentication(),
);

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(
    ref.watch(localAuthProvider),
    ref.watch(databaseProvider),
  );
});

class AuthState {
  final bool isAuthenticated;
  final bool isLoading;
  final String? error;
  const AuthState({
    this.isAuthenticated = false,
    this.isLoading = false,
    this.error,
  });
  AuthState copyWith({bool? isAuthenticated, bool? isLoading, String? error}) =>
      AuthState(
        isAuthenticated: isAuthenticated ?? this.isAuthenticated,
        isLoading: isLoading ?? this.isLoading,
        error: error,
      );
}

class AuthNotifier extends StateNotifier<AuthState> {
  final LocalAuthentication _auth;
  final AppDatabase _db;

  AuthNotifier(this._auth, this._db) : super(const AuthState());

  Future<void> authenticate() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final canAuth = await _auth.canCheckBiometrics;
      final isDeviceSupported = await _auth.isDeviceSupported();

      if (!canAuth && !isDeviceSupported) {
        await _log('Auth failed: device not supported');
        state = state.copyWith(
          isLoading: false,
          error: 'Biometric authentication not available on this device.',
        );
        return;
      }

      final authenticated = await _auth.authenticate(
        localizedReason: 'Authenticate to access AutoKabely Purchase',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: false,
        ),
      );

      if (authenticated) {
        await _log('Auth success');
        state = state.copyWith(isAuthenticated: true, isLoading: false);
      } else {
        await _log('Auth failed: user cancelled');
        state = state.copyWith(
          isLoading: false,
          error: 'Authentication failed. Please try again.',
        );
      }
    } catch (e) {
      await _log('Auth error: $e');
      state = state.copyWith(
        isLoading: false,
        error: 'Authentication error: ${e.toString()}',
      );
    }
  }

  Future<void> _log(String action) async {
    await _db.logsDao.insertLog(action: action, entityType: 'auth');
  }
}