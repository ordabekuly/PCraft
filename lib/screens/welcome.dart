import '../models/product.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/account.dart';
import '../providers/workspace.dart';
import '../widgets/hardware.dart';

void toast(BuildContext c, String msg) {
  ScaffoldMessenger.of(c)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(msg)));
}

class Languages extends StatelessWidget {
  const Languages({super.key});
  @override
  Widget build(BuildContext c) {
    final s = c.watch<Settings>();
    return DropdownButtonHideUnderline(
      child: DropdownButton<int>(
        value: s.lang,
        items: [
          for (final (i, label) in ['Қазақша', 'Русский', 'English'].indexed)
            DropdownMenuItem(value: i, child: Text(label)),
        ],
        onChanged: (i) {
          if (i != null) s.language(i);
        },
      ),
    );
  }
}

class Welcome extends StatefulWidget {
  const Welcome({super.key});
  @override
  State<Welcome> createState() => _WelcomeState();
}

class _WelcomeState extends State<Welcome> {
  int page = 0;
  final slides = PageController();
  @override
  void dispose() {
    slides.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    final s = c.watch<Settings>();
    final t = c.t;
    final messages = [
      (
        t('Компьютеріңді жина', 'Собери свой ПК', 'Build your PC'),
        t(
          'Бюджет пен мақсатыңды таңда. Біз үйлесімді бөлшектерді ұсынамыз.',
          'Укажи бюджет и цель. Мы подберём совместимые детали.',
          'Choose a budget and a goal to get a compatible build.',
        ),
      ),
      (
        t('Бөлшектерді салыстыр', 'Сравни детали', 'Compare parts'),
        t(
          'Баға мен сипаттамаларды бір экраннан көр.',
          'Смотри цены и характеристики на одном экране.',
          'Review prices and specifications side by side.',
        ),
      ),
      (
        t('Дүкенді тап', 'Найди магазин', 'Find a store'),
        t(
          'Жақын жердегі демо дүкендерді қарап шық.',
          'Посмотри демо-магазины поблизости.',
          'Explore nearby demo stores.',
        ),
      ),
    ];
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (s.stage != 0)
                    const Align(
                      alignment: Alignment.centerRight,
                      child: Languages(),
                    ),
                  const Center(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: 'P',
                            style: TextStyle(color: blue),
                          ),
                          TextSpan(text: 'Craft'),
                        ],
                      ),
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 34,
                        letterSpacing: -1.5,
                      ),
                    ),
                  ),
                  if (s.stage == 1) ...[
                    SizedBox(
                      height: 355,
                      child: PageView(
                        controller: slides,
                        onPageChanged: (i) => setState(() => page = i),
                        children: [
                          for (int i = 0; i < 3; i++)
                            SingleChildScrollView(
                              child: Column(
                                children: [
                                  if (i < 2)
                                    Hardware(
                                      height: 205,
                                      kind: i == 0 ? Kind.tower : Kind.gpu,
                                    )
                                  else
                                    const SizedBox(
                                      height: 205,
                                      child: Icon(
                                        Icons.travel_explore,
                                        size: 120,
                                        color: blue,
                                      ),
                                    ),
                                  Text(
                                    messages[i].$1,
                                    textAlign: TextAlign.center,
                                    style: Theme.of(c).textTheme.headlineSmall,
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    messages[i].$2,
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (int i = 0; i < 3; i++)
                          AnimatedContainer(
                            duration: Durations.medium1,
                            margin: const EdgeInsets.all(4),
                            height: 6,
                            width: i == page ? 24 : 6,
                            decoration: BoxDecoration(
                              color: i == page ? blue : Colors.blueGrey,
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: () => page == 2
                          ? s.step(2)
                          : slides.nextPage(
                              duration: Durations.medium2,
                              curve: Curves.easeOut,
                            ),
                      child: Text(
                        page == 2
                            ? t('Бастау', 'Начать', 'Start')
                            : t('Келесі', 'Далее', 'Next'),
                      ),
                    ),
                    TextButton(
                      onPressed: () => s.step(2),
                      child: Text(t('Өткізу', 'Пропустить', 'Skip')),
                    ),
                  ] else ...[
                    const Hardware(height: 225),
                    Text(
                      t(
                        'Өз компьютеріңді жина',
                        'Собери свой компьютер',
                        'Build your dream PC',
                      ),
                      textAlign: TextAlign.center,
                      style: Theme.of(c).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 26),
                    if (s.stage == 0) ...[
                      for (final (i, label) in [
                        'Қазақша',
                        'Русский',
                        'English',
                      ].indexed)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: OutlinedButton(
                            onPressed: () {
                              s.language(i);
                              s.step(1);
                            },
                            child: Text(label),
                          ),
                        ),
                    ] else ...[
                      FilledButton.icon(
                        icon: const Icon(Icons.mail_outline),
                        label: Text(
                          t(
                            'Email арқылы кіру',
                            'Войти по почте',
                            'Continue with email',
                          ),
                        ),
                        onPressed: () => email(false),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: ink,
                        ),
                        icon: const Text(
                          'G',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: blue,
                          ),
                        ),
                        label: Text(
                          t(
                            'Google арқылы кіру',
                            'Войти через Google',
                            'Continue with Google',
                          ),
                        ),
                        onPressed: () async {
                          if (!ready()) return;
                          try {
                            await Account.auth!.signInWithOAuth(
                              OAuthProvider.google,
                              redirectTo: Account.redirect,
                            );
                          } catch (_) {
                            if (c.mounted) {
                              toast(
                                c,
                                t(
                                  'Кіру мүмкін болмады',
                                  'Ошибка входа',
                                  'Sign in failed',
                                ),
                              );
                            }
                          }
                        },
                      ),
                      const SizedBox(height: 16),
                      TextButton.icon(
                        key: const Key('guest'),
                        onPressed: () => s.enter(true),
                        label: Text(
                          t(
                            'Қонақ ретінде жалғастыру',
                            'Продолжить как гость',
                            'Continue as guest',
                          ),
                        ),
                        icon: const Icon(Icons.arrow_forward),
                      ),
                      TextButton(
                        onPressed: () => email(true),
                        child: Text(
                          t('Тіркелу', 'Создать аккаунт', 'Create an account'),
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  bool ready() {
    if (Account.auth != null) return true;
    toast(
      context,
      context.t(
        'Supabase бапталмаған. Қонақ ретінде кіріңіз.',
        'Supabase не настроен. Доступен гостевой режим.',
        'Supabase is not configured. Guest mode is available.',
      ),
    );
    return false;
  }

  void email(bool signup) {
    if (ready()) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => EmailForm(signup: signup)),
      );
    }
  }
}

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
  bool busy = false, hide = true;
  @override
  void dispose() {
    for (final field in [mail, password, name, confirm]) {
      field.dispose();
    }
    super.dispose();
  }

  Future<void> submit() async {
    final t = context.t;
    final address = mail.text.trim(), pass = password.text;
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(address) ||
        pass.isEmpty ||
        (widget.signup &&
            (name.text.trim().isEmpty ||
                pass.length < 8 ||
                pass != confirm.text))) {
      toast(
        context,
        t(
          'Өрістерді тексеріңіз. Жаңа құпиясөз кемінде 8 таңба болуы керек.',
          'Проверьте поля. Новый пароль от 8 символов.',
          'Check your entries. New passwords require 8 characters.',
        ),
      );
      return;
    }
    setState(() => busy = true);
    try {
      final auth = Account.auth!;
      if (widget.signup) {
        final result = await auth.signUp(
          email: address,
          password: pass,
          data: {'full_name': name.text.trim()},
          emailRedirectTo: Account.redirect,
        );
        if (mounted && result.session == null) {
          toast(
            context,
            t('Поштаңызды тексеріңіз', 'Проверьте почту', 'Check your inbox'),
          );
        }
      } else {
        await auth.signInWithPassword(email: address, password: pass);
      }
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        toast(
          context,
          t(
            'Email немесе құпиясөзді тексеріңіз',
            'Проверьте почту и пароль',
            'Check your email and password',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext c) {
    final t = c.t,
        title = widget.signup
            ? c.t('Тіркелу', 'Регистрация', 'Register')
            : c.t('Кіру', 'Войти', 'Sign in');
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          if (widget.signup)
            TextField(
              controller: name,
              decoration: InputDecoration(
                labelText: t('Аты-жөніңіз', 'Имя', 'Name'),
              ),
            ),
          TextField(
            controller: mail,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email'),
          ),
          TextField(
            controller: password,
            obscureText: hide,
            decoration: InputDecoration(
              labelText: t('Құпиясөз', 'Пароль', 'Password'),
              suffixIcon: IconButton(
                onPressed: () => setState(() => hide = !hide),
                icon: Icon(hide ? Icons.visibility : Icons.visibility_off),
              ),
            ),
          ),
          if (widget.signup)
            TextField(
              controller: confirm,
              obscureText: hide,
              decoration: InputDecoration(
                labelText: t(
                  'Құпиясөзді қайталаңыз',
                  'Повтор пароля',
                  'Confirm password',
                ),
              ),
            ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: busy ? null : submit,
            child: Text(busy ? '…' : title),
          ),
        ],
      ),
    );
  }
}
