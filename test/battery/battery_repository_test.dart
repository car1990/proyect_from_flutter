import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:products_app/battery/battery_repository.dart';



void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel channel = MethodChannel('com.example.battery');
  late BatteryRepository repo;

  setUp(() {
    repo = BatteryRepository();
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  group('BatteryRepository.getBatteryLevel', () {
    test('retorna el nivel cuando la plataforma responde con un int', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
        expect(call.method, 'getBatteryLevel');
        return 87;
      });

      final result = await repo.getBatteryLevel();
      expect(result, 87);
    });

    test('retorna -1 cuando la plataforma lanza PlatformException', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
        throw  PlatformException(code: 'UNAVAILABLE', message: 'no battery');
      });

      final result = await repo.getBatteryLevel();
      expect(result, -1);
    });

    test('retorna -1 cuando la plataforma responde null', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
        return null;
      });

      final result = await repo.getBatteryLevel();
      expect(result, -1);
    });
  });
}
