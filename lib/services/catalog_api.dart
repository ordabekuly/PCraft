import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product.dart';

class CatalogApi {
  static final url = Uri.parse(
    const String.fromEnvironment(
      'CATALOG_URL',
      defaultValue: 'https://api.github.com/repos/ordabekuly/PCraft/contents/assets/products.json',
    ),
  );
  Future<String> load() async {
    final res = await http
        .get(url, headers: {'Accept': 'application/vnd.github.raw+json'})
        .timeout(const Duration(seconds: 9));
    if (res.statusCode != 200) throw FormatException('HTTP ${res.statusCode}');
    return utf8.decode(res.bodyBytes);
  }

  static List<Product> parse(String text) {
    final rows = jsonDecode(text) as List;
    final parts = rows
        .map((row) => Product.fromJson(row as Map<String, dynamic>))
        .toList();
    if (parts.map((p) => p.id).toSet().length != parts.length ||
        !parts.map((p) => p.kind).toSet().containsAll(Kind.values) ||
        parts.any((p) => p.price <= 0 || !p.price.isFinite || p.watts < 0)) {
      throw const FormatException('Invalid or incomplete catalog');
    }
    for (final p in parts) {
      final numbers = switch (p.kind) {
        Kind.psu => ['capacity'],
        Kind.tower => ['height', 'mm'],
        Kind.gpu => ['mm'],
        Kind.cooler => ['height', 'tdp'],
        _ => <String>[],
      };
      if (numbers.any((key) => p.spec[key] is! int)) {
        throw const FormatException('Missing dimensions');
      }
    }
    return parts;
  }
}
