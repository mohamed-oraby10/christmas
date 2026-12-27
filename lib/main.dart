import 'dart:math';

import 'package:flutter/material.dart';

void main() => runApp(
  const MaterialApp(debugShowCheckedModeBanner: false, home: ZipperScreen()),
);

class ZipperScreen extends StatefulWidget {
  const ZipperScreen({super.key});

  @override
  State<ZipperScreen> createState() => _ZipperScreenState();
}

class _ZipperScreenState extends State<ZipperScreen>
    with TickerProviderStateMixin {
  late final AnimationController _zip = AnimationController(vsync: this);

  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  )..repeat();

  @override
  void dispose() {
    _zip.dispose();
    _loop.dispose();
    super.dispose();
  }

  void _animateTo(double target) => _zip.animateTo(
    target,
    duration: const Duration(milliseconds: 1400),
    curve: Curves.easeInOutCubic,
  );

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;
    final top = MediaQuery.paddingOf(context).top;

    return Scaffold(
      body: GestureDetector(
        onVerticalDragUpdate: (d) => _zip.value += d.delta.dy / (height * 2),
        onVerticalDragEnd: (d) {
          final v = d.primaryVelocity ?? 0;
          if (v > 300) {
            _animateTo(1);
          } else if (v < -300) {
            _animateTo(0);
          } else {
            _animateTo(_zip.value > 0.2 ? 1 : 0);
          }
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(painter: ChristmasPainter(_loop)),
            CustomPaint(painter: ZipperPainter(_zip, top + 24)),
          ],
        ),
      ),
    );
  }
}

/// السوستة: نصين قماش بيتفتحوا على شكل V من فوق لتحت
class ZipperPainter extends CustomPainter {
  ZipperPainter(this.progress, this.startY) : super(repaint: progress);

  final Animation<double> progress;
  final double startY;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height, cx = w / 2;
    final p = progress.value;
    // مكان السحاب (بينزل لحد ضعف طول الشاشة علشان تفتح كلها)
    final sy = startY + p * (h * 2 - startY);
    // نص عرض الفتحة عند أي ارتفاع
    double half(double y) => p == 0 ? 0 : w * max(0.0, sy - y) / h;

    final fabric = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF6E0F1F), Color(0xFFB3202F), Color(0xFF6E0F1F)],
      ).createShader(Offset.zero & size);

    for (final side in [-1.0, 1.0]) {
      final edge = side < 0 ? 0.0 : w;
      final path = Path()
        ..moveTo(edge, 0)
        ..lineTo(cx + side * half(0), 0);
      if (sy < h) {
        path
          ..lineTo(cx, sy)
          ..lineTo(cx, h);
      } else {
        path.lineTo(cx + side * half(h), h);
      }
      path
        ..lineTo(edge, h)
        ..close();
      canvas.drawPath(path, fabric);
    }

    // سنان السوستة
    final tooth = Paint()..color = const Color(0xFFE9C46A);
    void drawTooth(double x, double y) => canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(x, y), width: 12, height: 6),
        const Radius.circular(2),
      ),
      tooth,
    );

    for (double y = 0; y < h; y += 8) {
      final leftTurn = (y ~/ 8).isEven;
      if (y < sy) {
        // الجزء المفتوح: سنان على الحرفين
        drawTooth(cx + (leftTurn ? -1 : 1) * (half(y) + 3), y);
      } else {
        // الجزء المقفول: سنان متعشقة في النص
        drawTooth(cx + (leftTurn ? -3 : 3), y);
      }
    }

    // السحاب والدلاية
    if (sy < h + 80) {
      final body = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, sy), width: 34, height: 40),
        const Radius.circular(10),
      );
      canvas.drawRRect(body, Paint()..color = const Color(0xFFF4D58D));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(cx - 11, sy + 14, 22, 52),
          const Radius.circular(11),
        ),
        Paint()
          ..color = const Color(0xFFD4A53A)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7,
      );
    }
  }

  @override
  bool shouldRepaint(ZipperPainter old) => old.startY != startY;
}

/// المشهد: سما، قمر، أرض تلج، شجرة بلمبات، وتلج بينزل
class ChristmasPainter extends CustomPainter {
  ChristmasPainter(this.time) : super(repaint: time);

  final Animation<double> time;

  static final List<_Flake> _flakes = () {
    final r = Random(7);
    return List.generate(
      160,
      (_) => _Flake(
        r.nextDouble(),
        r.nextDouble(),
        1 + r.nextDouble() * 2.5,
        1 + r.nextInt(3),
        r.nextDouble() * 2 * pi,
      ),
    );
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height, cx = w / 2, t = time.value;

    // السما
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF07122B), Color(0xFF24456B)],
        ).createShader(Offset.zero & size),
    );

    // القمر
    final moon = Offset(w * 0.82, h * 0.2);
    canvas.drawCircle(moon, 44, Paint()..color = const Color(0x22FFF4CC));
    canvas.drawCircle(moon, 26, Paint()..color = const Color(0xFFFFF4CC));

    // الأرض
    final ground = Path()
      ..moveTo(0, h * 0.82)
      ..quadraticBezierTo(w * 0.3, h * 0.76, cx, h * 0.81)
      ..quadraticBezierTo(w * 0.75, h * 0.86, w, h * 0.79)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(ground, Paint()..color = const Color(0xFFE8F1FA));

    _tree(canvas, size, t);
    _santa(canvas, size, t);

    // الهدايا: تحت الشجرة وجمب بابا نويل
    final u = min(w, h * 0.55);
    void gift(double x, double bottom, double s, Color box, Color ribbon) {
      final rect = Rect.fromLTWH(x - s / 2, h * bottom - s, s, s);
      final fill = Paint()..color = box;
      final band = Paint()..color = ribbon;
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(3)),
        fill,
      );
      canvas.drawRect(Rect.fromLTWH(x - s * 0.08, rect.top, s * 0.16, s), band);
      // الغطا
      canvas.drawRect(
        Rect.fromLTWH(rect.left - 2, rect.top, s + 4, s * 0.2),
        fill,
      );
      canvas.drawRect(
        Rect.fromLTWH(x - s * 0.08, rect.top, s * 0.16, s * 0.2),
        band,
      );
      // الفيونكة
      for (final d in [-1.0, 1.0]) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(x + d * s * 0.13, rect.top - s * 0.08),
            width: s * 0.28,
            height: s * 0.18,
          ),
          band,
        );
      }
    }

    const red = Color(0xFFC1121F), blue = Color(0xFF3A6EA5);
    const gold = Color(0xFFFFD23F), purple = Color(0xFF7B2CBF);
    const white = Color(0xFFFFF4E0), green = Color(0xFF2A9D5B);
    gift(w * 0.13, 0.855, u * 0.13, red, gold);
    gift(w * 0.27, 0.87, u * 0.09, blue, white);
    gift(w * 0.57, 0.865, u * 0.11, purple, gold);
    gift(w * 0.91, 0.885, u * 0.13, green, red);
    gift(w * 0.79, 0.905, u * 0.085, red, white);
    gift(w * 0.68, 0.895, u * 0.07, gold, blue);

    // التلج
    final snow = Paint()..color = const Color(0xDDFFFFFF);
    for (final f in _flakes) {
      final y = ((f.y + t * f.speed) % 1.0) * h;
      final x = f.x * w + sin(2 * pi * t * 3 + f.phase) * 12;
      canvas.drawCircle(Offset(x, y), f.radius, snow);
    }
  }

  void _tree(Canvas canvas, Size size, double t) {
    final w = size.width, h = size.height;
    final cx = w * 0.37, base = h * 0.82;
    final th = min(h * 0.56, w * 1.05);
    final tw = th * 0.64;
    final apex = base - th;

    // الجذع
    canvas.drawRect(
      Rect.fromLTWH(cx - tw * 0.07, base - th * 0.12, tw * 0.14, th * 0.13),
      Paint()..color = const Color(0xFF6B4226),
    );

    const colors = [
      Color(0xFFFF4D5A),
      Color(0xFFFFD23F),
      Color(0xFF4CC9F0),
      Color(0xFFFF8FD0),
    ];

    // 4 طبقات: من تحت لفوق
    for (var i = 0; i < 4; i++) {
      final top = apex + th * (0.51 - i * 0.17);
      final bottom = apex + th * (0.91 - i * 0.19);
      final half = tw * (0.5 - i * 0.08);

      // حرف سفلي مموج
      final path = Path()
        ..moveTo(cx, top)
        ..quadraticBezierTo(
          cx + half * 0.35,
          bottom - th * 0.09,
          cx + half,
          bottom,
        );
      const waves = 6;
      final step = half * 2 / waves;
      for (var k = 1; k <= waves; k++) {
        final x = cx + half - step * k;
        path.quadraticBezierTo(x + step / 2, bottom + th * 0.045, x, bottom);
      }
      path.quadraticBezierTo(cx - half * 0.35, bottom - th * 0.09, cx, top);

      canvas.drawPath(
        path,
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0xFF2FA66A), Color(0xFF157A4C), Color(0xFF094A30)],
          ).createShader(Rect.fromLTRB(cx - half, top, cx + half, bottom)),
      );

      // شريط دهبي
      canvas.drawPath(
        Path()
          ..moveTo(cx - half * 0.6, bottom - th * 0.09)
          ..quadraticBezierTo(
            cx,
            bottom + th * 0.01,
            cx + half * 0.65,
            bottom - th * 0.05,
          ),
        Paint()
          ..color = const Color(0xFFFFE08A)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );

      // كور بتلمع
      final count = 6 - i;
      for (var j = 0; j < count; j++) {
        final f = j / (count - 1);
        final pos = Offset(
          cx + (f - 0.5) * half * 1.55,
          bottom - th * 0.035 + sin(f * pi) * th * 0.02,
        );
        final glow = (sin(2 * pi * t * 12 + i * 2 + j * 1.7) + 1) / 2;
        final c = colors[(i + j) % colors.length];
        canvas.drawCircle(
          pos,
          7 + glow * 6,
          Paint()..color = c.withAlpha((glow * 90).round()),
        );
        canvas.drawCircle(pos, th * 0.017, Paint()..color = c);
        canvas.drawCircle(
          pos.translate(-th * 0.005, -th * 0.005),
          th * 0.004,
          Paint()..color = const Color(0xCCFFFFFF),
        );
      }
    }

    // النجمة
    final r = th * 0.06 * (1 + 0.08 * sin(2 * pi * t * 8));
    final star = Path();
    for (var i = 0; i < 10; i++) {
      final a = -pi / 2 + i * pi / 5;
      final d = i.isEven ? r : r * 0.45;
      final x = cx + cos(a) * d, y = apex + sin(a) * d;
      i == 0 ? star.moveTo(x, y) : star.lineTo(x, y);
    }
    star.close();
    canvas.drawCircle(
      Offset(cx, apex),
      r * 1.8,
      Paint()..color = const Color(0x33FFE08A),
    );
    canvas.drawPath(star, Paint()..color = const Color(0xFFFFD23F));
  }

  /// بابا نويل مرسوم على مساحة 100×160 وبعدين بيتكبر
  void _santa(Canvas canvas, Size size, double t) {
    final w = size.width, h = size.height;
    final k = min(w * 0.34 / 100, h * 0.27 / 160);
    canvas.save();
    canvas.translate(w * 0.79 - 50 * k, h * 0.855 - 160 * k);
    canvas.scale(k);

    final red = Paint()..color = const Color(0xFFD62828);
    final white = Paint()..color = const Color(0xFFFDFDFD);
    final black = Paint()..color = const Color(0xFF1B1B1F);
    final skin = Paint()..color = const Color(0xFFF2BE9B);
    final gold = Paint()..color = const Color(0xFFFFD23F);

    void box(double x, double y, double bw, double bh, Paint p) =>
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, y, bw, bh),
            const Radius.circular(7),
          ),
          p,
        );
    void dot(double x, double y, double r, Paint p) =>
        canvas.drawCircle(Offset(x, y), r, p);

    // الرجلين والبوت
    box(29, 128, 17, 22, red);
    box(54, 128, 17, 22, red);
    box(22, 146, 26, 14, black);
    box(52, 146, 26, 14, black);

    // دراع شمال ثابت
    canvas.save();
    canvas.translate(26, 80);
    canvas.rotate(0.45);
    box(-8, 0, 16, 42, red);
    box(-9, 36, 18, 9, white);
    dot(0, 50, 8, black);
    canvas.restore();

    // دراع يمين بيشاور
    canvas.save();
    canvas.translate(74, 82);
    canvas.rotate(-2.3 + sin(2 * pi * t * 10) * 0.3);
    box(-8, 0, 16, 42, red);
    box(-9, 36, 18, 9, white);
    dot(0, 50, 8, black);
    canvas.restore();

    // الجسم والحزام
    canvas.drawOval(const Rect.fromLTWH(18, 66, 64, 76), red);
    box(45, 70, 10, 66, white);
    box(20, 108, 60, 12, black);
    box(42, 106, 16, 16, gold);
    box(46, 110, 8, 8, black);

    // الوش
    dot(50, 49, 22, skin);
    // الدقن
    for (final c in const [
      [31.0, 62.0, 11.0],
      [40.0, 72.0, 13.0],
      [52.0, 77.0, 14.0],
      [63.0, 71.0, 13.0],
      [70.0, 61.0, 11.0],
      [50.0, 68.0, 14.0],
    ]) {
      dot(c[0], c[1], c[2], white);
    }
    // العيون والخدود والمناخير والشنب
    dot(42, 45, 2.8, black);
    dot(58, 45, 2.8, black);
    final cheek = Paint()..color = const Color(0x66E5383B);
    dot(35, 53, 5, cheek);
    dot(65, 53, 5, cheek);
    canvas.drawOval(const Rect.fromLTWH(32, 55, 20, 11), white);
    canvas.drawOval(const Rect.fromLTWH(48, 55, 20, 11), white);
    dot(50, 53, 5.5, Paint()..color = const Color(0xFFE5898B));

    // الطاقية
    canvas.drawPath(
      Path()
        ..moveTo(27, 34)
        ..quadraticBezierTo(42, -4, 70, 8)
        ..quadraticBezierTo(84, 14, 88, 34)
        ..quadraticBezierTo(76, 22, 73, 34)
        ..close(),
      red,
    );
    box(25, 29, 50, 11, white);
    dot(88, 36, 8, white);

    canvas.restore();
  }

  @override
  bool shouldRepaint(ChristmasPainter old) => false;
}

class _Flake {
  const _Flake(this.x, this.y, this.radius, this.speed, this.phase);
  final double x, y, radius, phase;
  final int speed;
}
