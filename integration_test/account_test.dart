import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pcraft/main.dart' as app;
import 'package:pcraft/services/account.dart';
import 'package:pcraft/screens/home.dart';
import 'package:pcraft/screens/welcome.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Firebase registration, profile, logout and password login', (
    tester,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('stage', 2);
    await prefs.setInt('lang', 2);
    await prefs.setBool('guest', false);
    await app.main();
    final auth = Account.auth!;
    expect(
      auth.currentUser,
      isNull,
      reason: 'Use a fresh emulator with no active account.',
    );
    final random = Random.secure();
    final nonce = List.generate(
      4,
      (_) => random.nextInt(1 << 30).toRadixString(16),
    ).join();
    final address = 'pcraft-$nonce@example.com';
    final password = 'Pc1!$nonce';
    Future<void> visible(Finder f) async {
      for (var i = 0; i < 120; i++) {
        await tester.pump(const Duration(milliseconds: 200));
        if (f.evaluate().isNotEmpty) {
          await tester.pump(const Duration(milliseconds: 500));
          return;
        }
      }
      fail('Expected screen did not appear: $f');
    }

    Future<void> tap(Finder f) async {
      await visible(f);
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pump(const Duration(milliseconds: 500));
    }

    Future<void> fill(String field, String value) async {
      final target = find.byKey(Key(field));
      await visible(target);
      await tester.ensureVisible(target);
      await tester.enterText(target, value);
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
    }

    try {
      await tap(find.text('Create an account'));
      await fill(AutofillHints.name, 'PCraft QA');
      await fill(AutofillHints.email, address);
      await fill(AutofillHints.newPassword, password);
      await fill('confirm', password);
      await tap(find.byKey(const Key('authSubmit')));
      await visible(find.byType(Home));
      expect(auth.currentUser!.email, address);
      await tap(find.byKey(const Key('tab4')));
      await visible(find.text('PCraft QA'));
      await tap(find.text('Sign out'));
      await visible(find.byType(Welcome));
      expect(auth.currentUser, isNull);
      await tap(find.text('Continue with email'));
      await fill(AutofillHints.email, address);
      await fill(AutofillHints.password, password);
      await tap(find.byKey(const Key('authSubmit')));
      await visible(find.byType(Home));
      expect(auth.currentUser!.displayName, 'PCraft QA');
    } finally {
      if (auth.currentUser == null) {
        try {
          await auth.signInWithEmailAndPassword(
            email: address,
            password: password,
          );
        } catch (_) {}
      }
      if (auth.currentUser?.email == address) {
        await auth.currentUser!.delete();
      }
    }
  }, skip: !const bool.fromEnvironment('LIVE_AUTH_TEST'));
}
