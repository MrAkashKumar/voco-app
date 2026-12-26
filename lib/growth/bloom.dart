import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

/// A flowering plant for active weeks. The landscape ends at the card edge.
class BloomCard extends StatelessWidget {
  const BloomCard({
    required this.child,
    required this.compact,
    required this.color,
    super.key,
  });
  final Widget child;
  final bool compact;
  final Color color;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      final showFlower =
          MediaQuery.textScalerOf(context).scale(16) <= 19 &&
          bounds.maxWidth >= (compact ? 332 : 315);
      final width = showFlower
          ? math.min(compact ? 90.0 : 142.0, bounds.maxWidth * .39)
          : 0.0;
      return Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(18),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            if (showFlower)
              Positioned(
                right: 0,
                bottom: 0,
                child: ExcludeSemantics(
                  child: CustomPaint(
                    size: Size(width, width * .86),
                    painter: const _Bloom(),
                  ),
                ),
              ),
            Container(
              constraints: BoxConstraints(minHeight: width * .86),
              padding: EdgeInsets.fromLTRB(
                14,
                compact ? 6 : 14,
                showFlower ? width : 14,
                compact ? 6 : 14,
              ),
              alignment: Alignment.centerLeft,
              child: child,
            ),
          ],
        ),
      );
    },
  );
}

class _Bloom extends CustomPainter {
  const _Bloom();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 150, size.height / 130);
    final brush = Paint();
    void fill(Path path, int color) =>
        canvas.drawPath(path, brush..color = Color(color));
    fill(
      Path()
        ..moveTo(75, 130)
        ..quadraticBezierTo(94, 45, 150, 36)
        ..lineTo(150, 130)
        ..close(),
      0xff108863,
    );
    fill(
      Path()
        ..moveTo(0, 130)
        ..cubicTo(33, 82, 101, 121, 150, 67)
        ..lineTo(150, 130)
        ..close(),
      0xff005d50,
    );
    fill(
      Path()
        ..moveTo(77, 113)
        ..quadraticBezierTo(48, 110, 36, 75)
        ..quadraticBezierTo(72, 75, 77, 113)
        ..close(),
      0xff00774c,
    );
    fill(
      Path()
        ..moveTo(76, 84)
        ..quadraticBezierTo(80, 62, 116, 59)
        ..quadraticBezierTo(108, 84, 76, 84)
        ..close(),
      0xff00583e,
    );
    final line = Paint()
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke
      ..color = const Color(0xff004734);
    canvas.drawPath(
      Path()
        ..moveTo(78, 115)
        ..quadraticBezierTo(72, 71, 78, 44),
      line,
    );
    fill(
      Path()
        ..moveTo(48, 111)
        ..lineTo(106, 111)
        ..lineTo(98, 130)
        ..lineTo(55, 130)
        ..close(),
      0xfff2a06a,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(44, 108, 66, 7),
        const Radius.circular(3),
      ),
      brush..color = const Color(0xffffbe76),
    );
    canvas.save();
    canvas.translate(78, 38);
    for (var i = 0; i < 6; i++) {
      canvas.drawOval(
        const Rect.fromLTWH(-13, -33, 26, 36),
        brush..color = const Color(0xffffc418),
      );
      canvas.rotate(math.pi / 3);
    }
    canvas.restore();
    for (final x in [71.0, 85.0]) {
      canvas.drawCircle(
        Offset(x, 37),
        2.2,
        brush..color = const Color(0xff173536),
      );
    }
    canvas.drawPath(
      Path()
        ..moveTo(73, 44)
        ..quadraticBezierTo(78, 50, 83, 44),
      line..strokeWidth = 2.5,
    );
    line
      ..color = const Color(0xfff3ad00)
      ..strokeWidth = 3;
    for (final tip in const [Offset(10, 28), Offset(19, 10), Offset(24, 51)]) {
      canvas.drawLine(
        Offset(40 + (tip.dx - 40) * .3, 39 + (tip.dy - 39) * .3),
        tip,
        line,
      );
    }
  }

  @override
  bool shouldRepaint(_Bloom oldDelegate) => false;
}
