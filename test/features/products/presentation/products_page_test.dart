import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:products_app/favorites/favorites_repository.dart';
import 'package:products_app/features/products/data/products_remote_datasource.dart';
import 'package:products_app/features/products/domain/product.dart';
import 'package:products_app/features/products/presentation/products_cubit.dart';
import 'package:products_app/features/products/presentation/products_page.dart';




class MockRemote extends Mock implements ProductsRemoteDatasource {}
class MockFavorites extends Mock implements FavoritesRepository {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockRemote remote;
  late MockFavorites favorites;

  final products = <Product>[
    Product(id: 1, name: 'Camiseta', description: 'Algodón',  price: 15.5, onOffer: false),
    Product(id: 2, name: 'Zapatos',  description: 'Deportivos', price: 55.0, onOffer: true),
  ];
  final offers = <Product>[
    Product(id: 3, name: 'Gorra', description: 'Verano', price: 20.0, onOffer: true),
  ];


  void _mockFlagsAsset({required bool showOffers}) {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMessageHandler('flutter/assets', (ByteData? message) async {
      final requested = const StringCodec().decodeMessage(message);
      if (requested == 'assets/flags/flags.json') {
        final bytes = Uint8List.fromList(
          utf8.encode(json.encode({'showOffers': showOffers})),
        );
        return ByteData.view(bytes.buffer);
      }
      return null;
    });
  }

 
  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler('flutter/assets', null);
  });

  setUp(() {
    remote = MockRemote();
    favorites = MockFavorites();
  });

  Widget _wrap(ProductsCubit cubit) {
    return MaterialApp(
      home: BlocProvider.value(
        value: cubit,
        child: const ProductsPage(),
      ),
    );
  }

  testWidgets('muestra loading y luego lista de productos (sin ofertas)',
      (tester) async {
 
    when(() => remote.fetchAll(onOffer: any(named: 'onOffer')))
        .thenAnswer((_) async => products);

 
    final favs = <int>{2}; 
    when(() => favorites.getAll()).thenReturn(favs);
    when(() => favorites.toggle(any())).thenAnswer((invocation) {
      final id = invocation.positionalArguments.first as int;
      if (!favs.add(id)) favs.remove(id);
    });

 
    _mockFlagsAsset(showOffers: false);

    final cubit = ProductsCubit(remote, favorites);

    await tester.pumpWidget(_wrap(cubit));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

 
    await tester.pumpAndSettle();


    expect(find.text('Camiseta'), findsOneWidget);
    expect(find.text('Zapatos'), findsOneWidget);


    expect(find.text('Ofertas'), findsNothing);

   
    final camisetaTile = find.widgetWithText(ListTile, 'Camiseta');
    final favBtn = find.descendant(
      of: camisetaTile,
      matching: find.byType(IconButton),
    );
    await tester.tap(favBtn);
    await tester.pumpAndSettle();


    verify(() => favorites.toggle(1)).called(1);
  });

  testWidgets('cuando showOffers=true muestra sección Ofertas y carga ofertas',
      (tester) async {
  
    when(() => remote.fetchAll(onOffer: any(named: 'onOffer')))
        .thenAnswer((inv) async {
      final onOffer = inv.namedArguments[#onOffer] as bool?;
      if (onOffer == true) return offers;
      return products;
    });

    when(() => favorites.getAll()).thenReturn(<int>{});


    _mockFlagsAsset(showOffers: true);

    final cubit = ProductsCubit(remote, favorites);
    await tester.pumpWidget(_wrap(cubit));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();

    expect(find.text('Camiseta'), findsOneWidget);
    expect(find.text('Zapatos'), findsOneWidget);

   
    expect(find.text('Ofertas'), findsOneWidget);
    expect(find.text('Gorra'), findsOneWidget);


    verify(() => remote.fetchAll(onOffer: true)).called(greaterThanOrEqualTo(1));
  });

  testWidgets('muestra error cuando load() falla', (tester) async {
    when(() => remote.fetchAll(onOffer: any(named: 'onOffer'))).thenThrow(
      DioException(
        requestOptions: RequestOptions(path: '/api/products'),
        type: DioExceptionType.badResponse,
        error: 'boom',
      ),
    );
    when(() => favorites.getAll()).thenReturn(<int>{});


    _mockFlagsAsset(showOffers: false);

    final cubit = ProductsCubit(remote, favorites);
    await tester.pumpWidget(_wrap(cubit));

    await tester.pumpAndSettle();

    expect(find.textContaining('Error:'), findsOneWidget);
  });

  testWidgets('botón "Leer" batería muestra SnackBar con porcentaje',
      (tester) async {

    when(() => remote.fetchAll(onOffer: any(named: 'onOffer')))
        .thenAnswer((_) async => products);
    when(() => favorites.getAll()).thenReturn(<int>{});

   
    _mockFlagsAsset(showOffers: false);

   
    const channel = MethodChannel('com.example.battery');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall call) async {
      if (call.method == 'getBatteryLevel') return 87;
      return null;
    });

    final cubit = ProductsCubit(remote, favorites);
    await tester.pumpWidget(_wrap(cubit));
    await tester.pumpAndSettle();

  
    final leerBtn = find.widgetWithText(ElevatedButton, 'Leer');
    expect(leerBtn, findsOneWidget);

    await tester.tap(leerBtn);
    await tester.pump(); 

    expect(find.text('Batería: 87%'), findsOneWidget);

  
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });
}