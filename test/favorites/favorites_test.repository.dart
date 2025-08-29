import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class FavoritesRepository {
  static const _boxName = 'favorites';
  late final Box _box;

  static Future<FavoritesRepository> init() async {
    await Hive.initFlutter();
    final box = await Hive.openBox(_boxName);
    return FavoritesRepository._(box);
  }

  FavoritesRepository._(this._box);

  @visibleForTesting
  FavoritesRepository.fromBox(this._box);

  Set<int> getAll() => Set<int>.from(_box.get('ids', defaultValue: <int>[]));
  bool isFav(int id) => getAll().contains(id);

  void toggle(int id) {
    final set = getAll();
    set.contains(id) ? set.remove(id) : set.add(id);
    _box.put('ids', set.toList());
  }
}