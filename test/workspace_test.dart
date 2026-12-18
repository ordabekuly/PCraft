import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pcraft/providers/workspace.dart';

void main() {
  test(
    'guest data persists and account import preserves separate builds',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      Settings(prefs)
        ..theme(false)
        ..language(1)
        ..enter(true);
      Workspace(prefs)
        ..heart('gpu5')
        ..add('gpu5', 2)
        ..load({'cpu': 'cpu1'})
        ..save('A');
      await prefs.reload();
      final resumed = Workspace(prefs);
      expect(resumed.count, 2);
      expect(resumed.saved['A']!['cpu'], 'cpu1');
      expect(Settings(prefs).dark, isFalse);
      expect(Settings(prefs).lang, 1);
      final user = Workspace(prefs, owner: 'test')
        ..load({'cpu': 'cpu2'})
        ..save('A');
      expect(user.count, 0);
      user
        ..importGuest()
        ..importGuest();
      expect(user.favorites, contains('gpu5'));
      expect(user.count, 2);
      expect(user.saved['A']!['cpu'], 'cpu2');
      expect(user.saved['A +']!['cpu'], 'cpu1');
    },
  );
}
