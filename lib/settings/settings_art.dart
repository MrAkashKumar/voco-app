import 'package:material_ui/material_ui.dart';

import '../shared/art.dart';

enum SettingsScene { appearance, storage, privacy, export }

/// Decorative spot illustrations share a fixed canvas and scale uniformly.
class SettingsArt extends StatelessWidget {
  const SettingsArt(this.scene, {super.key});
  final SettingsScene scene;

  @override
  Widget build(BuildContext context) {
    if (!VocoArt.fits(context)) return const SizedBox.shrink();
    final short = MediaQuery.sizeOf(context).height < 680;
    return ExcludeSemantics(
      child: SizedBox(
        height: short
            ? 100
            : scene == SettingsScene.export
            ? 126
            : 158,
        child: FittedBox(
          child: CustomPaint(
            size: const Size(340, 160),
            painter: _ScenePainter(scene),
          ),
        ),
      ),
    );
  }
}

class _ScenePainter extends CustomPainter {
  const _ScenePainter(this.scene);
  final SettingsScene scene;
  static const green = Color(0xff006856);
  static const ink = Color(0xff053d37);
  static const mint = Color(0xff95dbb8);
  static const yellow = Color(0xffffcc29);
  static const paper = Color(0xfffffbef);

  @override
  void paint(Canvas c, Size size) {
    if (scene == SettingsScene.appearance) {
      _sky(c);
    } else {
      _hills(c);
      switch (scene) {
        case SettingsScene.storage:
          _phone(c);
        case SettingsScene.privacy:
          _shield(c);
        case SettingsScene.export:
          _report(c);
        case SettingsScene.appearance:
          break;
      }
    }
  }

  void _fill(Canvas c, Path path, Color color) =>
      c.drawPath(path, Paint()..color = color);

  void _line(Canvas c, Path path, Color color, [double width = 4]) =>
      c.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );

  void _box(Canvas c, Rect rect, Color color, double radius) => c.drawRRect(
    RRect.fromRectAndRadius(rect, Radius.circular(radius)),
    Paint()..color = color,
  );

  void _hills(Canvas c) {
    _fill(
      c,
      Path()
        ..moveTo(0, 155)
        ..cubicTo(20, 76, 64, 66, 154, 146)
        ..quadraticBezierTo(210, 84, 340, 151)
        ..close(),
      mint,
    );
    _fill(
      c,
      Path()
        ..moveTo(112, 155)
        ..cubicTo(196, 114, 349, -74, 339, 155)
        ..close(),
      green,
    );
    _fill(
      c,
      Path()
        ..moveTo(0, 155)
        ..quadraticBezierTo(40, 83, 221, 155)
        ..close(),
      ink,
    );
    _rays(c, 104, 62);
  }

  void _rays(Canvas c, double x, double y) {
    c.save();
    c.translate(x, y);
    _line(
      c,
      Path()
        ..moveTo(-8, 0)
        ..lineTo(-38, -8)
        ..moveTo(-6, -12)
        ..lineTo(-31, -32)
        ..moveTo(0, -23)
        ..lineTo(-12, -47),
      yellow,
      6,
    );
    c.restore();
  }

  void _phone(Canvas c) {
    c.save();
    c.translate(167, 82);
    c.rotate(-.14);
    _box(
      c,
      const Rect.fromLTWH(-74, -25, 107, 106),
      const Color(0xffeea66d),
      22,
    );
    for (var i = 0; i < 4; i++) {
      _box(
        c,
        Rect.fromLTWH(22, -31 + i * 25, 44, 22),
        const Color(0xffffbd83),
        11,
      );
    }
    _box(c, const Rect.fromLTWH(-49, -76, 99, 151), ink, 15);
    _box(c, const Rect.fromLTWH(-42, -69, 85, 137), paper, 9);
    _box(c, const Rect.fromLTWH(-17, -66, 34, 4), ink, 2);
    _line(
      c,
      Path()
        ..moveTo(-14, -6)
        ..lineTo(-14, -17)
        ..cubicTo(-14, -37, 14, -37, 14, -17)
        ..lineTo(14, -6),
      green,
      7,
    );
    _box(c, const Rect.fromLTWH(-25, -10, 50, 42), green, 7);
    c.drawCircle(const Offset(0, 7), 6, Paint()..color = paper);
    _line(
      c,
      Path()
        ..moveTo(0, 7)
        ..lineTo(0, 18),
      paper,
      5,
    );
    c.restore();
  }

  void _shield(Canvas c) {
    final shield = Path()
      ..moveTo(170, 4)
      ..quadraticBezierTo(199, 24, 244, 28)
      ..quadraticBezierTo(242, 123, 170, 158)
      ..quadraticBezierTo(98, 123, 96, 28)
      ..quadraticBezierTo(141, 24, 170, 4)
      ..close();
    _fill(c, shield, mint);
    c.save();
    c.translate(170, 81);
    c.scale(.84);
    c.translate(-170, -81);
    _fill(c, shield, green);
    c.clipPath(shield);
    c.drawRect(const Rect.fromLTWH(170, 0, 85, 160), Paint()..color = ink);
    c.restore();
    _line(
      c,
      Path()
        ..moveTo(140, 78)
        ..lineTo(161, 99)
        ..lineTo(201, 56),
      yellow,
      14,
    );
  }

  void _report(Canvas c) {
    c.save();
    c.translate(152, 84);
    c.rotate(-.08);
    final file = Path()
      ..moveTo(-58, 70)
      ..lineTo(-58, -74)
      ..lineTo(27, -74)
      ..lineTo(59, -42)
      ..lineTo(59, 70)
      ..close();
    _fill(c, file, paper);
    _line(c, file, ink, 6);
    _line(
      c,
      Path()
        ..moveTo(26, -72)
        ..lineTo(26, -41)
        ..lineTo(57, -41),
      ink,
    );
    _box(c, const Rect.fromLTWH(-42, -30, 84, 14), green, 2);
    for (var i = 0; i < 4; i++) {
      _line(
        c,
        Path()
          ..moveTo(-41, -16 + i * 19)
          ..lineTo(41, -16 + i * 19)
          ..moveTo(-41 + i * 27, -16)
          ..lineTo(-41 + i * 27, 41),
        green,
        3,
      );
    }
    c.restore();
    final arrow = Path()
      ..moveTo(186, 126)
      ..quadraticBezierTo(196, 77, 244, 71)
      ..lineTo(244, 48)
      ..lineTo(287, 82)
      ..lineTo(244, 113)
      ..lineTo(244, 94)
      ..quadraticBezierTo(215, 93, 186, 126)
      ..close();
    _line(c, arrow, paper, 8);
    _fill(c, arrow, yellow);
  }

  void _sky(Canvas c) {
    c.save();
    c.translate(91, 91);
    for (var i = 0; i < 14; i++) {
      _line(
        c,
        Path()
          ..moveTo(0, -67)
          ..lineTo(0, -82),
        yellow,
        5,
      );
      c.rotate(.4488);
    }
    c.restore();
    c.drawCircle(const Offset(91, 91), 55, Paint()..color = yellow);
    _fill(
      c,
      Path()
        ..moveTo(137, 155)
        ..cubicTo(185, 96, 179, 7, 340, 0)
        ..lineTo(340, 155)
        ..close(),
      ink,
    );
    c.drawCircle(const Offset(257, 85), 48, Paint()..color = mint);
    c.drawCircle(const Offset(236, 71), 41, Paint()..color = ink);
    for (final x in [91.0, 286.0]) {
      _line(
        c,
        Path()
          ..moveTo(x - 20, 84)
          ..quadraticBezierTo(x - 14, 88, x - 8, 84)
          ..moveTo(x + 3, 84)
          ..quadraticBezierTo(x + 9, 88, x + 15, 84)
          ..moveTo(x - 10, 96)
          ..quadraticBezierTo(x - 3, 104, x + 5, 96),
        ink,
        3,
      );
    }
    for (final point in const [
      Offset(213, 63),
      Offset(235, 97),
      Offset(309, 27),
    ]) {
      c.save();
      c.translate(point.dx, point.dy);
      _fill(
        c,
        Path()
          ..moveTo(0, -14)
          ..lineTo(4, -4)
          ..lineTo(11, 0)
          ..lineTo(4, 4)
          ..lineTo(0, 14)
          ..lineTo(-4, 4)
          ..lineTo(-11, 0)
          ..lineTo(-4, -4)
          ..close(),
        yellow,
      );
      c.restore();
    }
    _fill(
      c,
      Path()
        ..moveTo(0, 155)
        ..lineTo(0, 102)
        ..quadraticBezierTo(52, 94, 93, 154)
        ..quadraticBezierTo(148, 112, 207, 155)
        ..close(),
      green,
    );
    _fill(
      c,
      Path()
        ..moveTo(134, 155)
        ..quadraticBezierTo(174, 103, 246, 155)
        ..quadraticBezierTo(298, 119, 340, 143)
        ..lineTo(340, 155)
        ..close(),
      mint,
    );
  }

  @override
  bool shouldRepaint(_ScenePainter oldDelegate) => scene != oldDelegate.scene;
}
