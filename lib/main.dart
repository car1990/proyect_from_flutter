import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:products_app/config.dart/config.dart';
import 'core/dio_client.dart';
import 'features/products/data/products_remote_datasource.dart';
import 'favorites/favorites_repository.dart';
import 'features/products/presentation/products_cubit.dart';
import 'features/products/presentation/products_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final favs = await FavoritesRepository.init();

  final dio = DioClient(AppConfig.baseUrl).dio;
  final remote = ProductsRemoteDatasource(dio);

  runApp(MyApp(remote: remote, favorites: favs));
}
class MyApp extends StatelessWidget {
  final ProductsRemoteDatasource remote;
  final FavoritesRepository favorites;
  const MyApp({super.key, required this.remote, required this.favorites});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Products',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.blue,   
          foregroundColor: Colors.white,  
        ),
      ),
      home: BlocProvider(
        create: (_) => ProductsCubit(remote, favorites),
        child: const ProductsPage(),
      ),
    );
  }
}
