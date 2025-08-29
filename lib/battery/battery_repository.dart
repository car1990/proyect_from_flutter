import 'package:flutter/services.dart';

class BatteryRepository {
  static const _channel = MethodChannel('com.example.battery');

  Future<int> getBatteryLevel() async {
    try {
      final level = await _channel.invokeMethod<int>('getBatteryLevel');
      return level ?? -1;
    } on PlatformException {
      return -1;
    }
  }
}
