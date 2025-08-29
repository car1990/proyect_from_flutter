import 'package:dio/dio.dart';
import '../../products/domain/product.dart';

class ProductsRemoteDatasource {
  final Dio dio;
  ProductsRemoteDatasource(this.dio);

  Future<List<Product>> fetchAll({bool? onOffer}) async {
    final r = await dio.get(
      '/api/products',
      queryParameters: { if (onOffer == true) 'onOffer': true },
    );

    if (r.statusCode != 200) {
      throw DioException(
        requestOptions: r.requestOptions,
        response: r,
        error: 'HTTP ${r.statusCode}',
        type: DioExceptionType.badResponse,
      );
    }

    final data = r.data as List;
    return data.map((e) => Product.fromJson(e)).toList();
  }
}

