import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/catalog.dart';
import '../providers/workspace.dart';
import '../widgets/product_photo.dart';
import 'welcome.dart';

Future<T?> open<T>(BuildContext c, Widget w) =>
    Navigator.push<T>(c, MaterialPageRoute(builder: (_) => w));

class Store extends StatefulWidget {
  final Kind? kind;
  final bool pick;
  const Store({super.key, this.kind, this.pick = false});
  @override
  State<Store> createState() => _StoreState();
}

class _StoreState extends State<Store> {
  late Kind? filter = widget.kind;
  String query = '';
  Timer? timer;
  bool ascending = true;
  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    final cat = c.watch<Catalog>(), t = c.t;
    final parts =
        cat.parts
            .where(
              (p) =>
                  (filter == null || filter == p.kind) &&
                  '${p.name} ${p.subtitle}'.toLowerCase().contains(query),
            )
            .toList()
          ..sort(
            (a, b) => ascending
                ? a.price.compareTo(b.price)
                : b.price.compareTo(a.price),
          );
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.kind == null
              ? t('Каталог', 'Каталог', 'Catalog')
              : c.kind(widget.kind!),
        ),
        actions: [
          IconButton(
            onPressed: () => setState(() => ascending = !ascending),
            icon: Icon(ascending ? Icons.south : Icons.north),
            tooltip: t('Бағасы', 'Цена', 'Price'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: TextField(
              onChanged: (v) {
                timer?.cancel();
                timer = Timer(
                  const Duration(milliseconds: 300),
                  () => setState(() => query = v.toLowerCase().trim()),
                );
              },
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: t(
                  'Атауы немесе бренді',
                  'Название или бренд',
                  'Name or brand',
                ),
              ),
            ),
          ),
          if (widget.kind == null)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  for (final kind in [null, ...Kind.values])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        showCheckmark: false,
                        label: Text(
                          kind == null
                              ? t('Барлығы', 'Все', 'All')
                              : c.kind(kind),
                        ),
                        selected: kind == filter,
                        onSelected: (_) => setState(() => filter = kind),
                      ),
                    ),
                ],
              ),
            ),
          const FeedStatus(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: cat.refresh,
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(12),
                itemCount: parts.isEmpty ? 1 : parts.length,
                itemBuilder: (_, i) => parts.isEmpty
                    ? Center(
                        child: Text(
                          t('Нәтиже жоқ', 'Ничего не найдено', 'No matches'),
                        ),
                      )
                    : PartTile(
                        parts[i],
                        onTap: widget.pick
                            ? () => Navigator.pop(c, parts[i])
                            : null,
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FeedStatus extends StatelessWidget {
  const FeedStatus({super.key});
  @override
  Widget build(BuildContext c) {
    final cat = c.watch<Catalog>();
    if (cat.state == Feed.loading) {
      return const Padding(
        padding: EdgeInsets.all(8),
        child: CircularProgressIndicator(),
      );
    }
    if (cat.state == Feed.online) return const SizedBox.shrink();
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(c.t('Офлайн каталог', 'Офлайн-каталог', 'Offline catalog')),
        TextButton(
          onPressed: cat.refresh,
          child: Text(c.t('Қайталау', 'Повторить', 'Retry')),
        ),
      ],
    );
  }
}

class PartTile extends StatelessWidget {
  final Product p;
  final VoidCallback? onTap;
  const PartTile(this.p, {super.key, this.onTap});
  @override
  Widget build(BuildContext c) => Card(
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap ?? () => open(c, Detail(p)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(11, 11, 5, 11),
        child: Row(
          children: [
            ProductPhoto(p, height: 76, hero: true),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    p.subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(c).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    money(p.price),
                    style: TextStyle(
                      color: Theme.of(c).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            if (onTap == null)
              Heart(p)
            else
              const Icon(Icons.add_circle_outline),
          ],
        ),
      ),
    ),
  );
}

class Heart extends StatelessWidget {
  final Product p;
  const Heart(this.p, {super.key});
  @override
  Widget build(BuildContext c) {
    final liked = c.watch<Workspace>().favorites.contains(p.id);
    return IconButton(
      onPressed: () => c.read<Workspace>().heart(p.id),
      icon: Icon(
        liked ? Icons.favorite : Icons.favorite_border,
        color: liked ? Colors.pinkAccent : null,
      ),
    );
  }
}

String label(BuildContext c, String k) => switch (k) {
  'socket' => c.t('Сокет', 'Сокет', 'Socket'),
  'cores' => c.t('Ядро', 'Ядра', 'Cores'),
  'mm' => c.t('Ұзындық', 'Длина', 'Length'),
  'height' => c.t('Биіктік', 'Высота', 'Height'),
  'gb' => c.t('Көлем', 'Объём', 'Capacity'),
  'capacity' => c.t('Қуат', 'Мощность', 'Power'),
  'format' => c.t('Формат', 'Формат', 'Format'),
  'type' => c.t('Түрі', 'Тип', 'Type'),
  'mhz' => c.t('Жиілік', 'Частота', 'Frequency'),
  _ => k.toUpperCase(),
};

Map<String, String> specs(BuildContext c, Product p) => {
  c.t('Баға', 'Цена', 'Price'): money(p.price),
  c.t('Бренд', 'Бренд', 'Brand'): p.brand,
  for (final e in p.spec.entries)
    label(c, e.key): '${e.value}${Product.units[e.key] ?? ""}',
  if (p.watts > 0) c.t('Тұтыну', 'Потребление', 'Draw'): '${p.watts} W',
};

class Detail extends StatelessWidget {
  final Product p;
  const Detail(this.p, {super.key});
  @override
  Widget build(BuildContext c) {
    final t = c.t;
    return Scaffold(
      appBar: AppBar(title: Text(c.kind(p.kind)), actions: [Heart(p)]),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          GestureDetector(
            onTap: () => showDialog(
              context: c,
              builder: (context) => Dialog(
                backgroundColor: Colors.white,
                clipBehavior: Clip.hardEdge,
                child: Stack(
                  children: [
                    InteractiveViewer(
                      maxScale: 4,
                      child: ProductPhoto(
                        p,
                        height: MediaQuery.sizeOf(context).height * .56,
                        width: double.infinity,
                      ),
                    ),
                    Positioned(
                      right: 6,
                      top: 6,
                      child: IconButton.filled(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            child: Stack(
              children: [
                ProductPhoto(
                  p,
                  height: 240,
                  width: double.infinity,
                  hero: true,
                ),
                const Positioned(
                  bottom: 14,
                  right: 14,
                  child: Icon(Icons.zoom_in_rounded, color: Colors.black54),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            p.brand.toUpperCase(),
            style: TextStyle(
              color: Theme.of(c).colorScheme.primary,
              letterSpacing: 1.4,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            p.name,
            style: Theme.of(c).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            money(p.price),
            style: Theme.of(c).textTheme.headlineSmall?.copyWith(
              color: Theme.of(c).colorScheme.primary,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          for (final e in specs(c, p).entries.skip(2))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Row(
                children: [
                  Expanded(child: Text(e.key)),
                  Expanded(
                    child: Text(
                      e.value,
                      textAlign: TextAlign.end,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: () {
              c.read<Workspace>().add(p.id);
              toast(
                c,
                t('Себетке қосылды', 'Добавлено в корзину', 'Added to cart'),
              );
            },
            icon: const Icon(Icons.shopping_bag_outlined),
            label: Text(t('Себетке қосу', 'В корзину', 'Add to cart')),
          ),
          OutlinedButton.icon(
            onPressed: () {
              c.read<Workspace>().select(p);
              toast(c, t('Жинақ жаңарды', 'Сборка обновлена', 'Build updated'));
            },
            icon: const Icon(Icons.memory),
            label: Text(
              t('Жинаққа таңдау', 'Выбрать для сборки', 'Use in build'),
            ),
          ),
          OutlinedButton.icon(
            onPressed: () => open(c, Compare(p)),
            icon: const Icon(Icons.compare_arrows),
            label: Text(t('Салыстыру', 'Сравнить', 'Compare')),
          ),
        ],
      ),
    );
  }
}

class Compare extends StatefulWidget {
  final Product a;
  const Compare(this.a, {super.key});
  @override
  State<Compare> createState() => _CompareState();
}

class _CompareState extends State<Compare> {
  Product? choice;
  @override
  Widget build(BuildContext c) {
    final a = widget.a, t = c.t;
    final others = c
        .watch<Catalog>()
        .of(a.kind)
        .where((p) => p.id != a.id)
        .toList();
    final b =
        others.where((p) => p.id == choice?.id).firstOrNull ??
        others.firstOrNull;
    final left = specs(c, a);
    return Scaffold(
      appBar: AppBar(title: Text(t('Салыстыру', 'Сравнение', 'Compare'))),
      body: b == null
          ? Center(
              child: Text(
                t('Баламасы жоқ', 'Нет альтернатив', 'No alternatives'),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                DropdownButton<Product>(
                  isExpanded: true,
                  value: b,
                  items: [
                    for (final item in others)
                      DropdownMenuItem(
                        value: item,
                        child: Text(
                          '${item.name} · ${item.spec['ram'] ?? item.brand}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (p) => setState(() => choice = p),
                ),
                Row(
                  children: [
                    for (final p in [a, b])
                      Expanded(
                        child: Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(5, 10, 5, 10),
                              child: ProductPhoto(
                                p,
                                height: 116,
                                width: double.infinity,
                              ),
                            ),
                            Text(
                              p.name,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                for (final e in left.entries)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          Text(e.key, style: Theme.of(c).textTheme.bodySmall),
                          Row(
                            children: [
                              for (final p in [a, b])
                                Expanded(
                                  child: Text(
                                    specs(c, p)[e.key] ?? '—',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 10),
                Text(
                  '${t("Айырмасы", "Разница", "Difference")}  ${money((a.price - b.price).abs())}',
                  textAlign: TextAlign.center,
                ),
                if (a.price != b.price)
                  FilledButton(
                    onPressed: () {
                      c.read<Workspace>().select(a.price < b.price ? a : b);
                      Navigator.pop(c);
                      toast(
                        c,
                        t('Жинақ жаңарды', 'Сборка обновлена', 'Build updated'),
                      );
                    },
                    child: Text(
                      t(
                        'Арзанын жинаққа қосу',
                        'Выбрать дешевле в сборку',
                        'Use cheaper part in build',
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
