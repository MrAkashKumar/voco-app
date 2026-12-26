import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../shared/art.dart';

enum StudyScene { search, saved, pause, completed }

/// A decorative spot illustration, sized independently of the action labels.
class StudyArt extends StatelessWidget {
  const StudyArt(this.scene, {super.key, this.height = 166});
  final StudyScene scene;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (!VocoArt.fits(context)) return const SizedBox.shrink();
    return ExcludeSemantics(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height < 680 ? height * .72 : height,
        child: FittedBox(
          child: CustomPaint(size: const Size(320, 168), painter: _Spot(scene)),
        ),
      ),
    );
  }
}

class _Spot extends CustomPainter {
  const _Spot(this.scene);
  final StudyScene scene;
  static const pine = Color(0xff003e38);
  static const green = Color(0xff00816b);
  static const mint = Color(0xffb8e8ca);
  static const gold = Color(0xffffca2c);
  static const amber = Color(0xffef9d12);
  static const ivory = Color(0xfffff9e7);

  @override
  void paint(Canvas canvas, Size size) {
    if (scene == StudyScene.completed) {
      _celebrate(canvas);
      return;
    }
    _ground(canvas);
    for (final direction in [-1.0, 1.0]) {
      canvas.save();
      canvas.translate(156, 0);
      canvas.scale(direction, 1);
      _pages(canvas);
      canvas.restore();
    }
    if (scene == StudyScene.search) {
      _lens(canvas);
    } else if (scene == StudyScene.saved) {
      _ribbon(canvas);
    }
    _rays(canvas, scene == StudyScene.search ? 257 : 235, 26);
  }

  void _ground(Canvas c) {
    c.drawPath(
      Path()
        ..moveTo(22, 141)
        ..quadraticBezierTo(70, 72, 218, 73)
        ..cubicTo(308, 53, 348, 147, 258, 153)
        ..quadraticBezierTo(16, 177, 22, 141),
      Paint()..color = mint,
    );
    for (var i = 0; i < 3; i++) {
      c.save();
      c.translate(85, 119);
      c.rotate(-1.38 + i * .55);
      c.drawOval(
        const Rect.fromLTWH(-16, -80, 32, 78),
        Paint()..color = i == 1 ? pine : green,
      );
      c.restore();
    }
  }

  void _pages(Canvas c) {
    final cover = Path()
      ..moveTo(-1, 151)
      ..quadraticBezierTo(44, 134, 106, 145)
      ..quadraticBezierTo(117, 146, 113, 134)
      ..lineTo(91, 49)
      ..quadraticBezierTo(38, 41, -1, 67)
      ..close();
    c.drawPath(cover, Paint()..color = pine);
    c.drawPath(
      Path()
        ..moveTo(0, 143)
        ..quadraticBezierTo(46, 120, 104, 136)
        ..lineTo(88, 49)
        ..lineTo(0, 62)
        ..close(),
      Paint()..color = green,
    );
    c.drawPath(
      Path()
        ..moveTo(0, 136)
        ..quadraticBezierTo(34, 114, 97, 129)
        ..lineTo(83, 37)
        ..quadraticBezierTo(39, 24, 0, 50)
        ..close(),
      Paint()..color = ivory,
    );
    final rule = Paint()
      ..color = const Color(0xff9fcab6)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (var i = 0; i < 5; i++) {
      final y = 60.0 + i * 13;
      c.drawPath(
        Path()
          ..moveTo(14, y)
          ..quadraticBezierTo(35, y - 12, 66 + i * 1.4, y - 8),
        rule,
      );
    }
  }

  void _lens(Canvas c) {
    final handle = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 20;
    c.drawLine(
      const Offset(242, 102),
      const Offset(277, 144),
      handle..color = amber,
    );
    c.drawLine(
      const Offset(241, 99),
      const Offset(277, 140),
      handle..color = gold,
    );
    const center = Offset(217, 74);
    c.drawCircle(center, 48, Paint()..color = pine);
    c.drawCircle(center, 45, Paint()..color = green);
    c.drawCircle(center, 34, Paint()..color = const Color(0xc0d7fae7));
    c.drawArc(
      Rect.fromCircle(center: center, radius: 25),
      3.43,
      1.1,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = ivory
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
  }

  void _ribbon(Canvas c) {
    final ribbon = Path()
      ..moveTo(180, 39)
      ..lineTo(189, 115)
      ..lineTo(208, 98)
      ..lineTo(231, 111)
      ..lineTo(218, 34)
      ..quadraticBezierTo(199, 31, 180, 39);
    c.drawPath(ribbon.shift(const Offset(3, 3)), Paint()..color = amber);
    c.drawPath(ribbon, Paint()..color = gold);
  }

  void _rays(Canvas c, double x, double y) {
    final brush = Paint()
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..color = gold;
    c.save();
    c.translate(x, y);
    for (var i = 0; i < 3; i++) {
      c.drawLine(const Offset(4, -3), const Offset(14, -14), brush);
      c.rotate(.58);
    }
    c.restore();
  }

  void _celebrate(Canvas c) {
    c.drawPath(
      Path()
        ..moveTo(14, 158)
        ..cubicTo(65, 86, 102, 119, 162, 138)
        ..quadraticBezierTo(261, 76, 308, 158)
        ..close(),
      Paint()..color = green,
    );
    for (final sign in [-1.0, 1.0]) {
      c.save();
      c.translate(160, 0);
      c.scale(sign, 1);
      for (var i = 0; i < 5; i++) {
        c.drawCircle(
          Offset(41.0 + 17 * i, i.isEven ? 33 + 9.0 * i : 61 + 6.0 * i),
          4,
          Paint()..color = i.isEven ? green : gold,
        );
      }
      c.drawPath(
        Path()
          ..moveTo(69, 108)
          ..quadraticBezierTo(75, 65, 108, 92),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..color = gold
          ..strokeCap = StrokeCap.round,
      );
      c.restore();
    }
    final star = Path();
    for (var i = 0; i < 10; i++) {
      final angle = i * math.pi / 5 - math.pi / 2;
      final radius = i.isEven ? 68.0 : 37.0;
      final x = 160 + radius * math.cos(angle);
      final y = 86 + radius * math.sin(angle);
      if (i == 0) {
        star.moveTo(x, y);
      } else {
        star.lineTo(x, y);
      }
    }
    star.close();
    c.drawPath(star.shift(const Offset(0, 5)), Paint()..color = amber);
    c.drawPath(star, Paint()..color = gold);
  }

  @override
  bool shouldRepaint(_Spot oldDelegate) => oldDelegate.scene != scene;
}
