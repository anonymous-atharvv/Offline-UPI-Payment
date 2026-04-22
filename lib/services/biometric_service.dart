import 'package:local_auth/local_auth.dart';
import 'package:logger/logger.dart';

class BiometricService {
  static final _auth = LocalAuthentication();
  static final _log = Logger();

  static Future<bool> isAvailable() async {
    try {
      final canCheck = await _auth.canCheckBiometrics;
      final isSupported = await _auth.isDeviceSupported();
      return canCheck && isSupported;
    } catch (e) {
      _log.e('Biometric availability check failed', error: e);
      return false;
    }
  }

  static Future<List<BiometricType>> availableTypes() async {
    try {
      return await _auth.getAvailableBiometrics();
    } catch (_) {
      return [];
    }
  }

  static Future<bool> authenticate({String reason = 'Authenticate to pay'}) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
          sensitiveTransaction: true,
          useErrorDialogs: true,
        ),
      );
    } catch (e) {
      _log.e('Biometric auth failed', error: e);
      return false;
    }
  }
}
