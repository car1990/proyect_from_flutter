import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

class FeatureFlags {
  final bool showOffers;
  FeatureFlags(this.showOffers);
}

class FeatureFlagsRepository {
  Future<FeatureFlags> load() async {
    final txt = await rootBundle.loadString('assets/flags/flags.json', cache: false);
    final map = json.decode(txt) as Map<String, dynamic>;
    return FeatureFlags(map['showOffers'] == true);
  }
}
