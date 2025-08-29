

import 'package:equatable/equatable.dart';
import 'package:products_app/features/products/domain/product.dart';

class ProductsState extends Equatable {
  final bool isLoading;
  final List<Product> products;
  final List<Product> offers;
  final Set<int> favorites;
  final String? error;

  const ProductsState({
    required this.isLoading,
    required this.products,
    required this.offers,
    required this.favorites,
    this.error,
  });

  factory ProductsState.loading() =>
      const ProductsState(isLoading: true, products: [], offers: [], favorites: {});
  factory ProductsState.success(List<Product> items, Set<int> favs) =>
      ProductsState(isLoading: false, products: items, offers: const [], favorites: favs);
  factory ProductsState.failure(String msg) =>
      ProductsState(isLoading: false, products: const [], offers: const [], favorites: const {}, error: msg);

  ProductsState copyWith({
    bool? isLoading,
    List<Product>? products,
    List<Product>? offers,
    Set<int>? favorites,
    String? error,
  }) => ProductsState(
    isLoading: isLoading ?? this.isLoading,
    products: products ?? this.products,
    offers: offers ?? this.offers,
    favorites: favorites ?? this.favorites,
    error: error ?? this.error,
  );

  @override
  List<Object?> get props => [isLoading, products, offers, favorites, error];
}
