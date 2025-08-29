
import 'package:flutter_test/flutter_test.dart';
import 'package:products_app/config.dart/config.dart';

void main() {
  test('AppConfig.baseUrl toma el valor compilado', () {
    
    const expectedDefault = 'http://192.168.1.2:8081';

   
    expect(AppConfig.baseUrl, expectedDefault);

    
  });
}
