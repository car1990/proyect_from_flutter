import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:products_app/features/products/data/products_remote_datasource.dart';
import 'package:products_app/features/products/domain/product.dart' as domain;



class MockDio extends Mock implements Dio {}

void main() {
  late MockDio dio;
  late ProductsRemoteDatasource ds;

  setUpAll(() {
    registerFallbackValue(<String, dynamic>{});
  });

  setUp(() {
    dio = MockDio();
    ds = ProductsRemoteDatasource(dio);
  });

  test('retorna List<Product> cuando status 200', () async {
    final fakeJson = [
      {"id": 1, "name": "Camiseta", "description": "Algodón", "price": 15.5, "onOffer": false},
      {"id": 2, "name": "Zapatos", "description": "Deportivos", "price": 55.0, "onOffer": true},
    ];

    when(() => dio.get(
          '/api/products',
          queryParameters: any<Map<String, dynamic>>(named: 'queryParameters'),
        )).thenAnswer((_) async => Response<dynamic>(
              data: fakeJson,
              statusCode: 200,
              requestOptions: RequestOptions(path: '/api/products'),
            ));

    final result = await ds.fetchAll();

    expect(result, isA<List<domain.Product>>());
    expect(result, hasLength(2));
    expect(result.first.name, 'Camiseta');
  });
}
