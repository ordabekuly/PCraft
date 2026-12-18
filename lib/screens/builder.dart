import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/catalog.dart';
import '../providers/workspace.dart';
import '../services/builder.dart';
import '../models/product.dart';
import '../widgets/hardware.dart';
import '../widgets/product_photo.dart';
import 'store.dart';
import 'welcome.dart';

String problem(BuildContext c, Conflict issue) => switch (issue) {
  Conflict.socket => c.t(
    'Процессор сокеті платаға сай емес',
    'Сокет платы не подходит процессору',
    'CPU socket mismatch',
  ),
  Conflict.memory => c.t(
    'Жад түрі платаға сай емес',
    'Тип памяти не подходит плате',
    'RAM generation mismatch',
  ),
  Conflict.graphics => c.t(
    'Видеокарта корпусқа сыймайды',
    'Видеокарта длиннее корпуса',
    'GPU is too long',
  ),
  Conflict.cooler => c.t(
    'Салқындатқыш биік',
    'Кулер слишком высокий',
    'Cooler too tall',
  ),
  Conflict.thermal => c.t(
    'Салқындату жеткіліксіз',
    'Недостаточно охлаждения',
    'Cooling capacity too low',
  ),
  Conflict.power => c.t(
    'Қуат көзі әлсіз',
    'Недостаточно мощности',
    'Insufficient power supply',
  ),
  Conflict.format => c.t(
    'Плата корпусқа сыймайды',
    'Плата не помещается',
    'Board does not fit',
  ),
};

class Suggest extends StatefulWidget {
  const Suggest({super.key});
  @override
  State<Suggest> createState() => _SuggestState();
}

class _SuggestState extends State<Suggest> {
  Goal goal = Goal.gaming;
  double budget = 500000;
  String? cpu, gpu;
  Rig? rig;
  bool searched = false;
  final buttonKey = GlobalKey();
  void generate(Catalog cat) {
    setState(() {
      searched = true;
      rig = Rig.suggest(cat.parts, budget, goal, cpu: cpu, gpu: gpu);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = buttonKey.currentContext;
      if (target != null) {
        Scrollable.ensureVisible(
          target,
          alignment: 0.17,
          duration: Durations.medium2,
          curve: Curves.easeOut,
        );
      }
    });
  }

  void change(VoidCallback update) => setState(() {
    update();
    rig = null;
    searched = false;
  });
  @override
  Widget build(BuildContext c) {
    final cat = c.watch<Catalog>(), t = c.t;
    final choices = [
      t('Ойын', 'Игры', 'Gaming'),
      t('Монтаж', 'Монтаж', 'Editing'),
      t('Оқу', 'Учёба', 'Study'),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Smart Builder')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xff102447), Color(0xff154a9d)],
              ),
              borderRadius: BorderRadius.circular(21),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t('БЮДЖЕТ', 'БЮДЖЕТ', 'BUDGET'),
                  style: const TextStyle(
                    color: ice,
                    letterSpacing: 1.8,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  money(budget),
                  style: Theme.of(c).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                Slider(
                  min: 250000,
                  max: 1000000,
                  divisions: 150,
                  activeColor: ice,
                  inactiveColor: Colors.white24,
                  value: budget,
                  onChanged: (v) => change(() => budget = v.roundToDouble()),
                ),
                const Row(
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '250 000 ₸',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          '1 000 000 ₸',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Text(
            t('Қолдану мақсаты', 'Задачи', 'Purpose'),
            style: Theme.of(c).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: [
              for (final g in Goal.values)
                ChoiceChip(
                  showCheckmark: false,
                  avatar: Icon(
                    [
                      Icons.sports_esports_outlined,
                      Icons.movie_creation_outlined,
                      Icons.school_outlined,
                    ][g.index],
                    size: 16,
                  ),
                  label: Text(choices[g.index]),
                  selected: g == goal,
                  onSelected: (_) => change(() => goal = g),
                ),
            ],
          ),
          const SizedBox(height: 10),
          for (final k in [Kind.cpu, Kind.gpu])
            Row(
              children: [
                Expanded(child: Text(k.name.toUpperCase())),
                Expanded(
                  flex: 2,
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: (k == Kind.cpu ? cpu : gpu) ?? '',
                    items: [
                      DropdownMenuItem(
                        value: '',
                        child: Text(t('Кез келген', 'Любой', 'Any brand')),
                      ),
                      for (final brand in cat.of(k).map((p) => p.brand).toSet())
                        DropdownMenuItem(value: brand, child: Text(brand)),
                    ],
                    onChanged: (v) => change(() {
                      final brand = v == '' ? null : v;
                      if (k == Kind.cpu) {
                        cpu = brand;
                      } else {
                        gpu = brand;
                      }
                    }),
                  ),
                ),
              ],
            ),
          const SizedBox(height: 14),
          FilledButton.icon(
            key: const Key('generate'),
            onPressed: () => generate(cat),
            icon: Icon(Icons.auto_awesome, key: buttonKey),
            label: Text(t('Жинақ ұсыну', 'Подобрать сборку', 'Generate build')),
          ),
          if (searched && rig == null)
            Text(
              t(
                'Үйлесімді жинақ табылмады. Бюджетті немесе брендті өзгертіңіз.',
                'Нет подходящей сборки. Измените бюджет или бренд.',
                'No match. Adjust budget or brand.',
              ),
            ),
          if (rig case final result?) ...[
            const SizedBox(height: 18),
            Text(
              money(result.price),
              style: Theme.of(c).textTheme.headlineSmall,
            ),
            Text(
              '${t("Қалдық", "Остаток", "Remaining")}  ${money(budget - result.price)}',
            ),
            Text(
              [
                t(
                  'Басымдық видеокартаға беріледі.',
                  'Приоритет у видеокарты.',
                  'Prioritizes graphics performance.',
                ),
                t(
                  'Процессор мен жадқа басымдық беріледі.',
                  'Приоритет у процессора и памяти.',
                  'Prioritizes CPU and memory.',
                ),
                t(
                  'Бағасы төмен бөлшектерге басымдық беріледі.',
                  'Приоритет у доступных деталей.',
                  'Favors affordable parts.',
                ),
              ][goal.index],
            ),
            FilledButton.tonal(
              key: const Key('apply'),
              onPressed: () {
                c.read<Workspace>().load({
                  for (final p in result.parts.values) p.kind.name: p.id,
                });
                Navigator.pop(c, true);
              },
              child: Text(
                t(
                  'Ағымдағы жинақты ауыстыру',
                  'Заменить текущую сборку',
                  'Replace current build',
                ),
              ),
            ),
            for (final p in result.parts.values) PartTile(p),
          ],
        ],
      ),
    );
  }
}

class Bench extends StatelessWidget {
  const Bench({super.key});
  Future<void> save(BuildContext c) async {
    final ws = c.read<Workspace>();
    String title = '';
    final t = c.t;
    final name = await showDialog<String>(
      context: c,
      builder: (d) => AlertDialog(
        title: Text(t('Жинақ атауы', 'Название сборки', 'Build name')),
        content: TextField(
          maxLength: 35,
          autofocus: true,
          onChanged: (v) => title = v.trim(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d),
            child: Text(t('Бас тарту', 'Отмена', 'Cancel')),
          ),
          FilledButton(
            onPressed: () {
              if (title.isNotEmpty) Navigator.pop(d, title);
            },
            child: Text(t('Сақтау', 'Сохранить', 'Save')),
          ),
        ],
      ),
    );
    if (name != null && c.mounted) {
      if (ws.saved.containsKey(name)) {
        toast(c, t('Атау бос емес', 'Имя уже занято', 'Name already used'));
        return;
      }
      ws.save(name);
      toast(c, t('Сақталды', 'Сохранено', 'Saved'));
    }
  }

  @override
  Widget build(BuildContext c) {
    final ws = c.watch<Workspace>(), cat = c.watch<Catalog>(), t = c.t;
    final rig = Rig(ws.build.values.map(cat.find).whereType<Product>());
    final issues = rig.issues;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                t('Жинағым', 'Сборка', 'My build'),
                style: Theme.of(c).textTheme.headlineSmall,
              ),
            ),
            TextButton.icon(
              onPressed: () => open(c, const Suggest()),
              icon: const Icon(Icons.auto_awesome),
              label: const Text('Smart Builder'),
            ),
          ],
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      height: 168,
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          colors: [
                            blue.withValues(alpha: .18),
                            blue.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                    Hardware(height: 175, installed: rig.parts.keys.toSet()),
                  ],
                ),
                Text(
                  money(rig.price),
                  style: Theme.of(c).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  '${rig.parts.length} / 8    •    ${rig.parts.values.watts} W    •    PSU ≥ ${rig.requiredPower} W',
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(value: rig.parts.length / 8),
                const SizedBox(height: 12),
                if (issues.isEmpty)
                  Text(
                    rig.complete
                        ? t(
                            'Тексерілген параметрлер сәйкес',
                            'Проверенные параметры совместимы',
                            'Checked specs match',
                          )
                        : t(
                            'Бөлшектерді таңдаңыз',
                            'Выберите компоненты',
                            'Choose parts below',
                          ),
                  ),
                for (final issue in issues)
                  Text(
                    problem(c, issue),
                    style: TextStyle(color: Theme.of(c).colorScheme.error),
                  ),
              ],
            ),
          ),
        ),
        Wrap(
          spacing: 8,
          alignment: WrapAlignment.center,
          children: [
            OutlinedButton.icon(
              onPressed: rig.parts.isEmpty ? null : () => save(c),
              icon: const Icon(Icons.bookmark_border),
              label: Text(t('Сақтау', 'Сохранить', 'Save')),
            ),
            FilledButton.icon(
              onPressed: !rig.complete || issues.isNotEmpty
                  ? null
                  : () {
                      ws.addBuild();
                      toast(
                        c,
                        t(
                          '8 бөлшек қосылды',
                          'Добавлено 8 деталей',
                          '8 parts added',
                        ),
                      );
                    },
              icon: const Icon(Icons.add_shopping_cart),
              label: Text(t('Себетке', 'В корзину', 'Add to cart')),
            ),
          ],
        ),
        for (final k in Kind.values)
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.only(left: 8),
              leading: rig.parts[k] == null
                  ? Hardware(kind: k, height: 39)
                  : ProductPhoto(rig.parts[k]!, height: 49),
              title: Text(rig.parts[k]?.name ?? c.kind(k)),
              subtitle: rig.parts[k] == null
                  ? null
                  : Text(money(rig.parts[k]!.price)),
              trailing: rig.parts[k] == null
                  ? const Padding(
                      padding: EdgeInsets.only(right: 12),
                      child: Icon(Icons.add),
                    )
                  : IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => ws.remove(k),
                    ),
              onTap: () async {
                final item = await open<Product>(c, Store(kind: k, pick: true));
                if (item != null && c.mounted) ws.select(item);
              },
            ),
          ),
      ],
    );
  }
}
