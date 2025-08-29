import 'package:bloc/bloc.dart';
import 'package:products_app/favorites/favorites_repository.dart';
import 'package:products_app/features/products/data/products_remote_datasource.dart';
import 'package:products_app/features/products/presentation/products_state.dart';


class ProductsCubit extends Cubit<ProductsState> {
  final ProductsRemoteDatasource remote;
  final FavoritesRepository favorites;
  ProductsCubit(this.remote, this.favorites) : super(ProductsState.loading());

  Future<void> load() async {
    emit(ProductsState.loading());
    try {
      final items = await remote.fetchAll();
      emit(ProductsState.success(items, favorites.getAll()));
    } catch (e) {
      emit(ProductsState.failure(e.toString()));
    }
  }

  Future<void> loadOffers() async {
    try {
      final items = await remote.fetchAll(onOffer: true);
      emit(state.copyWith(offers: items));
    } catch (_) {}
  }

  void toggleFav(int id) {
    favorites.toggle(id);
    emit(state.copyWith(favorites: favorites.getAll()));
  }
}