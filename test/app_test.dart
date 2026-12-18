import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pcraft/main.dart';
import 'package:pcraft/providers/catalog.dart';
import 'package:pcraft/services/catalog_api.dart';
import 'package:pcraft/screens/store.dart';
import 'package:pcraft/screens/home.dart';

class FakeApi extends CatalogApi {
  bool fail = true;
  @override
  Future<String> load() async {
    if (fail) throw const SocketException('offline');
    return File('assets/products.json').readAsStringSync();
  }
}

void main() {
  test('refresh fails offline and succeeds on retry', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final api = FakeApi();
    final cat = Catalog(prefs, source: api);
    await cat.refresh();
    expect(cat.state, Feed.offline);
    api.fail = false;
    await cat.refresh();
    expect(cat.state, Feed.online);
    expect(cat.parts.length, 24);
    expect(prefs.containsKey('catalog'), true);
  });
  for (final width in [320.0, 412.0, 900.0]) {
    for (final lang in [0, 1, 2]) {
      testWidgets('guest build and navigation at width $width locale $lang', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, 760);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        SharedPreferences.setMockInitialValues({'lang': lang, 'stage': 2});
        final prefs = await SharedPreferences.getInstance();
        final cat = Catalog(prefs);
        cat.parts = CatalogApi.parse(
          File('assets/products.json').readAsStringSync(),
        );
        cat.state = Feed.online;
        await tester.pumpWidget(PCraft(prefs, cat));
        await tester.pumpAndSettle();
        Future<void> tap(String key) async {
          final f = find.byKey(Key(key));
          await tester.ensureVisible(f);
          await tester.pumpAndSettle();
          await tester.tap(f);
          await tester.pumpAndSettle();
        }

        await tap('guest');
        expect(find.byType(Home), findsOneWidget);
        await tap('smart');
        await tap('generate');
        await tap('apply');
        expect(find.textContaining('8 / 8'), findsOneWidget);
        for (final i in [3, 4, 1]) {
          await tap('tab$i');
        }
        await tester.tap(find.byType(PartTile).first);
        await tester.pumpAndSettle();
        expect(find.byType(Detail), findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        await tap('cart');
        expect(find.byType(Cart), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
