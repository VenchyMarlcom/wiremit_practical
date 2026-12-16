import 'package:local_auth/local_auth.dart';

abstract interface class DeviceAuth {
  Future<bool> confirm(String reason);
}

class LocalDeviceAuth implements DeviceAuth {
  const LocalDeviceAuth();

  @override
  Future<bool> confirm(String reason) async {
    try {
      return await LocalAuthentication().authenticate(localizedReason: reason);
    } on Exception {
      
      return false;
    }
  }
}
