import 'package:flutter_test/flutter_test.dart';
import 'package:products_app/favorites/favorites_port.dart';


class InMemoryFavorites implements FavoritesPort {
  final Set<int> _set = <int>{};

  @override
  Set<int> getAll() => Set.unmodifiable(_set);

  @override
  bool isFav(int id) => _set.contains(id);

  @override
  void toggle(int id) {
    if (!_set.add(id)) {
      _set.remove(id);
    }
  }
}

void main() {
  group('FavoritesPort (contrato)', () {
    late FavoritesPort port;

    setUp(() {
      port = InMemoryFavorites();
    });

    test('inicia vacío', () {
      expect(port.getAll(), isEmpty);
    });

    test('toggle agrega cuando no existe', () {
      port.toggle(10);
      expect(port.isFav(10), isTrue);
      expect(port.getAll(), contains(10));
      expect(port.getAll().length, 1);
    });

    test('toggle elimina cuando ya existe', () {
      port.toggle(7);
      expect(port.isFav(7), isTrue);

      port.toggle(7);
      expect(port.isFav(7), isFalse);
      expect(port.getAll(), isEmpty);
    });

    test('isFav refleja estado', () {
      expect(port.isFav(1), isFalse);
      port.toggle(1);
      expect(port.isFav(1), isTrue);
    });

    test('múltiples ids sin duplicados', () {
      port.toggle(1);
      port.toggle(2);
      port.toggle(3);
      final all = port.getAll();
      expect(all, containsAll(<int>{1, 2, 3}));
      expect(all.length, 3);

      port.toggle(2); 
      final after = port.getAll();
      expect(after, containsAll(<int>{1, 3}));
      expect(after, isNot(contains(2)));
      expect(after.length, 2);
    });
  });
}