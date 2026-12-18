import '../models/product.dart';

enum Goal { gaming, creation, daily }

enum Conflict { socket, memory, graphics, cooler, thermal, power, format }

class Rig {
  final Map<Kind, Product> parts;
  Rig(Iterable<Product> values) : parts = {for (final p in values) p.kind: p};
  int get requiredPower => (parts.values.watts * 1.25).ceil();
  double get price => parts.values.total;
  bool get complete => parts.length == Kind.values.length;

  List<Conflict> get issues {
    final cpu = parts[Kind.cpu],
        board = parts[Kind.board]?.spec,
        ram = parts[Kind.ram]?.spec,
        gpu = parts[Kind.gpu]?.spec,
        tower = parts[Kind.tower]?.spec,
        cooler = parts[Kind.cooler]?.spec,
        psu = parts[Kind.psu]?.spec;
    return [
      if (cpu != null && board != null && cpu.spec['socket'] != board['socket'])
        Conflict.socket,
      if (ram != null && board != null && board['ram'] != ram['ram'])
        Conflict.memory,
      if (gpu != null && tower != null && gpu['mm'] > tower['mm'])
        Conflict.graphics,
      if (cooler != null && tower != null && cooler['height'] > tower['height'])
        Conflict.cooler,
      if (cpu != null && cooler != null && cpu.watts > cooler['tdp'])
        Conflict.thermal,
      if (psu != null && psu['capacity'] < requiredPower) Conflict.power,
      if (board != null &&
          tower != null &&
          board['format'] == 'ATX' &&
          tower['format'] == 'mATX')
        Conflict.format,
    ];
  }

  // Search the small demo catalog, pruning branches as soon as a rule fails.
  static Rig? suggest(
    List<Product> catalog,
    num budget,
    Goal goal, {
    String? cpu,
    String? gpu,
  }) {
    final weights = switch (goal) {
      Goal.gaming => [4, 10, 1, 2, 1, 0, 0, 1],
      Goal.creation => [8, 3, 1, 6, 5, 0, 0, 1],
      Goal.daily => [4, 0, 0, 2, 4, 0, 0, 0],
    };
    final groups = [
      for (final k in Kind.values)
        catalog
            .where(
              (p) =>
                  p.kind == k &&
                  (k != Kind.cpu || cpu == null || cpu == p.brand) &&
                  (k != Kind.gpu || gpu == null || gpu == p.brand),
            )
            .toList(),
    ];
    Rig? best;
    double top = double.negativeInfinity;
    final selected = <Product>[];
    void visit(int index, int score) {
      final rig = Rig(selected);
      if (rig.price > budget || rig.issues.isNotEmpty) return;
      if (rig.complete) {
        final value = score - rig.price / (goal == Goal.daily ? 220 : 1600);
        if (value > top) {
          top = value;
          best = rig;
        }
        return;
      }
      for (final part in groups[index]) {
        selected.add(part);
        visit(index + 1, score + weights[index] * part.score);
        selected.removeLast();
      }
    }

    visit(0, 0);
    return best;
  }
}
