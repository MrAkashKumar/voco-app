import 'package:material_ui/material_ui.dart';
import '../shared/art.dart';

/// The empty dashboard shows a new shoot. The flower belongs to active days.
class Seedling extends StatelessWidget {
  const Seedling({super.key});

  @override
  Widget build(BuildContext context) {
    if (!VocoArt.fits(context)) return const SizedBox.shrink();
    return ExcludeSemantics(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height < 680 ? 124 : 180,
        child: const FittedBox(
          child: CustomPaint(size: Size(320, 180), painter: _SeedlingArt()),
        ),
      ),
    );
  }
}

class _SeedlingArt extends CustomPainter {
  const _SeedlingArt();

  @override
  void paint(Canvas canvas, Size size) {
    final brush = Paint();
    void fill(Path path, int color) =>
        canvas.drawPath(path, brush..color = Color(color));
    canvas.drawCircle(
      const Offset(160, 92),
      85,
      brush..color = const Color(0xffd4f6df),
    );
    fill(
      Path()
        ..moveTo(0, 161)
        ..quadraticBezierTo(49, 88, 152, 163)
        ..close(),
      0xff84d3ab,
    );
    fill(
      Path()
        ..moveTo(202, 163)
        ..quadraticBezierTo(254, 56, 320, 54)
        ..lineTo(320, 163)
        ..close(),
      0xffffca30,
    );
    fill(
      Path()
        ..moveTo(210, 163)
        ..quadraticBezierTo(275, 74, 320, 75)
        ..lineTo(320, 163)
        ..close(),
      0xff006755,
    );
    fill(
      Path()
        ..moveTo(75, 171)
        ..quadraticBezierTo(150, 127, 247, 171)
        ..close(),
      0xff613e2f,
    );
    fill(
      Path()
        ..moveTo(159, 107)
        ..quadraticBezierTo(99, 104, 97, 56)
        ..quadraticBezierTo(153, 55, 159, 107)
        ..close(),
      0xff1c9261,
    );
    fill(
      Path()
        ..moveTo(160, 96)
        ..quadraticBezierTo(158, 36, 220, 31)
        ..quadraticBezierTo(220, 90, 160, 96)
        ..close(),
      0xff79b941,
    );
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xff123f32);
    canvas.drawPath(
      Path()
        ..moveTo(161, 152)
        ..quadraticBezierTo(148, 83, 197, 56)
        ..moveTo(158, 111)
        ..quadraticBezierTo(149, 91, 120, 74),
      line,
    );
    line.color = const Color(0xffffbb13);
    for (final (a, b) in const [
      (Offset(126, 14), Offset(135, 31)),
      (Offset(149, 9), Offset(150, 26)),
      (Offset(173, 11), Offset(166, 29)),
    ]) {
      canvas.drawLine(a, b, line);
    }
  }

  @override
  bool shouldRepaint(_SeedlingArt oldDelegate) => false;
}

/// Closed book with a saved page for a quiet week.
class SavedPageArt extends StatelessWidget {
  const SavedPageArt({super.key});
  @override
  Widget build(BuildContext context) {
    if (!VocoArt.fits(context)) return const SizedBox.shrink();
    return ExcludeSemantics(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height < 680 ? 90 : 124,
        child: const FittedBox(
          child: CustomPaint(size: Size(320, 133), painter: _BookPainter()),
        ),
      ),
    );
  }
}

class _BookPainter extends CustomPainter {
  const _BookPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    void draw(Path path, int color) =>
        canvas.drawPath(path, paint..color = Color(color));
    draw(
      Path()
        ..moveTo(0, 133)
        ..quadraticBezierTo(21, 54, 122, 133)
        ..close(),
      0xff74c7a8,
    );
    draw(
      Path()
        ..moveTo(153, 133)
        ..quadraticBezierTo(249, 32, 320, 74)
        ..lineTo(320, 133)
        ..close(),
      0xff006958,
    );
    canvas.save();
    canvas.translate(159, 94);
    canvas.rotate(.13);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-101, -50, 202, 109),
        const Radius.circular(21),
      ),
      paint..color = const Color(0xff073e36),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-84, -36, 178, 18),
        const Radius.circular(8),
      ),
      paint..color = const Color(0xfffffaf1),
    );
    draw(
      Path()
        ..moveTo(-83, -12)
        ..lineTo(100, -12)
        ..lineTo(100, 63)
        ..lineTo(-83, 63)
        ..close(),
      0xff00806a,
    );
    draw(
      Path()
        ..moveTo(7, -83)
        ..lineTo(53, -83)
        ..lineTo(53, -10)
        ..lineTo(31, -25)
        ..lineTo(7, -10)
        ..close(),
      0xffffca26,
    );
    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BookPainter oldDelegate) => false;
}
