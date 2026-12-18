enum Kind { cpu, gpu, board, ram, ssd, psu, tower, cooler }

class Product {
  final String id, brand, name;
  final Kind kind;
  final double price;
  final int watts, score;
  final Map<String, dynamic> spec;
  const Product({
    required this.id,
    required this.kind,
    required this.brand,
    required this.name,
    required this.price,
    required this.score,
    required this.watts,
    required this.spec,
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: json['id'] as String,
    brand: json['brand'] as String,
    name: json['name'] as String,
    kind: Kind.values.byName(json['kind'] as String),
    price: (json['price'] as num).toDouble(),
    watts: json['watts'] as int,
    score: json['score'] as int,
    spec: Map.unmodifiable(json['spec'] as Map),
  );

  String get subtitle => [
    brand,
    ...spec.entries.map((e) => '${e.value}${units[e.key] ?? ""}'),
  ].join(' · ');
  static const units = {
    'gb': ' GB',
    'mhz': ' MHz',
    'mm': ' mm',
    'height': ' mm',
    'capacity': ' W',
    'tdp': ' W',
  };
}

String money(num value) =>
    '${value.round().toString().replaceAllMapped(RegExp(r"(\d)(?=(\d{3})+$)"), (m) => "${m[0]} ")} ₸';

extension Total on Iterable<Product> {
  double get total => fold(0.0, (s, p) => s + p.price);
  int get watts => fold(0, (s, p) => s + p.watts);
}
