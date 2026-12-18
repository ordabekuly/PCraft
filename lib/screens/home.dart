import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/catalog.dart';
import '../providers/workspace.dart';
import '../widgets/hardware.dart';
import '../widgets/product_photo.dart';
import 'email_form.dart';
import '../services/account.dart';
import 'builder.dart';
import 'store.dart';
import 'nearby.dart';
import 'welcome.dart';

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int tab = 0;
  void bench() => setState(() => tab = 2);
  @override
  Widget build(BuildContext c) {
    final ws = c.watch<Workspace>(), t = c.t;
    final labels = [
      t('Басты', 'Главная', 'Home'),
      t('Дүкен', 'Каталог', 'Store'),
      t('Жинақ', 'Сборка', 'Build'),
      t('Сақталған', 'Избранное', 'Saved'),
      t('Профиль', 'Профиль', 'Profile'),
    ];
    final icons = [
      Icons.home_outlined,
      Icons.grid_view_rounded,
      Icons.computer,
      Icons.favorite_border,
      Icons.person_outline,
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Brand(),
        actions: [
          IconButton(
            tooltip: t('Дүкендер', 'Магазины', 'Stores'),
            onPressed: () => open(c, const Nearby()),
            icon: const Icon(Icons.location_on_outlined),
          ),
          IconButton(
            key: const Key('cart'),
            tooltip: t('Себет', 'Корзина', 'Cart'),
            onPressed: () => open(c, const Cart()),
            icon: Badge.count(
              count: ws.count,
              isLabelVisible: ws.count > 0,
              backgroundColor: blue,
              child: const Icon(Icons.shopping_bag_outlined),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: [
            Discover(bench),
            const Store(),
            const Bench(),
            Saved(bench),
            const Profile(),
          ][tab],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: [
          for (int i = 0; i < labels.length; i++)
            NavigationDestination(
              key: Key('tab$i'),
              icon: Icon(icons[i]),
              label: labels[i],
            ),
        ],
      ),
    );
  }
}

class Discover extends StatelessWidget {
  final VoidCallback bench;
  const Discover(this.bench, {super.key});
  @override
  Widget build(BuildContext c) {
    final cat = c.watch<Catalog>(),
        t = c.t,
        theme = Theme.of(c),
        ws = c.watch<Workspace>();
    final active = ws.build.isNotEmpty;
    final featured = [
      Kind.gpu,
      Kind.cpu,
      Kind.board,
      Kind.ram,
      Kind.psu,
      Kind.ssd,
    ].map((k) => cat.of(k).last).toList();
    final header = theme.textTheme.titleLarge?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -.6,
    );
    return RefreshIndicator(
      onRefresh: cat.refresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          Material(
            color: theme.cardTheme.color,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              onTap: () => open(c, const Store()),
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    const Icon(Icons.search_rounded),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        t(
                          'Бөлшектерді іздеу',
                          'Поиск комплектующих',
                          'Search components',
                        ),
                      ),
                    ),
                    const Icon(Icons.tune_rounded, size: 20),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, size) {
              final width = size.maxWidth;
              return Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xff11264a),
                      Color(0xff0b377c),
                      Color(0xff1664dc),
                    ],
                    begin: Alignment.bottomLeft,
                    end: Alignment.topRight,
                  ),
                  border: Border.all(color: const Color(0x5056acff)),
                ),
                child: Stack(
                  alignment: Alignment.centerRight,
                  children: [
                    Positioned(
                      right: -width * .065,
                      width: width * .61,
                      child: Showcase(height: (width * .57).clamp(145, 230)),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 22, 0, 22),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: SizedBox(
                          width: width * .51,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'SMART BUILDER',
                                style: TextStyle(
                                  color: ice,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.4,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                t(
                                  'Бюджетке сай компьютер',
                                  'ПК под твой бюджет',
                                  'A PC for your budget',
                                ),
                                style: TextStyle(
                                  color: Colors.white,
                                  height: 1.07,
                                  fontSize: (width * .073).clamp(21, 33),
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -.85,
                                ),
                              ),
                              const SizedBox(height: 21),
                              FilledButton(
                                key: const Key('smart'),
                                style: FilledButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: ink,
                                  minimumSize: const Size(44, 42),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                ),
                                onPressed: () async {
                                  if (await open<bool>(c, const Suggest()) ==
                                          true &&
                                      c.mounted) {
                                    bench();
                                  }
                                },
                                child: Text(
                                  t('Жинау  →', 'Собрать  →', 'Build  →'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          if (active)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(17),
                ),
                tileColor: theme.cardTheme.color,
                leading: const Icon(Icons.memory_rounded, color: blue),
                title: Text(
                  '${t("Жинағым", "Моя сборка", "My build")}  ·  ${ws.build.length}/8',
                ),
                subtitle: Text(
                  money(
                    ws.build.values.map(cat.find).whereType<Product>().total,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: bench,
              ),
            ),
          const SizedBox(height: 21),
          Text(t('Санаттар', 'Категории', 'Categories'), style: header),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final k in Kind.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: InkWell(
                      onTap: () => open(c, Store(kind: k)),
                      borderRadius: BorderRadius.circular(16),
                      child: Column(
                        children: [
                          ProductPhoto(cat.of(k).last, height: 68, width: 77),
                          const SizedBox(height: 7),
                          Text(
                            k.name.toUpperCase(),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                              letterSpacing: .5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  t('Ұсыныстар', 'Подборка', 'Featured'),
                  style: header,
                ),
              ),
              TextButton(
                onPressed: () => open(c, const Store()),
                child: Text(t('Барлығы →', 'Все →', 'See all →')),
              ),
            ],
          ),
          const FeedStatus(),
          LayoutBuilder(
            builder: (context, size) {
              final cols = size.maxWidth >= 640 ? 3 : 2;
              final width = (size.maxWidth - (cols - 1) * 12) / cols;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final part in featured)
                    SizedBox(width: width, child: FeatureCard(part)),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          Text(
            t(
              'Демо бағалар мен сипаттамалар',
              'Демо-цены и характеристики',
              'Sample prices and specifications',
            ),
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class FeatureCard extends StatelessWidget {
  final Product item;
  const FeatureCard(this.item, {super.key});
  @override
  Widget build(BuildContext c) => Material(
    color: Theme.of(c).cardTheme.color,
    borderRadius: BorderRadius.circular(20),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => open(c, Detail(item)),
      child: Padding(
        padding: const EdgeInsets.all(7),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                ProductPhoto(
                  item,
                  width: double.infinity,
                  height: 135,
                  hero: true,
                ),
                Positioned(
                  right: 2,
                  top: 2,
                  child: Theme(data: ThemeData.light(), child: Heart(item)),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 10, 6, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.brand.toUpperCase(),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.1,
                      color: Theme.of(c).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    item.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          money(item.price),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      IconButton.filled(
                        visualDensity: VisualDensity.compact,
                        style: IconButton.styleFrom(
                          backgroundColor: blue,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () {
                          c.read<Workspace>().add(item.id);
                          toast(
                            c,
                            c.t(
                              'Себетке қосылды',
                              'В корзине',
                              'Added to cart',
                            ),
                          );
                        },
                        icon: const Icon(Icons.add_shopping_cart, size: 17),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class Cart extends StatelessWidget {
  const Cart({super.key});
  @override
  Widget build(BuildContext c) {
    final ws = c.watch<Workspace>(), cat = c.watch<Catalog>(), t = c.t;
    final items = ws.cart.keys.map(cat.find).whereType<Product>();
    final total = items.fold<double>(0, (s, p) => s + p.price * ws.cart[p.id]!);
    return Scaffold(
      appBar: AppBar(title: Text(t('Себет', 'Корзина', 'Cart'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (items.isEmpty)
            Text(t('Себет бос', 'Корзина пуста', 'Your cart is empty')),
          for (final p in items)
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: ProductPhoto(p, height: 48),
                    title: Text(p.name),
                    subtitle: Text(money(p.price * ws.cart[p.id]!)),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove),
                        onPressed: () => ws.add(p.id, -1),
                      ),
                      Text('${ws.cart[p.id]}'),
                      IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: () => ws.add(p.id),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => ws.add(p.id, -ws.cart[p.id]!),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          Text(
            '${t("Барлығы", "Итого", "Total")}  ${money(total)}',
            style: Theme.of(c).textTheme.headlineSmall,
          ),
          if (items.isNotEmpty)
            OutlinedButton.icon(
              onPressed: () => open(c, const Nearby()),
              icon: const Icon(Icons.location_on_outlined),
              label: Text(
                t('Жақын дүкендер', 'Магазины рядом', 'Nearby stores'),
              ),
            ),
        ],
      ),
    );
  }
}

class Saved extends StatelessWidget {
  final VoidCallback bench;
  const Saved(this.bench, {super.key});
  @override
  Widget build(BuildContext c) {
    final ws = c.watch<Workspace>(), cat = c.watch<Catalog>(), t = c.t;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          t('Жинақтар', 'Сборки', 'Builds'),
          style: Theme.of(c).textTheme.headlineSmall,
        ),
        if (ws.saved.isEmpty)
          TextButton(
            onPressed: bench,
            child: Text(t('Жинақ жасау', 'Создать сборку', 'Create a build')),
          ),
        for (final entry in ws.saved.entries)
          Card(
            child: ListTile(
              title: Text(entry.key),
              subtitle: Text(
                money(
                  entry.value.values.map(cat.find).whereType<Product>().total,
                ),
              ),
              onTap: () {
                ws.load(entry.value);
                bench();
              },
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () {
                  ws.delete(entry.key);
                  ScaffoldMessenger.of(c).showSnackBar(
                    SnackBar(
                      content: Text(entry.key),
                      action: SnackBarAction(
                        label: t('Қайтару', 'Вернуть', 'Undo'),
                        onPressed: () {
                          ws.saved[entry.key] = entry.value;
                          ws.commit();
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        const SizedBox(height: 20),
        Text(
          t('Таңдаулылар', 'Избранное', 'Favorites'),
          style: Theme.of(c).textTheme.headlineSmall,
        ),
        if (ws.favorites.isEmpty)
          Text(
            t(
              'Бөлшектегі жүрекшені басыңыз',
              'Нажмите на сердце у товара',
              'Tap the heart on a part',
            ),
          ),
        for (final p in ws.favorites.map(cat.find).whereType<Product>())
          PartTile(p),
      ],
    );
  }
}

class Profile extends StatelessWidget {
  const Profile({super.key});
  @override
  Widget build(BuildContext c) {
    final s = c.watch<Settings>(), ws = c.watch<Workspace>(), t = c.t;
    final user = Account.auth?.currentUser;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        CircleAvatar(
          radius: 38,
          backgroundColor: blue.withValues(alpha: .18),
          child: Icon(
            user == null ? Icons.person_outline : Icons.account_circle_outlined,
            size: 42,
          ),
        ),
        const SizedBox(height: 12),
        if (user?.displayName?.isNotEmpty == true)
          Text(
            user!.displayName!,
            style: Theme.of(c).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
        Text(
          user?.email ?? t('Қонақ', 'Гость', 'Guest'),
          textAlign: TextAlign.center,
          style: Theme.of(c).textTheme.titleLarge,
        ),
        Text(
          t(
            'Деректер осы құрылғыда сақталады',
            'Данные хранятся на этом устройстве',
            'Data is stored on this device',
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 22),
        if (user != null && !user.emailVerified) const VerificationCard(),
        if (user != null &&
            s.prefs.getBool('imported.${user.uid}') != true &&
            Workspace(s.prefs).hasData)
          FilledButton(
            onPressed: ws.importGuest,
            child: Text(
              t(
                'Қонақ деректерін көшіру',
                'Импортировать данные гостя',
                'Import guest data',
              ),
            ),
          ),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.language),
                title: Text(t('Тіл', 'Язык', 'Language')),
                trailing: const Languages(),
              ),
              SwitchListTile(
                secondary: const Icon(Icons.dark_mode_outlined),
                title: Text(t('Қараңғы режим', 'Тёмная тема', 'Dark mode')),
                value: s.dark,
                onChanged: s.theme,
              ),
              ListTile(
                leading: const Icon(Icons.place_outlined),
                title: Text(t('Дүкендер', 'Магазины', 'Stores')),
                onTap: () => open(c, const Nearby()),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        OutlinedButton(
          onPressed: () async {
            s.enter(false);
            if (user != null) {
              try {
                await Account.logout();
              } catch (_) {
                if (c.mounted) {
                  toast(
                    c,
                    t('Қайта көріңіз', 'Повторите попытку', 'Try again'),
                  );
                }
              }
            }
          },
          child: Text(
            user == null
                ? t('Аккаунтқа кіру', 'Войти', 'Sign in')
                : t('Шығу', 'Выйти', 'Sign out'),
          ),
        ),
      ],
    );
  }
}

class VerificationCard extends StatefulWidget {
  const VerificationCard({super.key});
  @override
  State<VerificationCard> createState() => _VerificationState();
}

class _VerificationState extends State<VerificationCard> {
  bool busy = false;
  Future<void> request(bool send) async {
    setState(() => busy = true);
    final user = Account.auth!.currentUser!;
    try {
      if (send) {
        await user.sendEmailVerification();
      } else {
        await user.reload();
      }
      if (!mounted) return;
      if (send) {
        toast(
          context,
          context.t(
            'Растау сілтемесі жіберілді',
            'Ссылка отправлена',
            'Verification link sent',
          ),
        );
      } else if (!Account.auth!.currentUser!.emailVerified) {
        toast(
          context,
          context.t(
            'Поштаңызды тексеріңіз',
            'Проверьте почту',
            'Check your inbox',
          ),
        );
      }
    } catch (e) {
      if (mounted) toast(context, authError(context, e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext c) => Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Text(
            c.t(
              'Email расталмаған',
              'Почта не подтверждена',
              'Email not verified',
            ),
          ),
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              TextButton(
                onPressed: busy ? null : () => request(true),
                child: Text(
                  c.t('Сілтеме жіберу', 'Выслать ссылку', 'Send link'),
                ),
              ),
              TextButton(
                onPressed: busy ? null : () => request(false),
                child: Text(c.t('Тексеру', 'Проверить', 'Check status')),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
