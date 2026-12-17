import 'package:local_auth/local_auth.dart';

/// The phone's own unlock: fingerprint (or face), and its screen lock as a
/// fallback. Wrapped so tests can swap in a fake.
class Biometrics {
  const Biometrics();

  static final _auth = LocalAuthentication();

  /// Whether a fingerprint (or face) is set up on this phone.
  Future<bool> available() async {
    try {
      return await _auth.canCheckBiometrics && (await _auth.getAvailableBiometrics()).isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  /// Whether the phone has a screen lock (PIN, pattern, password or fingerprint).
  Future<bool> phoneLockAvailable() async {
    try {
      return await _auth.isDeviceSupported();
    } catch (_) {
      return false;
    }
  }

  /// Shows the phone's unlock prompt. With [biometricOnly] off, the phone's
  /// PIN or pattern is accepted too. Returns false if cancelled or failed.
  Future<bool> authenticate(String reason, {required bool biometricOnly}) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: biometricOnly,
        persistAcrossBackgrounding: true,
      );
    } catch (_) {
      return false;
    }
  }
}
