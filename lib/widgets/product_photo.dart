import 'package:flutter/material.dart';

import '../models/product.dart';
import 'hardware.dart';

const photos = <String, String>{
  'board10': 'assets/parts/board10.jpg',
  'board8': 'assets/parts/board8.png',
  'board9': 'assets/parts/board9.jpg',
  'cooler23': 'assets/parts/cooler23.jpg',
  'cooler24': 'assets/parts/cooler24.jpg',
  'cpu1': 'assets/parts/cpu1.png',
  'cpu2': 'assets/parts/cpu2.png',
  'cpu3': 'assets/parts/cpu3.jpg',
  'cpu4': 'assets/parts/cpu4.jpg',
  'gpu5': 'assets/parts/gpu5.jpg',
  'gpu6': 'assets/parts/gpu6.png',
  'gpu7': 'assets/parts/gpu7.webp',
  'psu18': 'assets/parts/psu18.webp',
  'psu19': 'assets/parts/psu19.png',
  'psu20': 'assets/parts/psu20.png',
  'ram11': 'assets/parts/ram11.webp',
  'ram12': 'assets/parts/ram12.jpg',
  'ram13': 'assets/parts/ram13.png',
  'ram14': 'assets/parts/ram14.jpg',
  'ssd15': 'assets/parts/ssd15.webp',
  'ssd16': 'assets/parts/ssd16.jpg',
  'ssd17': 'assets/parts/ssd17.png',
  'tower21': 'assets/parts/tower21.jpg',
  'tower22': 'assets/parts/tower22.png',
};

class ProductPhoto extends StatelessWidget {
  final Product item;
  final double height;
  final double? width;
  final bool hero;
  const ProductPhoto(
    this.item, {
    super.key,
    this.height = 84,
    this.width,
    this.hero = false,
  });
  @override
  Widget build(BuildContext c) {
    final child = Container(
      width: width ?? height,
      height: height,
      padding: EdgeInsets.all(height * .07),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(height < 65 ? 11 : 18),
      ),
      child: Image.asset(
        photos[item.id] ?? 'assets/parts/${item.id}.jpg',
        semanticLabel: '${item.brand} ${item.name}',
        cacheWidth: height > 145 ? 860 : 340,
        fit: BoxFit.contain,
        errorBuilder: (_, e, st) => Hardware(kind: item.kind, height: height),
      ),
    );
    return hero ? Hero(tag: 'part-${item.id}', child: child) : child;
  }
}

class Brand extends StatelessWidget {
  const Brand({super.key});
  @override
  Widget build(BuildContext c) => const FittedBox(
    fit: BoxFit.scaleDown,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xff27bffe), Color(0xff1852fe)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.all(Radius.circular(10)),
          ),
          child: Padding(
            padding: EdgeInsets.all(6),
            child: Icon(Icons.memory_rounded, color: Colors.white, size: 21),
          ),
        ),
        SizedBox(width: 9),
        Text(
          'PCraft',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 25,
            letterSpacing: -1.2,
          ),
        ),
      ],
    ),
  );
}

/// A transparent case render sits over the rings. The builder has its own
/// layer renderer so parts can be individually installed and removed.
class Showcase extends StatelessWidget {
  final double height;
  final String asset;
  const Showcase({super.key, this.height = 230, this.asset = 'tower22'});
  @override
  Widget build(BuildContext c) => SizedBox(
    height: height,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                radius: .61,
                colors: [
                  const Color(0xff236dff).withValues(alpha: .74),
                  blue.withValues(alpha: 0),
                ],
              ),
            ),
          ),
        ),
        for (final scale in [.72, .91, 1.1])
          Transform.rotate(
            angle: -.48,
            child: Container(
              width: height * scale * 1.3,
              height: height * scale * .61,
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0x555eaeff)),
                borderRadius: BorderRadius.all(
                  Radius.elliptical(height, height * .6),
                ),
              ),
            ),
          ),
        Image.asset(
          photos[asset]!,
          height: height,
          cacheWidth: 700,
          fit: BoxFit.contain,
          errorBuilder: (_, e, st) => Hardware(height: height),
        ),
      ],
    ),
  );
}
