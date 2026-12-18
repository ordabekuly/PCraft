import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pcraft/models/product.dart';
import 'package:pcraft/services/builder.dart';
import 'package:pcraft/services/catalog_api.dart';

void main() {
  final parts = CatalogApi.parse(
    File('assets/products.json').readAsStringSync(),
  );
  Product byId(String id) => parts.firstWhere((p) => p.id == id);
  test('integer and decimal tenge parse as double', () {
    expect(parts.first.price, isA<double>());
    final text = File('assets/products.json')
        .readAsStringSync()
        .replaceFirst('54000', '54000.5');
    expect(CatalogApi.parse(text).first.price, 54000.5);
  });
  test('budget suggestions respect all constraints and brand filters', () {
    for (final goal in Goal.values) {
      final rig = Rig.suggest(parts, 500000, goal, cpu: 'AMD', gpu: 'NVIDIA')!;
      expect(rig.complete, isTrue);
      expect(rig.parts[Kind.cpu]!.brand, 'AMD');
      expect(rig.parts[Kind.gpu]!.brand, 'NVIDIA');
      expect(rig.price, lessThanOrEqualTo(500000));
      expect(rig.issues, isEmpty);
    }
    expect(Rig.suggest(parts, 120000, Goal.gaming), isNull);
  });
  test('mismatched socket, memory and GPU length are reported together', () {
    final rig = Rig(['cpu1', 'board9', 'ram11', 'gpu7', 'tower21'].map(byId));
    expect(
      rig.issues,
      containsAll([Conflict.socket, Conflict.memory, Conflict.graphics]),
    );
  });
}
