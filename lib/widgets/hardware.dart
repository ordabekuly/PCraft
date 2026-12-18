import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/product.dart';

const ice = Color(0xff62dbff);
const blue = Color(0xff2468fc);
const ink = Color(0xff080f1e);

class Hardware extends StatelessWidget {
  final Kind kind;
  final Set<Kind>? installed;
  final double height;
  const Hardware({
    super.key,
    this.kind = Kind.tower,
    this.installed,
    this.height = 155,
  });
  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    width: height * 1.25,
    child: CustomPaint(painter: _Illustration(kind, installed)),
  );
}

class _Illustration extends CustomPainter {
  final Kind kind;
  final Set<Kind>? installed;
  _Illustration(this.kind, this.installed);
  late Canvas c;
  static const black = Color(0xff020815),
      metal = Color(0xff273d60),
      silver = Color(0xff849ab9),
      deep = Color(0xff101f36);
  void box(
    double x,
    double y,
    double w,
    double h,
    Color color, [
    double r = 2,
  ]) {
    c.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
      Paint()..color = color,
    );
  }

  void poly(List<double> p, Color color) {
    final path = Path()..moveTo(p[0], p[1]);
    for (int i = 2; i < p.length; i += 2) {
      path.lineTo(p[i], p[i + 1]);
    }
    c.drawPath(path..close(), Paint()..color = color);
  }

  void fan(double x, double y, double r) {
    c.save();
    c.translate(x, y);
    c.drawCircle(Offset.zero, r, Paint()..color = black);
    final led = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * .115
      ..shader = const SweepGradient(
        colors: [ice, blue, Color(0xff8467fc), ice, blue, ice],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: r));
    c.drawCircle(
      Offset.zero,
      r * .85,
      Paint()
        ..color = blue
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * .35
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * .17),
    );
    c.drawCircle(Offset.zero, r * .88, led);
    for (var i = 0; i < 11; i++) {
      c.rotate(2 * math.pi / 11);
      c.drawPath(
        Path()
          ..moveTo(0, 0)
          ..quadraticBezierTo(r * .55, -r * .38, r * .74, 0)
          ..lineTo(r * .63, r * .24)
          ..quadraticBezierTo(r * .4, 0, 0, 0),
        Paint()..color = metal,
      );
    }
    c.drawCircle(Offset.zero, r * .28, Paint()..color = black);
    c.drawCircle(Offset.zero, r * .21, led..strokeWidth = 1);
    c.restore();
  }

  bool has(Kind k) => installed == null || installed!.contains(k);
  void tower() {
    poly([39, 30, 143, 16, 190, 33, 89, 51], metal);
    poly([39, 30, 143, 16, 143, 151, 39, 166], black);
    poly([143, 16, 190, 33, 190, 165, 143, 151], deep);
    poly([39, 166, 143, 151, 190, 165, 85, 182], black);
    c.save();
    c.translate(40, 31);
    c.skew(0, -.14);
    box(0, 0, 102, 133, metal);
    box(2, 2, 98, 129, black);
    if (has(Kind.board)) {
      box(8, 12, 80, 85, deep);
      for (int i = 0; i < 7; i++) {
        box(12, 17 + i * 3, 39, 1, metal);
      }
      for (int i = 0; i < 4; i++) {
        box(12, 66 + i * 7, 70, 3, metal);
      }
    }
    if (has(Kind.cpu)) {
      box(24, 32, 31, 30, silver);
      box(26, 34, 27, 26, metal);
    }
    if (has(Kind.cooler)) {
      fan(39, 45, 19);
    }
    if (has(Kind.ram)) {
      for (var x in [63.0, 70.0, 77.0]) {
        box(x, 23, 4, 39, blue);
        box(x, 25, 2, 34, ice);
      }
    }
    if (has(Kind.ssd)) {
      box(29, 67, 42, 5, silver);
    }
    if (has(Kind.gpu)) {
      box(5, 76, 87, 19, metal);
      box(8, 78, 81, 15, black);
      box(11, 80, 73, 2, ice);
      for (int i = 0; i < 12; i++) {
        box(13 + i * 3, 86, 1, 5, silver);
      }
    }
    if (has(Kind.psu)) {
      box(4, 104, 94, 25, deep);
      box(7, 106, 88, 1, blue);
      for (int i = 0; i < 12; i++) {
        box(15 + i * 4, 111, 2, 12, metal);
      }
    }
    poly([4, 2, 58, 2, 15, 130, 4, 130], const Color(0x1011caff));
    box(0, 0, 102, 1, ice);
    box(100, 0, 1, 132, blue);
    c.restore();
    c.save();
    c.translate(143, 17);
    c.skew(0, .34);
    box(0, 0, 47, 134, metal);
    box(2, 2, 43, 130, black);
    for (int i = 0; i < 3; i++) {
      fan(23, 25 + i * 41, 20);
    }
    box(45, 2, 1, 131, ice);
    c.restore();
    poly([39, 30, 89, 48, 190, 33, 143, 16], metal);
    poly([48, 30, 91, 44, 178, 32, 142, 19], deep);
    for (int i = 0; i < 10; i++) {
      box(92 + i * 4, 30 - i * .5, 2, 7, black);
    }
    box(144, 29, 11, 2, ice);
    // Transparent side window sits in front of the internal components.
    poly([39, 30, 143, 16, 143, 151, 39, 166], const Color(0x141492fe));
  }

  @override
  void paint(Canvas canvas, Size size) {
    c = canvas;
    c.save();
    final s = math.min(size.width / 230, size.height / 195);
    c.translate((size.width - 230 * s) / 2, (size.height - 195 * s) / 2);
    c.scale(s);
    c.drawCircle(
      const Offset(115, 99),
      87,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0x992370ff), Color(0x002370ff)],
        ).createShader(const Rect.fromLTWH(28, 12, 174, 174)),
    );
    if (kind == Kind.tower) {
      tower();
      c.restore();
      return;
    }
    c.translate(115, 98);
    c.rotate(-.16);
    c.skew(-.09, 0);
    switch (kind) {
      case Kind.gpu:
        box(-95, -35, 190, 77, silver, 6);
        box(-92, -33, 185, 72, deep, 6);
        box(-64, 42, 93, 6, const Color(0xffffce77));
        box(-100, -45, 5, 94, metal);
        for (int i = -1; i <= 1; i++) {
          fan(i * 60, 2, 30);
        }
        box(-79, -34, 160, 2, ice);
      case Kind.cpu:
        box(-55, -55, 110, 110, deep, 7);
        box(-52, -52, 104, 104, metal, 6);
        box(-42, -42, 84, 84, silver, 5);
        box(-39, -39, 78, 78, const Color(0xffccddee), 4);
        for (int i = -5; i <= 5; i++) {
          box(i * 8, 48, 4, 5, ice);
          box(-53, i * 8, 5, 4, ice);
        }
        box(-21, -8, 42, 4, metal);
        box(-12, 3, 24, 2, metal);
      case Kind.ram:
      case Kind.ssd:
        for (int i = 0; i < (kind == Kind.ram ? 2 : 1); i++) {
          c.translate(i * 10, i * 33);
          box(-88, -34, 176, 55, metal, 5);
          box(-84, -31, 168, 49, black);
          box(-82, -32, 164, 4, ice);
          box(-80, 21, 144, 5, const Color(0xffffcb73));
          for (int j = 0; j < 7; j++) {
            box(-79 + j * 23, -20, 20, 30, deep);
          }
        }
      case Kind.board:
        box(-63, -66, 126, 132, metal);
        box(-60, -63, 120, 126, deep);
        box(-39, -45, 50, 50, silver);
        box(-36, -42, 44, 44, black);
        for (int j = 0; j < 4; j++) {
          box(18 + j * 9, -50, 5, 64, blue);
          box(-47, 20 + j * 10, 90, 4, silver);
        }
      case Kind.psu:
      case Kind.cooler:
        box(-64, -52, 128, 108, silver);
        box(-61, -49, 122, 102, deep);
        fan(0, 1, 49);
      default:
        break;
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_Illustration old) =>
      old.kind != kind || old.installed != installed;
}
