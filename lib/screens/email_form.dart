import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../providers/workspace.dart';
import '../services/account.dart';
import '../widgets/hardware.dart';

String authError(BuildContext c, Object e) {
  final t = c.t;
  final code = e is FirebaseAuthException ? e.code : '';
  return switch (code) {
    'network-request-failed' => t(
      'Интернет байланысын тексеріңіз.',
      'Проверьте подключение к интернету.',
      'Check your connection.',
    ),
    'too-many-requests' => t(
      'Сәл кейін қайталаңыз.',
      'Повторите попытку позже.',
      'Too many requests. Try again later.',
    ),
    'invalid-credential' || 'wrong-password' || 'user-not-found' => t(
      'Email немесе құпиясөз қате.',
      'Неверная почта или пароль.',
      'Incorrect email or password.',
    ),
    'email-already-in-use' => t(
      'Бұл email тіркелген. Аккаунтқа кіріңіз.',
      'Эта почта уже зарегистрирована. Войдите в аккаунт.',
      'An account already exists. Please sign in.',
    ),
    'invalid-email' => t(
      'Email пішімін тексеріңіз.',
      'Проверьте адрес почты.',
      'Enter a valid email.',
    ),
    'weak-password' => t(
      'Күрделірек құпиясөз таңдаңыз.',
      'Выберите более надёжный пароль.',
      'Choose a stronger password.',
    ),
    'popup-blocked' => t(
      'Қалқымалы терезеге рұқсат беріңіз.',
      'Разрешите всплывающие окна.',
      'Allow popups for this site.',
    ),
    _ => t(
      'Әрекет орындалмады. Қайталап көріңіз.',
      'Не удалось выполнить запрос. Попробуйте ещё раз.',
      'Request failed. Please retry.',
    ),
  };
}

enum Mode { login, register, reset }

class EmailForm extends StatefulWidget {
  final bool signup;
  const EmailForm({super.key, required this.signup});
  @override
  State<EmailForm> createState() => _EmailState();
}

class _EmailState extends State<EmailForm> {
  final mail = TextEditingController(),
      password = TextEditingController(),
      name = TextEditingController(),
      confirm = TextEditingController();
  bool busy = false, hide = true, sent = false;
  String? error;
  bool remember = false;
  static const storage = FlutterSecureStorage();
  static const emailKey = 'pcraft.remembered.email';
  @override
  void initState() {
    super.initState();
    if (!widget.signup) loadEmail();
  }

  Future<void> loadEmail() async {
    try {
      final value = await storage.read(key: emailKey);
      if (mounted && mode == Mode.login && mail.text.isEmpty && value != null) {
        setState(() {
          mail.text = value;
          remember = true;
        });
      }
    } catch (_) {
      debugPrint('Email autofill unavailable');
    }
  }

  Future<void> rememberEmail(String address, bool save) async {
    try {
      if (save) {
        await storage.write(key: emailKey, value: address);
      } else {
        await storage.delete(key: emailKey);
      }
    } catch (_) {
      debugPrint('Email autofill unavailable');
    }
  }

  late Mode mode = widget.signup ? Mode.register : Mode.login;
  bool get signing => mode == Mode.register;
  bool get resetting => mode == Mode.reset;
  @override
  void dispose() {
    for (final field in [mail, password, name, confirm]) {
      field.dispose();
    }
    super.dispose();
  }

  void change(Mode value) => setState(() {
    mode = value;
    sent = false;
    error = null;
    password.clear();
    confirm.clear();
  });
  String? validate() {
    final t = context.t;
    if (signing && name.text.trim().isEmpty) {
      return t('Атыңызды енгізіңіз.', 'Введите имя.', 'Enter your name.');
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(mail.text.trim())) {
      return t(
        'Email мекенжайын тексеріңіз.',
        'Проверьте адрес почты.',
        'Enter a valid email.',
      );
    }
    if (resetting) return null;
    if (signing && password.text.length < 8) {
      return t(
        'Кемінде 8 таңба енгізіңіз.',
        'Минимум 8 символов.',
        'Use at least 8 characters.',
      );
    }
    if (signing && password.text != confirm.text) {
      return t(
        'Құпиясөздер сәйкес емес.',
        'Пароли не совпадают.',
        'Passwords do not match.',
      );
    }
    if (password.text.isEmpty) {
      return t(
        'Құпиясөзді енгізіңіз.',
        'Введите пароль.',
        'Enter your password.',
      );
    }
    return null;
  }

  Future<void> submit() async {
    if (busy) return;
    FocusScope.of(context).unfocus();
    final issue = validate();
    setState(() {
      error = issue;
      busy = issue == null;
    });
    if (issue != null) return;
    try {
      final service = Account.auth!;
      final email = mail.text.trim();
      if (resetting) {
        await service.sendPasswordResetEmail(email: email);
        if (mounted) setState(() => sent = true);
      } else {
        final pass = password.text;
        final keepEmail = remember;
        if (signing) {
          await Account.register(email, pass, name.text.trim());
        } else {
          await service.signInWithEmailAndPassword(
            email: email,
            password: pass,
          );
        }
        await rememberEmail(email, keepEmail);
        TextInput.finishAutofillContext();
        // The root auth listener replaces the sign-in navigator on success.
      }
    } catch (e) {
      if (mounted) setState(() => error = authError(context, e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext c) {
    final t = c.t;
    final title = switch (mode) {
      Mode.login => t('Аккаунтқа кіру', 'Вход в аккаунт', 'Sign in'),
      Mode.register => t('Тіркелу', 'Регистрация', 'Create account'),
      Mode.reset => t(
        'Құпиясөзді қалпына келтіру',
        'Сброс пароля',
        'Reset password',
      ),
    };
    final action = resetting
        ? t('Сілтеме жіберу', 'Отправить ссылку', 'Send reset link')
        : signing
        ? t('Тіркелу', 'Создать аккаунт', 'Create account')
        : t('Кіру', 'Войти', 'Sign in');
    Widget field(
      TextEditingController ctl,
      String label,
      IconData icon,
      String hint, {
      bool secret = false,
      bool last = false,
    }) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        key: Key(hint),
        controller: ctl,
        enabled: !busy,
        keyboardType: ctl == mail
            ? TextInputType.emailAddress
            : TextInputType.text,
        textInputAction: last ? TextInputAction.done : TextInputAction.next,
        onSubmitted: last ? (_) => submit() : null,
        obscureText: secret && hide,
        autocorrect: false,
        enableSuggestions: !secret,
        autofillHints: [hint],
        decoration: InputDecoration(
          prefixIcon: Icon(icon),
          labelText: label,
          suffixIcon: ctl != password
              ? null
              : IconButton(
                  onPressed: () => setState(() => hide = !hide),
                  icon: Icon(
                    hide
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
        ),
      ),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('PCraft')),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 490),
          child: AutofillGroup(
            child: ListView(
              scrollCacheExtent: const ScrollCacheExtent.pixels(1200),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: CircleAvatar(
                    radius: 28,
                    backgroundColor: blue.withValues(alpha: .14),
                    child: Icon(
                      sent
                          ? Icons.mark_email_read_outlined
                          : signing
                          ? Icons.person_add_alt
                          : resetting
                          ? Icons.lock_reset
                          : Icons.fingerprint,
                      size: 32,
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  title,
                  style: Theme.of(c).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(height: 14),
                if (resetting)
                  Text(
                    sent
                        ? t(
                            'Бұл email тіркелген болса, поштаға сілтеме жіберілді.',
                            'Если адрес зарегистрирован, ссылка отправлена на почту.',
                            'If the address is registered, a reset link has been sent.',
                          )
                        : t(
                            'Аккаунтыңыздың email мекенжайын енгізіңіз.',
                            'Укажите почту вашего аккаунта.',
                            'Enter your account email.',
                          ),
                  ),
                const SizedBox(height: 12),
                if (!sent) ...[
                  if (signing)
                    field(
                      name,
                      t('Атыңыз', 'Ваше имя', 'Your name'),
                      Icons.person_outline,
                      AutofillHints.name,
                    ),
                  field(
                    mail,
                    'Email',
                    Icons.alternate_email,
                    AutofillHints.email,
                    last: resetting,
                  ),
                  if (!resetting)
                    field(
                      password,
                      t('Құпиясөз', 'Пароль', 'Password'),
                      Icons.lock_outline,
                      signing
                          ? AutofillHints.newPassword
                          : AutofillHints.password,
                      secret: true,
                      last: !signing,
                    ),
                  if (signing)
                    field(
                      confirm,
                      t(
                        'Құпиясөзді қайталаңыз',
                        'Повторите пароль',
                        'Confirm password',
                      ),
                      Icons.lock_outline,
                      'confirm',
                      secret: true,
                      last: true,
                    ),
                  if (!resetting)
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      value: remember,
                      onChanged: busy
                          ? null
                          : (v) {
                              setState(() => remember = v ?? false);
                              if (!remember) rememberEmail('', false);
                            },
                      title: Text(
                        t(
                          'Email есте сақталсын',
                          'Запомнить почту',
                          'Remember my email',
                        ),
                      ),
                    ),
                  if (mode == Mode.login)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: busy ? null : () => change(Mode.reset),
                        child: Text(
                          t(
                            'Құпиясөзді ұмыттыңыз ба?',
                            'Забыли пароль?',
                            'Forgot password?',
                          ),
                        ),
                      ),
                    ),
                  if (error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Text(
                        error!,
                        style: TextStyle(color: Theme.of(c).colorScheme.error),
                      ),
                    ),
                  FilledButton(
                    key: const Key('authSubmit'),
                    onPressed: busy ? null : submit,
                    child: busy
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(action),
                  ),
                ],
                const SizedBox(height: 8),
                TextButton(
                  onPressed: busy
                      ? null
                      : () => change(
                          mode == Mode.login ? Mode.register : Mode.login,
                        ),
                  child: Text(
                    mode == Mode.login
                        ? t('Тіркелу', 'Регистрация', 'Create account')
                        : t('Аккаунтқа кіру', 'Войти', 'Back to sign in'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
