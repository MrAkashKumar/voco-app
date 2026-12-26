import 'package:material_ui/material_ui.dart';

/// Objects use a 4 × 4 sheet. Character portraits use a second 3 × 3 sheet.
enum Art {
  chat,
  listener,
  calendar,
  beach,
  world,
  cafe,
  headphones,
  trophy,
  book,
  telescope,
  station,
  notes,
  sprout,
  shield,
  storage,
  moon,
  greeter,
  partner,
  speaker,
  shadowing,
  message,
  cheering,
  respondent,
  coach,
  reading,
}

/// Each tile uses the same Flutter image-cache key. No per-screen decoding or
/// network request. Decorative content gives way to enlarged text and keyboards.
class VocoArt extends StatelessWidget {
  const VocoArt(this.scene, {super.key, this.height = 112});
  final Art scene;
  final double height;

  static bool fits(BuildContext context) =>
      MediaQuery.sizeOf(context).height >= 480 &&
      MediaQuery.viewInsetsOf(context).bottom == 0 &&
      MediaQuery.textScalerOf(context).scale(16) <= 22;

  @override
  Widget build(BuildContext context) {
    if (!fits(context)) return const SizedBox.shrink();
    final side = MediaQuery.sizeOf(context).height < 680
        ? height * .75
        : height;
    return ExcludeSemantics(
      child: CustomPaint(
        painter: height >= 110 ? const _Landscape() : null,
        child: Center(
          child: SizedBox.square(
            dimension: side,
            child: FittedBox(child: _tile()),
          ),
        ),
      ),
    );
  }

  // Source coordinates use the transparent gaps between portraits. Individual
  // cells are clipped before scaling so nearby shoulders stay out of frame.
  static const _portraits = [
    Rect.fromLTWH(0, 0, 418, 414),
    Rect.fromLTWH(418, 0, 418, 414),
    Rect.fromLTWH(836, 0, 418, 414),
    Rect.fromLTWH(0, 418, 385, 402),
    Rect.fromLTWH(387, 418, 418, 402),
    Rect.fromLTWH(836, 418, 418, 402),
    Rect.fromLTWH(0, 827, 382, 427),
    Rect.fromLTWH(382, 827, 418, 427),
    Rect.fromLTWH(836, 827, 418, 427),
  ];

  Widget _tile() {
    final index = scene.index - Art.greeter.index;
    final cell = index < 0
        ? Rect.fromLTWH(
            (scene.index % 4) * 100.0,
            (scene.index ~/ 4) * 100.0,
            100,
            100,
          )
        : _portraits[index];
    final sheet = index < 0 ? 400.0 : 1254.0;
    return SizedBox.fromSize(
      size: cell.size,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned(
            left: -cell.left,
            top: -cell.top,
            width: sheet,
            height: sheet,
            child: Image.asset(
              index < 0 ? 'assets/scenes.png' : 'assets/portraits.png',
              excludeFromSemantics: true,
              fit: BoxFit.fill,
              filterQuality: FilterQuality.medium,
            ),
          ),
        ],
      ),
    );
  }
}

/// Preserve the text subtree on rotation, including focused controls.
class ArtPair extends StatelessWidget {
  const ArtPair(this.scene, {super.key, required this.child, this.height = 92});
  final Art scene;
  final Widget child;
  final double height;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final visible = VocoArt.fits(context) && box.maxWidth >= 248;
      final width = (box.maxWidth * .33).clamp(0.0, height);
      return Row(
        children: [
          Expanded(child: child),
          if (visible) ...[
            const SizedBox(width: 8),
            SizedBox(
              width: width,
              child: VocoArt(scene, height: width),
            ),
          ],
        ],
      );
    },
  );
}

/// Hand-drawn yellow accent shared by study and account page titles.
class Marker extends StatelessWidget {
  const Marker({super.key});
  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.only(left: 14),
    child: Align(
      alignment: Alignment.centerLeft,
      child: CustomPaint(size: Size(100, 8), painter: _Stroke()),
    ),
  );
}

class _Stroke extends CustomPainter {
  const _Stroke();
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(2, 6)
      ..quadraticBezierTo(44, -3, 98, 4)
      ..quadraticBezierTo(100, 6, 97, 7)
      ..quadraticBezierTo(48, 3, 2, 8)
      ..close();
    canvas.drawPath(path, Paint()..color = const Color(0xffffc729));
  }

  @override
  bool shouldRepaint(_Stroke oldDelegate) => false;
}

/// Curves use relative coordinates so the same landscape frames a book or a
/// character without scaling the subject away from the center.
class _Landscape extends CustomPainter {
  const _Landscape();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < size.height * 1.65) return;
    canvas.save();
    canvas.scale(size.width, size.height);
    final brush = Paint();
    void fill(Path path, int argb) =>
        canvas.drawPath(path, brush..color = Color(argb));
    fill(
      Path()
        ..moveTo(0, .83)
        ..cubicTo(.1, .27, .27, .22, .52, .86)
        ..lineTo(.52, .93)
        ..quadraticBezierTo(.18, .8, 0, .94)
        ..close(),
      0xff9bddbb,
    );
    fill(
      Path()
        ..moveTo(.57, .94)
        ..cubicTo(.74, .81, .81, .25, 1, .28)
        ..lineTo(1, .95)
        ..quadraticBezierTo(.83, .89, .57, .94)
        ..close(),
      0xff006552,
    );
    fill(
      Path()
        ..moveTo(0, .94)
        ..quadraticBezierTo(.13, .51, .43, .96)
        ..quadraticBezierTo(.17, .86, 0, .99)
        ..close(),
      0xff0c8b73,
    );
    fill(
      Path()
        ..moveTo(.68, .93)
        ..quadraticBezierTo(.85, .58, 1, .72)
        ..lineTo(1, .99)
        ..quadraticBezierTo(.87, .86, .68, .93)
        ..close(),
      0xffffc52c,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Landscape oldDelegate) => false;
}

class CornerAccent extends StatelessWidget {
  const CornerAccent({required this.child, super.key});
  final Widget child;
  @override
  Widget build(BuildContext context) => Stack(
    children: [
      if (VocoArt.fits(context) && MediaQuery.sizeOf(context).width >= 360)
        const Positioned(
          right: 0,
          top: 0,
          child: CustomPaint(size: Size(58, 34), painter: _Corner()),
        ),
      child,
    ],
  );
}

class _Corner extends CustomPainter {
  const _Corner();
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    canvas.drawPath(
      Path()
        ..moveTo(0, 30)
        ..quadraticBezierTo(18, 0, 58, 0)
        ..lineTo(58, 31)
        ..quadraticBezierTo(36, 20, 0, 30)
        ..close(),
      paint..color = const Color(0xffffcc34),
    );
    canvas.drawPath(
      Path()
        ..moveTo(23, 25)
        ..quadraticBezierTo(35, 6, 58, 5)
        ..lineTo(58, 34)
        ..quadraticBezierTo(43, 24, 23, 25)
        ..close(),
      paint..color = const Color(0xff008370),
    );
  }

  @override
  bool shouldRepaint(_Corner oldDelegate) => false;
}

/// A compact spot illustration for permission and destructive-action sheets.
/// The action remains recognizable even when decoration is suppressed.
class ActionArt extends StatelessWidget {
  const ActionArt(this.icon, {super.key, this.warning = false});
  final IconData icon;
  final bool warning;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final decorated = VocoArt.fits(context);
    return ExcludeSemantics(
      child: Center(
        child: SizedBox(
          width: 132,
          height: decorated ? 88 : 48,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (decorated) ...[
                Transform.rotate(
                  angle: -.21,
                  child: Container(
                    width: 102,
                    height: 70,
                    decoration: BoxDecoration(
                      color: warning
                          ? colors.errorContainer
                          : colors.secondaryContainer,
                      borderRadius: const BorderRadius.all(
                        Radius.elliptical(52, 36),
                      ),
                    ),
                  ),
                ),
                const Positioned(
                  right: 3,
                  top: 1,
                  child: Icon(
                    Icons.auto_awesome_rounded,
                    size: 26,
                    color: Color(0xffffbc19),
                  ),
                ),
              ],
              Icon(
                icon,
                size: decorated ? 58 : 40,
                color: warning ? colors.error : colors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The same conversation fills a welcome page or a shorter prompt banner.
/// Keep faces centered when the available height changes.
class ConversationArt extends StatelessWidget {
  const ConversationArt({this.ratio = 1.5, super.key});
  final double ratio;

  @override
  Widget build(BuildContext context) {
    if (!VocoArt.fits(context)) return const SizedBox.shrink();
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: AspectRatio(
        aspectRatio: ratio,
        child: Image.asset(
          'assets/welcome.jpg',
          fit: BoxFit.cover,
          alignment: const Alignment(0, -.24),
          excludeFromSemantics: true,
        ),
      ),
    );
  }
}
