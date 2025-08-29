import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:products_app/core/dio_client.dart';



void main() {
  group('DioClient', () {
    test('configura BaseOptions correctamente', () {
      const baseUrl = 'https://api.example.com';
      final client = DioClient(baseUrl);

      expect(client.dio.options.baseUrl, baseUrl);
      expect(client.dio.options.connectTimeout, const Duration(seconds: 5));
      expect(client.dio.options.receiveTimeout, const Duration(seconds: 20));

    
      expect(client.dio.options.headers['Content-Type'], 'application/json');
    });

    test('agrega LogInterceptor con flags de log esperados', () {
      final client = DioClient('https://api.example.com');

      final interceptors = client.dio.interceptors;
      final log = interceptors.firstWhere(
        (i) => i is LogInterceptor,
        orElse: () => throw StateError('No se encontró LogInterceptor'),
      ) as LogInterceptor;

   
      expect(log.request, isTrue);
      expect(log.requestBody, isTrue);
      expect(log.responseBody, isTrue);
      expect(log.error, isTrue);
    });
  });
}

