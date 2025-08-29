import 'package:flutter_test/flutter_test.dart';
import 'package:products_app/features/products/domain/product.dart';

void main() {
  group('Product model', () {
    test('fromJson parsea todos los campos (price double)', () {
      final p = Product.fromJson({
        'id': 1,
        'name': 'Camiseta',
        'description': 'Algodón',
        'price': 15.5, 
        'onOffer': true,
      });

      expect(p.id, 1);
      expect(p.name, 'Camiseta');
      expect(p.description, 'Algodón');
      expect(p.price, 15.5);
      expect(p.onOffer, isTrue);
    });

    test('fromJson convierte price int -> double', () {
      final p = Product.fromJson({
        'id': 2,
        'name': 'Zapatos',
        'description': 'Deportivos',
        'price': 55,    
        'onOffer': false,
      });

      expect(p.price, 55.0); 
      expect(p.onOffer, isFalse);
    });

    test('fromJson usa onOffer=false si falta la clave', () {
      final p = Product.fromJson({
        'id': 3,
        'name': 'Pantalón',
        'description': 'Jean',
        'price': 120.0,
      });

      expect(p.onOffer, isFalse);
    });

    test('fromJson usa onOffer=false si viene null', () {
      final p = Product.fromJson({
        'id': 4,
        'name': 'Gorra',
        'description': 'Verano',
        'price': 20.0,
        'onOffer': null,
      });

      expect(p.onOffer, isFalse);
    });

    test('toJson devuelve el mapa esperado', () {
      final p = Product(
        id: 10,
        name: 'Bufanda',
        description: 'Lana',
        price: 30.0,
        onOffer: true,
      );

      expect(p.toJson(), {
        'id': 10,
        'name': 'Bufanda',
        'description': 'Lana',
        'price': 30.0,
        'onOffer': true,
      });
    });

    test('round-trip fromJson(toJson(x)) conserva los valores', () {
      final original = Product(
        id: 99,
        name: 'Guantes',
        description: 'Cuero',
        price: 49.99,
        onOffer: false,
      );

      final round = Product.fromJson(original.toJson());

      expect(round.id, original.id);
      expect(round.name, original.name);
      expect(round.description, original.description);
      expect(round.price, original.price);
      expect(round.onOffer, original.onOffer);
    });

    test('fromJson lanza si price no es num (p.ej. String)', () {
      expect(
        () => Product.fromJson({
          'id': 5,
          'name': 'Cinturón',
          'description': 'Cuero',
          'price': '15.5',
          'onOffer': true,
        }),
        throwsA(anyOf(isA<TypeError>(), isA<Error>())),
      );
    });

    test('fromJson lanza si faltan required (p.ej. id)', () {
      expect(
        () => Product.fromJson({
          'name': 'Sombrero',
          'description': 'Paja',
          'price': 12.0,
          'onOffer': false,
        }),
        throwsA(anyOf(isA<TypeError>(), isA<Error>())),
      );
    });
  });
}

