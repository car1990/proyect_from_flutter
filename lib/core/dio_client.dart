import 'package:dio/dio.dart';


class DioClient {
  final Dio dio;
  DioClient(String baseUrl)
      : dio = Dio(BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 5),
          receiveTimeout: const Duration(seconds: 20),
          headers: {'Content-Type': 'application/json'},
        )) {
    dio.interceptors.add(LogInterceptor(
      request: true, requestBody: true,
      responseBody: true, error: true,
    ));
  }
}

