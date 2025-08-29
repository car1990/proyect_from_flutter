// This is a basic Flutter widget test.
//
//est.port.dart' as favorites; To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'battery/battery_repository_test.dart'as battery;
import 'config.dart/config_test.dart' as config;
import 'core/dio_client_test.dart' as core;
import 'favorites/favorites_test.port.dart' as favorites;
import 'features/products/data/products_remote_datasource_test.dart' as features;
import 'features/products/presentation/products_cubit_test.dart' as presentation;
import 'features_flags/feature_flags_repository_test.dart' as features_flags;



void main() {
  group('Battery Tests', () {
  battery.main();
  });
   group('Config Tests', () {
  config.main();
  });

  group('Core Tests', () {
  core.main();
  });

  group('Favorites Tests', () {
  favorites.main();
  });

   group('FavoritesRepository Tests', () {
  favorites.main();
  });

  group('Data Tests', () {
  features.main();
  });

   group('Domain Tests', () {
  features.main();
  });

   group('PresenationCubit Tests', () {
  presentation.main();
  });

    group('PresenationPage Tests', () {
  presentation.main();
  });

   group('PresenationState Tests', () {
  presentation.main();
  });

    group('FeatureFlags Tests', () {
  features_flags.main();
  });
}
