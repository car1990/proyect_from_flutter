import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:products_app/features_flags/feature_flags_repository.dart';


void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const assetKey = 'assets/flags/flags.json';
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  Future<void> _setFlagsContent(String? jsonText) async {
    messenger.setMockMessageHandler('flutter/assets', null);
    messenger.setMockMessageHandler('flutter/assets', (ByteData? message) async {
      final requested = const StringCodec().decodeMessage(message);
      if (requested == assetKey && jsonText != null) {
        final bytes = Uint8List.fromList(utf8.encode(jsonText));
        return ByteData.view(bytes.buffer);
      }
      return null; 
    });
  }

  tearDown(() {
    messenger.setMockMessageHandler('flutter/assets', null);
  });

  test('true', () async {
    await _setFlagsContent('{"showOffers": true}');
    final f = await FeatureFlagsRepository().load();
    expect(f.showOffers, isTrue);
  });

  test('false', () async {
    await _setFlagsContent('{"showOffers": false}');
    final f = await FeatureFlagsRepository().load();
    expect(f.showOffers, isFalse); 
  });

  test('falta o null => false', () async {
    await _setFlagsContent('{"otra": 1}');
    expect((await FeatureFlagsRepository().load()).showOffers, isFalse);
    await _setFlagsContent('{"showOffers": null}');
    expect((await FeatureFlagsRepository().load()).showOffers, isFalse);
  });

  test('JSON inválido => FormatException', () async {
    await _setFlagsContent('{no-json}');
    expect(FeatureFlagsRepository().load, throwsA(isA<FormatException>()));
  });

  test('asset inexistente => FlutterError', () async {
    await _setFlagsContent(null);
    expect(FeatureFlagsRepository().load, throwsA(isA<FlutterError>()));
  });
}