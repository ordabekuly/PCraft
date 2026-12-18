import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

import '../providers/workspace.dart';
import 'welcome.dart';

class Nearby extends StatefulWidget {
  const Nearby({super.key});
  @override
  State<Nearby> createState() => _NearbyState();
}

class _NearbyState extends State<Nearby> {
  static const stores = [
    ('PCraft West', 43.2329, 76.8712),
    ('PCraft City', 43.2469, 76.9241),
    ('PCraft East', 43.259, 76.963),
  ];
  static const points = [
    (43.2389, 76.8897),
    (43.252, 76.945),
    (43.219, 76.898),
  ];
  (double, double) origin = points.first;
  int selected = 0;
  bool waiting = false;
  Future<void> locate() async {
    setState(() => waiting = true);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw StateError('disabled');
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm != LocationPermission.always &&
          perm != LocationPermission.whileInUse) {
        throw StateError('denied');
      }
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 12),
        ),
      );
      if (mounted) {
        setState(() {
          origin = (p.latitude, p.longitude);
          selected = -1;
        });
      }
    } catch (_) {
      if (mounted) {
        toast(
          context,
          context.t(
            'GPS қолжетімсіз. Ауданды таңдаңыз.',
            'Геолокация недоступна. Выберите район.',
            'Location unavailable. Choose an area.',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => waiting = false);
    }
  }

  @override
  Widget build(BuildContext c) {
    final t = c.t;
    final items = [
      for (final s in stores)
        (
          s,
          Geolocator.distanceBetween(origin.$1, origin.$2, s.$2, s.$3) / 1000,
        ),
    ]..sort((a, b) => a.$2.compareTo(b.$2));
    return Scaffold(
      appBar: AppBar(
        title: Text(t('Жақын дүкендер', 'Магазины рядом', 'Nearby stores')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            t(
              'Алматыдағы демо нүктелер. Қашықтық түзу сызықпен есептеледі.',
              'Демо-точки Алматы. Расстояние указано по прямой.',
              'Demo locations in Almaty. Distances are straight-line.',
            ),
          ),
          Wrap(
            spacing: 6,
            children: [
              for (final (i, s) in ['Сайран', 'Абай', 'Орбита'].indexed)
                ChoiceChip(
                  label: Text(s),
                  selected: selected == i,
                  onSelected: waiting
                      ? null
                      : (_) => setState(() {
                          selected = i;
                          origin = points[i];
                        }),
                ),
            ],
          ),
          FilledButton.icon(
            onPressed: waiting ? null : locate,
            icon: const Icon(Icons.my_location),
            label: Text(
              waiting
                  ? '…'
                  : t('Менің орным', 'Моё местоположение', 'Use my location'),
            ),
          ),
          for (final (s, d) in items)
            Card(
              child: ListTile(
                title: Text(s.$1),
                subtitle: Text('${d.toStringAsFixed(1)} km'),
                trailing: const Icon(Icons.map_outlined),
                onTap: () async {
                  try {
                    if (await launchUrl(
                      Uri.https('www.google.com', '/maps/search/', {
                        'api': '1',
                        'query': '${s.$2},${s.$3}',
                      }),
                    )) {
                      return;
                    }
                  } catch (_) {}
                  if (c.mounted) {
                    toast(
                      c,
                      t(
                        'Карта ашылмады',
                        'Карта не открылась',
                        'Cannot open map',
                      ),
                    );
                  }
                },
              ),
            ),
        ],
      ),
    );
  }
}
