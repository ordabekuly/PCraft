import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/product.dart';

class Workspace extends ChangeNotifier {
  final SharedPreferences prefs;
  final String owner;
  Workspace(this.prefs, {this.owner = 'guest'}) {
    try {
      final data = jsonDecode(prefs.getString(key) ?? '{}');
      favorites.addAll(List<String>.from(data['favorites'] ?? []));
      cart.addAll(Map<String, int>.from(data['cart'] ?? {}));
      build.addAll(Map<String, String>.from(data['build'] ?? {}));
      for (final e in (data['saved'] as Map? ?? {}).entries) {
        saved[e.key] = Map<String, String>.from(e.value);
      }
    } catch (_) {
      favorites.clear();
      cart.clear();
      build.clear();
      saved.clear();
    }
  }
  String get key => 'pcraft.v1.$owner';
  final favorites = <String>{};
  final cart = <String, int>{};
  final build = <String, String>{};
  final saved = <String, Map<String, String>>{};
  int get count => cart.values.fold(0, (a, b) => a + b);
  bool get hasData =>
      favorites.isNotEmpty ||
      cart.isNotEmpty ||
      build.isNotEmpty ||
      saved.isNotEmpty;
  void commit() {
    prefs.setString(
      key,
      jsonEncode({
        'favorites': favorites.toList(),
        'cart': cart,
        'build': build,
        'saved': saved,
      }),
    );
    notifyListeners();
  }

  void heart(String id) {
    if (!favorites.remove(id)) favorites.add(id);
    commit();
  }

  void add(String id, [int amount = 1]) {
    cart[id] = (cart[id] ?? 0) + amount;
    if (cart[id]! <= 0) cart.remove(id);
    commit();
  }

  void addBuild() {
    for (final id in build.values) {
      cart[id] = (cart[id] ?? 0) + 1;
    }
    commit();
  }

  void select(Product p) {
    build[p.kind.name] = p.id;
    commit();
  }

  void remove(Kind k) {
    build.remove(k.name);
    commit();
  }

  void load(Map<String, String> items) {
    final copy = Map.of(items);
    build
      ..clear()
      ..addAll(copy);
    commit();
  }

  void save(String name) {
    saved[name] = Map.of(build);
    commit();
  }

  void delete(String name) {
    saved.remove(name);
    commit();
  }

  void importGuest() {
    if (owner == 'guest' || prefs.getBool('imported.$owner') == true) return;
    final g = Workspace(prefs);
    favorites.addAll(g.favorites);
    for (final entry in g.cart.entries) {
      if ((cart[entry.key] ?? 0) < entry.value) cart[entry.key] = entry.value;
    }
    for (final item in {
      ...g.saved,
      if (g.build.isNotEmpty) 'Guest PC': g.build,
    }.entries) {
      var name = item.key;
      while (saved.containsKey(name)) {
        name = '$name +';
      }
      saved[name] = item.value;
    }
    commit();
    prefs.setBool('imported.$owner', true);
  }
}

class Settings extends ChangeNotifier {
  final SharedPreferences prefs;
  Settings(this.prefs);
  int get lang => (prefs.getInt('lang') ?? 0).clamp(0, 2);
  bool get dark => prefs.getBool('dark') ?? true;
  bool get guest => prefs.getBool('guest') ?? false;
  int get stage => prefs.getInt('stage') ?? 0;
  void language(int i) {
    prefs.setInt('lang', i);
    notifyListeners();
  }

  void theme(bool b) {
    prefs.setBool('dark', b);
    notifyListeners();
  }

  void enter(bool b) {
    prefs.setBool('guest', b);
    notifyListeners();
  }

  void step(int s) {
    prefs.setInt('stage', s);
    notifyListeners();
  }
}

extension Translate on BuildContext {
  String t(String kk, String ru, String en) =>
      [kk, ru, en][read<Settings>().lang];
  String kind(Kind k) => switch (k) {
    Kind.cpu => t('Процессор', 'Процессор', 'Processor'),
    Kind.gpu => t('Видеокарта', 'Видеокарта', 'Graphics card'),
    Kind.ram => t('Жедел жад', 'Оперативная память', 'Memory'),
    Kind.board => t('Аналық плата', 'Материнская плата', 'Motherboard'),
    Kind.ssd => 'SSD',
    Kind.psu => t('Қуат көзі', 'Блок питания', 'Power supply'),
    Kind.cooler => t('Салқындату', 'Охлаждение', 'Cooling'),
    Kind.tower => t('Корпус', 'Корпус', 'Case'),
  };
}
