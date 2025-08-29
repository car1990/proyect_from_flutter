import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:products_app/battery/battery_repository.dart';
import 'package:products_app/features/products/domain/product.dart';
import 'package:products_app/features/products/presentation/products_cubit.dart';
import 'package:products_app/features/products/presentation/products_state.dart';
import 'package:products_app/features_flags/feature_flags_repository.dart';



class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  FeatureFlags? flags;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<ProductsCubit>();
    cubit.load();
    FeatureFlagsRepository().load().then((f) {
      setState(() => flags = f);
      if (f.showOffers) cubit.loadOffers();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Productos')),
      body: BlocBuilder<ProductsCubit, ProductsState>(
        builder: (_, state) {
          if (state.isLoading) return const Center(child: CircularProgressIndicator());
          if (state.error != null) return Center(child: Text('Error: ${state.error}'));

          final favs = state.favorites;
          List<Widget> children = [];

       
          children.add(
            ListTile(
              title: const Text('Nivel de batería'),
              trailing: ElevatedButton(
                onPressed: () async {
                  final level = await BatteryRepository().getBatteryLevel();
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(level >= 0 ? 'Batería: $level%' : 'No disponible')),
                  );
                },
                child: const Text('Leer'),
              ),
            ),
          );
          children.add(const Divider());
          if (flags?.showOffers == true && state.offers.isNotEmpty) {
            children.add(const ListTile(title: Text('Ofertas')));
            children.addAll(state.offers.map((p) => _tile(p, favs)));
            children.add(const Divider());
          }

          children.addAll(state.products.map((p) => _tile(p, favs)));

          return ListView(children: children);
        },
      ),
    );
  }

  Widget _tile(Product p, Set<int> favs) {
    final isFav = favs.contains(p.id);
    return ListTile(
      title: Text(p.name),
      subtitle: Text('${p.description}\n\$${p.price.toStringAsFixed(2)}${p.onOffer ? " · En oferta" : ""}'),
      isThreeLine: true,
      trailing: IconButton(
        icon: Icon(isFav ? Icons.favorite : Icons.favorite_border),
        onPressed: () => context.read<ProductsCubit>().toggleFav(p.id),
      ),
    );
  }
}

