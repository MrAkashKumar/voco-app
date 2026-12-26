import 'package:material_ui/material_ui.dart';
import '../shared/art.dart';

enum PracticeScene { listen, speak, respond, celebrate, review }

/// Compose portraits and small objects separately so they stay legible at
/// narrow phone widths. The surrounding study controls own all semantics.
class PracticeArt extends StatelessWidget {
  const PracticeArt(this.scene, {super.key});
  final PracticeScene scene;

  @override
  Widget build(BuildContext context) {
    if (!VocoArt.fits(context)) return const SizedBox.shrink();
    final short = MediaQuery.sizeOf(context).height < 680;
    return ExcludeSemantics(
      child: SizedBox(
        height: short
            ? 115
            : scene == PracticeScene.review
            ? 130
            : 162,
        child: FittedBox(
          child: SizedBox(
            width: 340,
            height: 166,
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                Positioned.fill(child: CustomPaint(painter: _Backdrop(scene))),
                if (scene == PracticeScene.review) ...[
                  const Positioned(
                    right: 42,
                    bottom: 0,
                    child: SizedBox(
                      width: 160,
                      child: VocoArt(Art.calendar, height: 160),
                    ),
                  ),
                  const Positioned(
                    left: 86,
                    bottom: 4,
                    child: Icon(
                      Icons.star_rounded,
                      color: Color(0xffffc82f),
                      size: 80,
                    ),
                  ),
                ] else if (scene == PracticeScene.respond)
                  const SizedBox(
                    width: 214,
                    child: VocoArt(Art.greeter, height: 164),
                  )
                else ...[
                  Positioned(
                    left: scene == PracticeScene.celebrate ? 15 : 64,
                    bottom: 0,
                    child: SizedBox(
                      width: 178,
                      child: VocoArt(switch (scene) {
                        PracticeScene.celebrate => Art.cheering,
                        PracticeScene.speak => Art.speaker,
                        _ => Art.shadowing,
                      }, height: 165),
                    ),
                  ),
                  if (scene == PracticeScene.celebrate)
                    const Positioned(
                      right: 8,
                      top: 8,
                      child: SizedBox(
                        width: 142,
                        child: VocoArt(Art.trophy, height: 142),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Backdrop extends CustomPainter {
  const _Backdrop(this.scene);
  final PracticeScene scene;
  @override
  void paint(Canvas c, Size size) {
    final brush = Paint();
    void fill(Path path, int color) =>
        c.drawPath(path, brush..color = Color(color));
    fill(
      Path()
        ..moveTo(0, 164)
        ..cubicTo(24, 72, 89, 57, 180, 151)
        ..lineTo(208, 166)
        ..close(),
      0xffa4e2c1,
    );
    fill(
      Path()
        ..moveTo(128, 166)
        ..cubicTo(250, 133, 212, 29, 340, 21)
        ..lineTo(340, 166)
        ..close(),
      0xff006758,
    );
    fill(
      Path()
        ..moveTo(219, 166)
        ..quadraticBezierTo(288, 104, 340, 112)
        ..lineTo(340, 166)
        ..close(),
      0xff00433c,
    );
    if (scene == PracticeScene.listen) {
      final rays = Paint()
        ..color = const Color(0xffffbe12)
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round;
      for (final end in const [
        Offset(267, 55),
        Offset(277, 80),
        Offset(266, 107),
      ]) {
        c.drawLine(Offset(233, 80 + (end.dy - 80) * .48), end, rays);
      }
    }
    if (scene == PracticeScene.celebrate || scene == PracticeScene.review) {
      for (final point in const [
        Offset(25, 42),
        Offset(50, 26),
        Offset(85, 55),
        Offset(190, 23),
        Offset(309, 17),
      ]) {
        c.drawCircle(point, 4, brush..color = const Color(0xffffbf16));
      }
    }
  }

  @override
  bool shouldRepaint(_Backdrop oldDelegate) => oldDelegate.scene != scene;
}
