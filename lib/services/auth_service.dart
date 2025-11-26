import 'package:local_auth/local_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class AuthService {
  final LocalAuthentication auth = LocalAuthentication();

  Future<bool> authenticate() async {
    try {
      final bool canAuthenticateWithBiometrics = await auth.canCheckBiometrics;
      final bool canAuthenticate =
          canAuthenticateWithBiometrics || await auth.isDeviceSupported();

      if (!canAuthenticate) {
        return true; // Fallback or assume authenticated if no hardware support (for demo/sim)
      }

      return await auth.authenticate(
        localizedReason: 'Please authenticate to access your passwords',
      );
    } on PlatformException catch (e) {
      debugPrint("Authentication error: $e");
      return false;
    }
  }
}
