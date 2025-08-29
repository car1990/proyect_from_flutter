

import 'package:flutter_test/flutter_test.dart';
import 'package:products_app/features/products/domain/product.dart';
import 'package:products_app/features/products/presentation/products_state.dart';

void main() {
  group('ProductsState factories', () {
    test('loading()', () {
      final s = ProductsState.loading();
      expect(s.isLoading, isTrue);
      expect(s.products, isEmpty);
      expect(s.offers, isEmpty);
      expect(s.favorites, isEmpty);
      expect(s.error, isNull);
    });

    test('success(items, favs)', () {
      final items = [
        Product(id: 1, name: 'Camiseta', description: 'Algodón', price: 15.5, onOffer: false),
      ];
      final favs = <int>{1};

      final s = ProductsState.success(items, favs);

      expect(s.isLoading, isFalse);
      expect(s.products, items);
      expect(s.offers, isEmpty);
      expect(s.favorites, favs);
      expect(s.error, isNull);
    });

    test('failure(msg)', () {
      final s = ProductsState.failure('boom');
      expect(s.isLoading, isFalse);
      expect(s.products, isEmpty);
      expect(s.offers, isEmpty);
      expect(s.favorites, isEmpty);
      expect(s.error, 'boom');
    });
  });

  group('copyWith()', () {
    test('actualiza sólo los campos provistos', () {
      final p1 = Product(id: 1, name: 'A', description: 'a', price: 1, onOffer: false);
      final p2 = Product(id: 2, name: 'B', description: 'b', price: 2, onOffer: true);

      final base = ProductsState(
        isLoading: false,
        products: [p1],
        offers: const [],
        favorites: {1},
      );

      final next = base.copyWith(
        isLoading: true,
        products: [p1, p2],
        offers: [p2],
        favorites: {1, 2},
        error: 'oops',
      );

      expect(next.isLoading, isTrue);
      expect(next.products.map((p) => p.id), [1, 2]);
      expect(next.offers.map((p) => p.id), [2]);
      expect(next.favorites, {1, 2});
      expect(next.error, 'oops');

    
      final unchanged = base.copyWith();
      expect(unchanged.isLoading, base.isLoading);
      expect(unchanged.products, base.products);
      expect(unchanged.offers, base.offers);
      expect(unchanged.favorites, base.favorites);
      expect(unchanged.error, base.error);
    });

    test('error: copyWith(error: null) mantiene el error previo (comportamiento actual)', () {
      final base = ProductsState(
        isLoading: false,
        products: const [],
        offers: const [],
        favorites: const <int>{},
        error: 'x',
      );
      final next = base.copyWith(error: null);
 
      expect(next.error, 'x');
    });
  });

  group('Equatable', () {
    test('dos estados con mismas referencias son iguales', () {
      final items = [
        Product(id: 1, name: 'A', description: 'a', price: 1, onOffer: false),
      ];
      final offers = [
        Product(id: 2, name: 'B', description: 'b', price: 2, onOffer: true),
      ];
      final favs = <int>{1};

      final a = ProductsState(
        isLoading: false, products: items, offers: offers, favorites: favs,
      );
      final b = ProductsState(
        isLoading: false, products: items, offers: offers, favorites: favs,
      );

      expect(a, equals(b));        
      expect(a.props, equals(b.props));
    });

    test('cambia cualquier campo -> ya no son iguales', () {
      final items = [
        Product(id: 1, name: 'A', description: 'a', price: 1, onOffer: false),
      ];
      final favs = <int>{1};

      final a = ProductsState(isLoading: false, products: items, offers: const [], favorites: favs);
      final b = ProductsState(isLoading: false, products: items, offers: const [], favorites: {2});

      expect(a == b, isFalse);
    });

    test('ATENCIÓN: listas/sets distintos con mismo contenido no son == por identidad', () {
      final a = ProductsState(
        isLoading: false,
        products: [Product(id: 1, name: 'A', description: 'a', price: 1, onOffer: false)],
        offers: const [],
        favorites: const {1},
      );
      final b = ProductsState(
        isLoading: false,
        products: [Product(id: 1, name: 'A', description: 'a', price: 1, onOffer: false)], 
        offers: const [],
        favorites: const {1},
      );

  
      expect(a == b, isFalse);
    });
  });
}