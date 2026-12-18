import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Firebase manages session renewal. No password or ID token is stored by PCraft.
class Account {
  static FirebaseAuth? auth;
  static String? _serverId, _iosId;
  static Future<void>? _setupGoogle;
  static Future<void> init() async {
    try {
      final config = jsonDecode(
        await rootBundle.loadString('assets/config/firebase.json'),
      );
      final platform = kIsWeb ? 'web' : defaultTargetPlatform.name;
      final client = config[platform];
      if (client == null) return;
      _serverId = config['serverClientId'];
      _iosId = config['ios']['clientId'];
      await Firebase.initializeApp(
        options: FirebaseOptions(
          projectId: config['project'],
          appId: client['appId'],
          apiKey: client['key'],
          messagingSenderId: config['sender'].toString(),
          authDomain: "${config['project']}.firebaseapp.com",
          iosClientId: _iosId,
          iosBundleId: 'kz.pcraft.pcraft',
        ),
      );
      auth = FirebaseAuth.instance;
      await auth!.authStateChanges().first.timeout(const Duration(seconds: 5));
    } catch (e) {
      debugPrint('Firebase startup: ${e.runtimeType}. Guest mode available.');
    }
  }

  static Future<void> google() async {
    final service = auth!;
    if (kIsWeb) {
      await service.signInWithPopup(
        GoogleAuthProvider()..setCustomParameters({'prompt': 'select_account'}),
      );
      return;
    }
    final provider = GoogleSignIn.instance;
    await (_setupGoogle ??= provider.initialize(
      serverClientId: _serverId,
      clientId: defaultTargetPlatform == TargetPlatform.iOS ? _iosId : null,
    ));
    final account = await provider.authenticate();
    final token = account.authentication.idToken;
    if (token == null) throw FirebaseAuthException(code: 'invalid-credential');
    await service.signInWithCredential(
      GoogleAuthProvider.credential(idToken: token),
    );
  }

  static Future<void> register(
    String address,
    String password,
    String name,
  ) async {
    final result = await auth!.createUserWithEmailAndPassword(
      email: address,
      password: password,
    );
    await result.user!.updateDisplayName(name);
  }

  static Future<void> logout() async {
    await auth!.signOut();
    if (!kIsWeb && _setupGoogle != null) {
      try {
        await GoogleSignIn.instance.signOut();
      } catch (_) {
        debugPrint('Google session already closed');
      }
    }
  }
}
