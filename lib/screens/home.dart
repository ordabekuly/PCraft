import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/catalog.dart';
import '../providers/workspace.dart';
import '../widgets/hardware.dart';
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
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.memory_rounded, color: blue, size: 30),
            SizedBox(width: 7),
            Text(
              'PCraft',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.w900,
                letterSpacing: -1.1,
              ),
            ),
          ],
        ),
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
    final t = c.t, cat = c.watch<Catalog>();
    final featured = [
      Kind.gpu,
      Kind.cpu,
      Kind.ram,
      Kind.ssd,
    ].map((k) => cat.of(k).last);
    return RefreshIndicator(
      onRefresh: cat.refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Material(
            color: Theme.of(c).cardTheme.color,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              onTap: () => open(c, const Store()),
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Row(
                  children: [
                    const Icon(Icons.search),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        t(
                          'Бөлшектерді іздеу',
                          'Поиск комплектующих',
                          'Search components',
                        ),
                      ),
                    ),
                    const Icon(Icons.tune, size: 20),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xff143366),
                  Color(0xff0e2756),
                  Color(0xff1446a4),
                ],
              ),
            ),
            child: Stack(
              alignment: Alignment.centerRight,
              children: [
                Positioned(
                  right: -22,
                  child: Hardware(
                    height: (MediaQuery.sizeOf(c).width * .44).clamp(132, 218),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(19),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: .59,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'SMART BUILDER',
                            style: TextStyle(
                              color: ice,
                              letterSpacing: 1.7,
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 9),
                          Text(
                            t(
                              'Бюджетке сай компьютер',
                              'ПК под твой бюджет',
                              'A PC for your budget',
                            ),
                            style: const TextStyle(
                              fontSize: 25,
                              height: 1.1,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -.7,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 18),
                          FilledButton(
                            key: const Key('smart'),
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: ink,
                              minimumSize: const Size(44, 42),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 15,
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
          ),
          const SizedBox(height: 18),
          Text(
            t('Санаттар', 'Категории', 'Categories'),
            style: Theme.of(c).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final k in Kind.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: InkWell(
                      onTap: () => open(c, Store(kind: k)),
                      borderRadius: BorderRadius.circular(15),
                      child: Container(
                        width: 82,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          color: Theme.of(c).cardTheme.color,
                        ),
                        child: Column(
                          children: [
                            Hardware(kind: k, height: 53),
                            Text(
                              k.name.toUpperCase(),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            t('Таңдаулы модельдер', 'Подборка моделей', 'Featured parts'),
            style: Theme.of(c).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            t(
              'Демо бағалар мен сипаттамалар',
              'Демо-цены и характеристики',
              'Sample prices and specifications',
            ),
            style: Theme.of(c).textTheme.bodySmall,
          ),
          const FeedStatus(),
          const SizedBox(height: 6),
          for (final p in featured) PartTile(p),
        ],
      ),
    );
  }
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
                    leading: Hardware(kind: p.kind, height: 40),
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
        const CircleAvatar(
          radius: 36,
          child: Icon(Icons.person_outline, size: 38),
        ),
        const SizedBox(height: 12),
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
        if (user != null &&
            s.prefs.getBool('imported.${user.id}') != true &&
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
                await Account.auth!.signOut();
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
