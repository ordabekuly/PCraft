import '../widgets/product_photo.dart';
import 'email_form.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_sign_in/google_sign_in.dart';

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
  bool waiting = false;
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
                  const Center(child: Brand()),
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
                                    Showcase(
                                      height: 205,
                                      asset: i == 0 ? 'tower22' : 'gpu6',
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
                    const Showcase(height: 225),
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
                        onPressed: waiting ? null : () => email(false),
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
                        onPressed: waiting ? null : signInGoogle,
                      ),
                      if (waiting) const LinearProgressIndicator(),
                      const SizedBox(height: 16),
                      TextButton.icon(
                        key: const Key('guest'),
                        onPressed: waiting ? null : () => s.enter(true),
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
                        onPressed: waiting ? null : () => email(true),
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

  Future<void> signInGoogle() async {
    if (!ready()) return;
    setState(() => waiting = true);
    try {
      await Account.google();
    } catch (e) {
      if (e is GoogleSignInException &&
          e.code == GoogleSignInExceptionCode.canceled) {
        return;
      }
      if (mounted) toast(context, authError(context, e));
    } finally {
      if (mounted) setState(() => waiting = false);
    }
  }

  bool ready() {
    if (Account.auth != null) return true;
    toast(
      context,
      context.t(
        'Firebase бапталмаған. Қонақ ретінде кіріңіз.',
        'Firebase не настроен. Доступен гостевой режим.',
        'Firebase is not configured. Guest mode is available.',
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
