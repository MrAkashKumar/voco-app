import 'package:material_ui/material_ui.dart';
import 'sound_content.dart';

/// Two synchronized schematic views. The profile faces left. Only the
/// articulators move, so the teeth and palate stay useful as landmarks.
class MouthArt extends CustomPainter {
  MouthArt(this.shape, this.phase) : super(repaint: phase);
  final MouthShape shape;
  final Animation<double> phase;
  static const skin = Color(0xffffc09c),
      lip = Color(0xffc64654),
      flesh = Color(0xffff7883),
      cavity = Color(0xff572c3e),
      enamel = Color(0xfffffcf0),
      rim = Color(0xff96394b);
  Paint _fill(Color c) => Paint()..color = c;
  Paint _line(Color c, double width) => _fill(c)
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round;

  @override
  void paint(Canvas c, Size size) {
    c.scale(size.width / 320, size.height / 140);
    final t = phase.value;
    final target = (1 - (t - 1).abs()).clamp(0.0, 1.0);
    final vowel = (t - 1).clamp(0.0, 1.0);
    for (final x in [77.0, 243.0]) {
      c.drawCircle(Offset(x, 70), 68, _fill(const Color(0xfffff5df)));
    }
    c.save();
    c.translate(77, 70);
    _front(c, target, vowel);
    c.restore();
    c.translate(166, 0);
    c.clipPath(
      Path()
        ..addOval(Rect.fromCircle(center: const Offset(77, 70), radius: 68)),
    );
    _profile(c, target, vowel);
  }

  void _front(Canvas c, double p, double v) {
    final rounded = shape == MouthShape.round || shape == MouthShape.groove;
    final w = 55 - (rounded ? 24 : 5) * p - 6 * v;
    final h =
        10 +
        (switch (shape) {
              MouthShape.closed => -10.0,
              MouthShape.teeth => -4.0,
              MouthShape.round => 1.0,
              MouthShape.between => 4.0,
              _ => -2.0,
            }) *
            p +
        12 * v;
    final outer = Path()
      ..moveTo(-w, 0)
      ..cubicTo(-w * .52, -11 - h, -16, -22 - h, 0, -13 - h)
      ..cubicTo(16, -22 - h, w * .52, -11 - h, w, 0)
      ..cubicTo(w * .65, 25 + h, -w * .65, 25 + h, -w, 0);
    c.drawPath(outer, _fill(lip));
    final gap = Path()
      ..moveTo(-w, 0)
      ..cubicTo(-w * .52, -h * 1.4, w * .52, -h * 1.4, w, 0)
      ..cubicTo(w * .52, h * 1.4, -w * .52, h * 1.4, -w, 0);
    c.drawPath(gap, _fill(cavity));
    c.save();
    c.clipPath(gap);
    if (shape == MouthShape.round) c.scale(1 - p * .6, 1);
    final edge =
        -h +
        7 +
        (shape == MouthShape.teeth ? 5 * p : 0) -
        (rounded ? 8 * p : 0);
    for (int i = -3; i < 3; i++) {
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(i * 13.0, -38, 12.7, 38 + edge - i.abs() * .5),
          const Radius.circular(2),
        ),
        _fill(enamel),
      );
    }
    final tongue = shape == MouthShape.between ? p : 0.0;
    c.drawOval(
      Rect.fromCenter(
        center: Offset(
          0,
          h + 6 - 12 * tongue + (shape == MouthShape.teeth ? 7 * p : 0),
        ),
        width: 52,
        height: 22,
      ),
      _fill(flesh),
    );
    c.restore();
    if (tongue > 0) {
      c.drawOval(
        Rect.fromCenter(
          center: Offset(0, 5 + 3 * tongue),
          width: 40 * tongue,
          height: 24 * tongue,
        ),
        _fill(flesh),
      );
    }
    c.drawPath(
      Path()
        ..moveTo(-w, 0)
        ..cubicTo(-w * .52, -h * 1.4, w * .52, -h * 1.4, w, 0),
      _line(rim, 1.7),
    );
    c.drawLine(
      Offset(-10, h + 10),
      Offset(9, h + 10),
      _line(const Color(0xffff9395), 3),
    );
  }

  void _profile(Canvas c, double p, double v) {
    final drop =
        12 * v -
        (shape == MouthShape.closed
                ? 10
                : shape == MouthShape.teeth
                ? 8
                : 0) *
            p;
    final reach =
        (shape == MouthShape.round
            ? 11
            : shape == MouthShape.groove
            ? 5
            : 0) *
        p;
    c.drawPath(
      Path()
        ..moveTo(48, -5)
        ..lineTo(47, 19)
        ..quadraticBezierTo(46, 29, 25, 40)
        ..quadraticBezierTo(17, 48, 37, 49)
        ..lineTo(34, 65)
        ..lineTo(36, 82 + drop)
        ..quadraticBezierTo(25, 111 + drop, 59, 116 + drop)
        ..lineTo(81, 145)
        ..lineTo(166, 145)
        ..lineTo(166, -5)
        ..close(),
      _fill(skin),
    );
    c.drawPath(
      Path()
        ..moveTo(34, 69)
        ..lineTo(48, 56)
        ..quadraticBezierTo(55, 49, 65, 49)
        ..cubicTo(90, 20, 136, 33, 139, 72)
        ..lineTo(139, 151)
        ..lineTo(111, 151)
        ..lineTo(102, 108 + drop)
        ..lineTo(48, 94 + drop)
        ..lineTo(35, 80 + drop)
        ..close(),
      _fill(cavity),
    );
    c.drawPath(
      Path()
        ..moveTo(48, 55)
        ..quadraticBezierTo(56, 48, 65, 48)
        ..cubicTo(86, 26, 117, 29, 131, 47),
      _line(rim, 4),
    );
    void tooth(double y) {
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(42, y, 11, 17),
          const Radius.circular(3),
        ),
        _fill(enamel),
      );
    }

    tooth(52);
    tooth(82 + drop);
    final round = shape == MouthShape.round;
    final lift = shape == MouthShape.teeth ? p : 0.0;
    final seal = shape == MouthShape.closed ? p : 0.0;
    c.drawPath(
      Path()
        ..moveTo(42, 58)
        ..quadraticBezierTo(12 - reach, 65, 27 - reach, 70 + seal)
        ..lineTo(43, 68 + seal)
        ..close(),
      _fill(lip),
    );
    final lower = 80 + drop - 4 * lift;
    c.drawPath(
      Path()
        ..moveTo(45, lower + 12)
        ..quadraticBezierTo(13 - reach, lower + 5, 27 - reach, lower)
        ..lineTo(50, lower)
        ..close(),
      _fill(lip),
    );
    final aim = switch (shape) {
      MouthShape.ridge => const Offset(62, 48),
      MouthShape.between => const Offset(22, 73),
      MouthShape.groove => const Offset(70, 59),
      _ => const Offset(56, 81),
    };
    final tip = Offset.lerp(Offset(56, 79 + drop), aim, p)!;
    final back =
        68 +
        v * 13 -
        (round
                ? 28
                : shape == MouthShape.groove
                ? 12
                : 0) *
            p;
    final tongue = Path()
      ..moveTo(119, 144)
      ..cubicTo(119, 104, 144, back - 9, 100, back)
      ..cubicTo(78, back, tip.dx + 8, tip.dy, tip.dx, tip.dy)
      ..quadraticBezierTo(tip.dx - 6, tip.dy + 7, tip.dx + 9, tip.dy + 11)
      ..cubicTo(82, 99 + drop, 86, 115, 94, 144)
      ..close();
    c.drawPath(tongue, _fill(flesh));
    c.drawPath(tongue, _line(rim, 1.6));
    c.drawCircle(tip.translate(3, 4), 3.2, _fill(const Color(0xffffed83)));
  }

  @override
  bool shouldRepaint(MouthArt old) => shape != old.shape || phase != old.phase;
}
