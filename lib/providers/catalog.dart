import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/catalog_api.dart';
import '../models/product.dart';

enum Feed { loading, online, offline }

class Catalog extends ChangeNotifier {
  final SharedPreferences prefs;
  final CatalogApi api;
  List<Product> parts = [];
  Feed state = Feed.loading;
  Catalog(this.prefs, {CatalogApi? source}) : api = source ?? CatalogApi();
  Future<void> init() async {
    try {
      parts = CatalogApi.parse(prefs.getString('catalog') ?? '');
    } catch (_) {
      parts = CatalogApi.parse(
        await rootBundle.loadString('assets/products.json'),
      );
    }
  }

  List<Product> of(Kind k) => parts.where((p) => p.kind == k).toList();
  Product? find(String? id) => parts.where((p) => p.id == id).firstOrNull;
  bool _busy = false;
  Future<void> refresh() async {
    if (_busy) return;
    _busy = true;
    state = Feed.loading;
    notifyListeners();
    try {
      final result = await api.load();
      parts = CatalogApi.parse(result);
      state = Feed.online;
      await prefs.setString('catalog', result);
    } catch (_) {
      state = Feed.offline;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }
}
