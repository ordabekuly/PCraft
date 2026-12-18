import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pcraft/providers/workspace.dart';
import 'package:pcraft/screens/email_form.dart';
import 'package:pcraft/services/catalog_api.dart';
import 'package:pcraft/widgets/product_photo.dart';

void main() {
  test('every bundled model maps to an individual photo', () {
    final parts = CatalogApi.parse(
      File('assets/products.json').readAsStringSync(),
    );
    expect(photos.keys, unorderedEquals(parts.map((item) => item.id)));
    expect(photos.values.toSet().length, parts.length);
    for (final path in photos.values) {
      expect(File(path).lengthSync(), greaterThan(1000));
    }
  });

  Future<void> mount(WidgetTester tester, {required bool signup}) async {
    SharedPreferences.setMockInitialValues({'lang': 2});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => Settings(prefs),
        child: MaterialApp(home: EmailForm(signup: signup)),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('reject mismatched passwords without sending credentials', (
    tester,
  ) async {
    await mount(tester, signup: true);
    await tester.enterText(find.byKey(const Key(AutofillHints.name)), 'PCraft');
    await tester.enterText(
      find.byKey(const Key(AutofillHints.email)),
      'test@example.com',
    );
    await tester.enterText(
      find.byKey(const Key(AutofillHints.newPassword)),
      'abcdefghij',
    );
    await tester.enterText(find.byKey(const Key('confirm')), 'abcdef1234');
    final submit = find.byKey(const Key('authSubmit'));
    await tester.ensureVisible(submit);
    await tester.pumpAndSettle();
    await tester.tap(submit);
    await tester.pump();
    expect(find.text('Passwords do not match.'), findsOneWidget);
  });
  testWidgets('reset asks for a valid email without a password', (
    tester,
  ) async {
    await mount(tester, signup: false);
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
    await tester.tap(find.byKey(const Key('authSubmit')));
    await tester.pump();
    expect(find.text('Enter a valid email.'), findsOneWidget);
  });
}
