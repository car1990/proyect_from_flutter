import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:products_app/favorites/favorites_repository.dart';
import 'package:products_app/features/products/data/products_remote_datasource.dart';
import 'package:products_app/features/products/domain/product.dart';
import 'package:products_app/features/products/presentation/products_cubit.dart';
import 'package:products_app/features/products/presentation/products_state.dart';


class MockRemote extends Mock implements ProductsRemoteDatasource {}
class MockFavorites extends Mock implements FavoritesRepository {}


List<Product> _readItems(Object s) {
  final d = s as dynamic;

  try {
    final res = d.maybeMap(
      success: (x) => (x.items as List<Product>),
      orElse: () => null,
    );
    if (res != null) return res as List<Product>;
  } catch (_) {}
  try {
    final res = d.maybeWhen(
      success: (List<Product> items, Set<int> favs) => items,
      orElse: () => null,
    );
    if (res != null) return res as List<Product>;
  } catch (_) {}

 
  try { return (d.items as List<Product>); } catch (_) {}
  try { return (d.products as List<Product>); } catch (_) {}
  try { return (d.list as List<Product>); } catch (_) {}
  try { return (d.data as List<Product>); } catch (_) {}

  throw StateError('ProductsState no expone items/products/list/data ni Freezed maybeMap/maybeWhen');
}

Set<int> _readFavs(Object s) {
  final d = s as dynamic;

  try {
    final res = d.maybeMap(
      success: (x) => (x.favorites as Set<int>),
      orElse: () => null,
    );
    if (res != null) return res as Set<int>;
  } catch (_) {}
  try {
    final res = d.maybeWhen(
      success: (List<Product> _, Set<int> favs) => favs,
      orElse: () => null,
    );
    if (res != null) return res as Set<int>;
  } catch (_) {}

  try { return (d.favorites as Set<int>); } catch (_) {}
  try { return (d.favs as Set<int>); } catch (_) {}
  try { return (d.favoriteIds as Set<int>); } catch (_) {}

  throw StateError('ProductsState no expone favorites/favs/favoriteIds ni Freezed maybeMap/maybeWhen');
}

List<Product>? _readOffers(Object s) {
  final d = s as dynamic;

  try {
    final res = d.maybeMap(
      success: (x) => (x.offers as List<Product>?),
      orElse: () => null,
    );
    if (res != null) return res as List<Product>?;
  } catch (_) {}
  try {
    final res = d.maybeWhen(
      success: (List<Product> _, Set<int> __, {List<Product>? offers}) => offers,
      orElse: () => null,
    );
    if (res != null) return res as List<Product>?;
  } catch (_) {}

  try { return (d.offers as List<Product>?); } catch (_) {}
  try { return (d.offerItems as List<Product>?); } catch (_) {}
  try { return (d.promos as List<Product>?); } catch (_) {}

  return null;
}


void main() {
  late MockRemote remote;
  late MockFavorites favorites;

  final items = <Product>[
    Product(id: 1, name: 'Camiseta', description: 'Algodón',  price: 15.5, onOffer: false),
    Product(id: 2, name: 'Zapatos',  description: 'Deportivos', price: 55.0, onOffer: true),
  ];
  final offerItems = <Product>[
    Product(id: 3, name: 'Gorra', description: 'Verano', price: 20.0, onOffer: true),
  ];

  setUp(() {
    remote = MockRemote();
    favorites = MockFavorites();
  });

test('load() emite [loading, success] con items y favorites', () async {
  when(() => remote.fetchAll(onOffer: any(named: 'onOffer')))
      .thenAnswer((_) async => items);
  when(() => favorites.getAll()).thenReturn(<int>{1});

  final cubit = ProductsCubit(remote, favorites);
  final emissions = <ProductsState>[];
  final sub = cubit.stream.listen(emissions.add);

  await cubit.load();
  await Future.microtask(() {}); 

  await sub.cancel();
  await cubit.close();

  expect(emissions.length, 2); 

  final success = emissions.last; 

  expect(_readItems(success).length, 2);
  expect(_readFavs(success).contains(1), isTrue);

  verify(() => remote.fetchAll(onOffer: any(named: 'onOffer'))).called(1);
  verify(() => favorites.getAll()).called(1);
});




  test('load() emite [loading, failure] si falla el remote', () async {
    when(() => remote.fetchAll(onOffer: any(named: 'onOffer'))).thenThrow(
      DioException(
        requestOptions: RequestOptions(path: '/api/products'),
        type: DioExceptionType.unknown,
        error: 'boom',
      ),
    );

    final cubit = ProductsCubit(remote, favorites);
    final emissions = <ProductsState>[];
    final sub = cubit.stream.listen(emissions.add);

    await cubit.load();
    await Future.microtask(() {});

    await sub.cancel();
    await cubit.close();

    expect(emissions.length, 2); 
    final failure = emissions.last;
    final d = failure as dynamic;
    final hasErrorField = (d.error != null && d.error.toString().contains('boom'));
    final inToString = failure.toString().contains('boom');
    expect(hasErrorField || inToString, isTrue);
  });

  test('loadOffers() actualiza offers sobre success existente', () async {
    when(() => remote.fetchAll(onOffer: any(named: 'onOffer')))
        .thenAnswer((_) async => items);
    when(() => favorites.getAll()).thenReturn(<int>{});

    final cubit = ProductsCubit(remote, favorites);
    final emissions = <ProductsState>[];
    final sub = cubit.stream.listen(emissions.add);

    await cubit.load(); 

    when(() => remote.fetchAll(onOffer: true))
        .thenAnswer((_) async => offerItems);

    await cubit.loadOffers();
    await Future.microtask(() {});

    await sub.cancel();
    await cubit.close();

    final updated = emissions.last as dynamic;
    final offers = _readOffers(updated);
    expect(offers, isNotNull);
    expect(offers!.length, 1);
    expect(offers.first.name, 'Gorra');

    verify(() => remote.fetchAll(onOffer: true)).called(1);
  });

  test('toggleFav() actualiza favorites y emite nuevo estado', () async {
  
    when(() => remote.fetchAll(onOffer: any(named: 'onOffer')))
        .thenAnswer((_) async => items);

    final favs = <int>{};

  
    when(() => favorites.getAll()).thenReturn(favs);


    when(() => favorites.toggle(any())).thenAnswer((invocation) {
      final id = invocation.positionalArguments.first as int;
      if (!favs.add(id)) favs.remove(id);
    });

    final cubit = ProductsCubit(remote, favorites);
    final emissions = <ProductsState>[];
    final sub = cubit.stream.listen(emissions.add);

    await cubit.load();   


    cubit.toggleFav(2);

    await Future.microtask(() {});
    await sub.cancel();
    await cubit.close();

    final last = emissions.last as dynamic;
    expect(_readFavs(last).contains(2), isTrue);

    verify(() => favorites.toggle(2)).called(1);
    verify(() => favorites.getAll()).called(greaterThanOrEqualTo(1));
  });
}