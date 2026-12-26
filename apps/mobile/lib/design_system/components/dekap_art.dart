import 'package:material_ui/material_ui.dart';

enum DekapArt {
  mother,
  nursing,
  baby,
  cycle,
  drop,
  thermometer,
  vitamin,
  mood,
  neutralFace,
  vaccine,
  foot,
  timer,
  bottle,
  pump,
  milk,
  diaper,
  kangaroo,
  scale,
  testPack,
  checklist,
}

/// Ilustrasi vektor Dekap, digambar di kanvas 100 x 100.
class ArtImage extends StatelessWidget {
  const ArtImage(this.art, {super.key, required this.size});

  final DekapArt art;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: RepaintBoundary(
          child:
              CustomPaint(size: Size.square(size), painter: _ArtPainter(art)),
        ),
      );
}

abstract final class _Ink {
  static const line = Color(0xFF3B2A35);
  static const skin = Color(0xFFF3C3A0);
  static const skinShade = Color(0xFFE5A981);
  static const cheek = Color(0xFFF08F86);
  static const hair = Color(0xFF4A3036);
  static const coral = Color(0xFFF47C87);
  static const coralDeep = Color(0xFFD95567);
  static const lilac = Color(0xFFB57BD0);
  static const lilacDeep = Color(0xFF8A52A8);
  static const sky = Color(0xFF6FB3EA);
  static const skyDeep = Color(0xFF3F86C2);
  static const butter = Color(0xFFF9CF4A);
  static const butterDeep = Color(0xFFE0A92B);
  static const teal = Color(0xFF3E9C8F);
  static const tealDeep = Color(0xFF2C7A70);
  static const white = Color(0xFFFFFFFF);
  static const paper = Color(0xFFD6E3F3);
  static const steel = Color(0xFFB9C4D3);
}

class _ArtPainter extends CustomPainter {
  _ArtPainter(this.art);

  final DekapArt art;
  late Canvas _c;

  @override
  void paint(Canvas canvas, Size size) {
    _c = canvas
      ..scale(size.width / 100)
      ..clipRect(const Rect.fromLTWH(0, 0, 100, 100));
    switch (art) {
      case DekapArt.mother:
        _mother();
      case DekapArt.nursing:
        _nursing();
      case DekapArt.baby:
        _baby();
      case DekapArt.cycle:
        _cycle();
      case DekapArt.drop:
        _drop(50, 14, 1, _Ink.coral);
        _line('M37 62 Q39 73 49 76', _Ink.white, 5);
      case DekapArt.thermometer:
        _thermometer();
      case DekapArt.vitamin:
        _vitamin();
      case DekapArt.mood:
        _emotion('M35 61 Q50 74 65 61');
      case DekapArt.neutralFace:
        _emotion('M38 64 L62 64');
      case DekapArt.vaccine:
        _vaccine();
      case DekapArt.foot:
        _foot();
      case DekapArt.timer:
        _timer();
      case DekapArt.bottle:
        _bottle();
      case DekapArt.pump:
        _pump();
      case DekapArt.milk:
        _milk();
      case DekapArt.diaper:
        _diaper();
      case DekapArt.kangaroo:
        _kangaroo();
      case DekapArt.scale:
        _scale();
      case DekapArt.testPack:
        _testPack();
      case DekapArt.checklist:
        _checklist();
    }
  }

  void _dot(double x, double y, double r, Color color) =>
      _c.drawCircle(Offset(x, y), r, Paint()..color = color);

  void _oval(double x, double y, double rx, double ry, Color color,
      [double turn = 0]) {
    _c
      ..save()
      ..translate(x, y)
      ..rotate(turn)
      ..drawOval(
          Rect.fromCenter(center: Offset.zero, width: rx * 2, height: ry * 2),
          Paint()..color = color)
      ..restore();
  }

  void _box(double x, double y, double w, double h, double r, Color color) =>
      _c.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
          Paint()..color = color);

  void _fill(String d, Color color) =>
      _c.drawPath(_path(d), Paint()..color = color);

  void _line(String d, Color color, double width) => _c.drawPath(
      _path(d),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = width);

  static Path _path(String d) {
    final path = Path();
    final tokens = d.split(' ');
    var i = 0;
    double next() => double.parse(tokens[i++]);
    while (i < tokens.length) {
      final token = tokens[i];
      final command = token[0];
      if (command == 'Z') {
        path.close();
        i++;
        continue;
      }
      tokens[i] = token.substring(1);
      switch (command) {
        case 'M':
          path.moveTo(next(), next());
        case 'L':
          path.lineTo(next(), next());
        case 'Q':
          path.quadraticBezierTo(next(), next(), next(), next());
        case 'C':
          path.cubicTo(next(), next(), next(), next(), next(), next());
      }
    }
    return path;
  }

  void _face(double x, double y, double s) {
    _c
      ..save()
      ..translate(x, y)
      ..scale(s);
    _line('M-8.5 0 Q-6 3 -3.5 0', _Ink.line, 1.6);
    _line('M3.5 0 Q6 3 8.5 0', _Ink.line, 1.6);
    _line('M-3 7 Q0 9.5 3 7', _Ink.line, 1.6);
    _dot(-9, 6, 2.6, _Ink.cheek.withValues(alpha: 0.55));
    _dot(9, 6, 2.6, _Ink.cheek.withValues(alpha: 0.55));
    _c.restore();
  }

  void _heart(double x, double y, double s, Color color) {
    _c
      ..save()
      ..translate(x, y)
      ..scale(s);
    _fill(
        'M0 9 C-14 0 -10 -10 -4 -9 C-1 -8.5 0 -6 0 -5 '
        'C0 -6 1 -8.5 4 -9 C10 -10 14 0 0 9 Z',
        color);
    _c.restore();
  }

  void _drop(double x, double top, double s, Color color) {
    _c
      ..save()
      ..translate(x, top)
      ..scale(s);
    _fill(
        'M0 0 C8 14 26 30 26 47 C26 62 14 72 0 72 '
        'C-14 72 -26 62 -26 47 C-26 30 -8 14 0 0 Z',
        color);
    _c.restore();
  }

  void _hijab(double x, double y, Color color, Color shade) {
    _c
      ..save()
      ..translate(x, y);
    _fill(
        'M0 -26 C-19 -26 -23 -10 -22 4 C-21 18 -25 25 -28 32 '
        'C-14 42 14 42 28 32 C25 25 21 18 22 4 C23 -10 19 -26 0 -26 Z',
        color);
    _oval(0, 0, 14, 16, _Ink.skin);
    _line('M-13 13 Q0 26 15 11', shade, 2.4);
    _c.restore();
    _face(x, y, 1);
  }

  void _mother() {
    _fill('M20 100 C19 78 30 62 48 62 C70 62 84 78 82 100 Z', _Ink.coral);
    _oval(55, 88, 23, 18, _Ink.coralDeep);
    _hijab(46, 34, _Ink.teal, _Ink.tealDeep);
    _line('M25 82 C27 92 34 97 46 95', _Ink.coral, 10);
    _oval(49, 94, 7, 4.5, _Ink.skin, -0.1);
    _heart(62, 84, 0.65, _Ink.white);
  }

  void _nursing() {
    _fill('M16 100 C15 76 30 60 50 60 C72 60 86 76 84 100 Z', _Ink.lilac);
    _hijab(47, 32, _Ink.lilacDeep, const Color(0xFF6E3D89));
    _fill(
        'M28 84 C32 70 50 68 66 73 C82 78 84 92 74 98 '
        'C58 104 26 102 28 84 Z',
        _Ink.butter);
    _dot(42, 80, 11, _Ink.skin);
    _line('M37 80 Q39 82 41 80', _Ink.line, 1.5);
    _line('M44.5 80 Q46.5 82 48.5 80', _Ink.line, 1.5);
    _fill('M31.5 77 C32 66 48 64 53 75 C46 72 38 73 31.5 77 Z', _Ink.hair);
    _line('M80 80 C80 94 68 97 56 95', _Ink.lilac, 10);
    _oval(54, 95, 6.5, 4.5, _Ink.skin);
  }

  void _baby() {
    _fill('M18 100 C18 80 32 70 50 70 C68 70 82 80 82 100 Z', _Ink.butter);
    _line('M34 78 Q50 92 66 78', _Ink.butterDeep, 2.6);
    _dot(20, 48, 6.5, _Ink.skinShade);
    _dot(80, 48, 6.5, _Ink.skinShade);
    _oval(50, 46, 31, 29, _Ink.skin);
    _line('M50 17 C44 21 45 28 51 27 C56 26 54 20 50 22', _Ink.hair, 3);
    _face(50, 48, 1.75);
  }

  void _cycle() {
    _box(14, 22, 72, 66, 12, _Ink.white);
    _fill(
        'M14 42 L14 34 C14 26 19 22 26 22 L74 22 '
        'C81 22 86 26 86 34 L86 42 Z',
        _Ink.coral);
    _box(29, 13, 7, 17, 3.5, _Ink.coralDeep);
    _box(64, 13, 7, 17, 3.5, _Ink.coralDeep);
    for (final (x, y, color) in [
      (29.0, 55.0, _Ink.coral),
      (43.0, 55.0, _Ink.coral),
      (57.0, 55.0, _Ink.steel),
      (71.0, 55.0, _Ink.steel),
      (29.0, 73.0, _Ink.steel),
      (43.0, 73.0, _Ink.butter),
      (57.0, 73.0, _Ink.butter),
      (71.0, 73.0, _Ink.steel),
    ]) {
      _dot(x, y, 5, color);
    }
  }

  void _thermometer() {
    _c
      ..save()
      ..translate(50, 50)
      ..rotate(0.6)
      ..translate(-50, -50);
    _box(39, 8, 22, 66, 11, _Ink.paper);
    _dot(50, 77, 17, _Ink.paper);
    _dot(50, 77, 11.5, _Ink.coral);
    _box(46, 34, 8, 42, 4, _Ink.coral);
    for (final y in [20.0, 29.0, 38.0]) {
      _line('M64 $y L70 $y', _Ink.skyDeep, 3);
    }
    _c.restore();
  }

  void _vitamin() {
    _c
      ..save()
      ..translate(43, 45)
      ..rotate(-0.75);
    _box(-31, -14, 62, 28, 14, _Ink.paper);
    _c
      ..save()
      ..clipRect(const Rect.fromLTRB(-31, -14, 0, 14));
    _box(-31, -14, 62, 28, 14, _Ink.teal);
    _c
      ..restore()
      ..restore();
    _dot(70, 73, 16, _Ink.butter);
    _line('M61 79 L79 67', _Ink.butterDeep, 3);
  }

  void _emotion(String mouth) {
    _dot(50, 50, 36, _Ink.butter);
    _dot(37, 45, 4.5, _Ink.line);
    _dot(63, 45, 4.5, _Ink.line);
    _line(mouth, _Ink.line, 4.5);
    _dot(28, 56, 5, _Ink.cheek.withValues(alpha: 0.6));
    _dot(72, 56, 5, _Ink.cheek.withValues(alpha: 0.6));
  }

  void _vaccine() {
    _c
      ..save()
      ..translate(50, 50)
      ..rotate(-0.75);
    _line('M-46 0 L-26 0', _Ink.steel, 3.5);
    _box(-28, -5, 10, 10, 2, _Ink.skyDeep);
    _box(-20, -12, 46, 24, 5, _Ink.paper);
    _box(-20, -12, 26, 24, 5, _Ink.sky);
    _line('M26 0 L40 0', _Ink.steel, 5);
    _line('M41 -10 L41 10', _Ink.skyDeep, 5);
    _c.restore();
    _heart(76, 74, 1, _Ink.coral);
  }

  void _foot() {
    _fill(
        'M34 46 C30 32 66 26 72 44 C76 58 64 62 64 74 '
        'C64 92 36 94 36 74 C36 62 38 58 34 46 Z',
        _Ink.skin);
    _dot(33, 25, 8, _Ink.skin);
    _dot(47, 18, 6, _Ink.skin);
    _dot(59, 18, 5.3, _Ink.skin);
    _dot(69, 22, 4.8, _Ink.skin);
    _dot(77, 29, 4.2, _Ink.skin);
    _heart(53, 50, 1, _Ink.coral);
  }

  void _timer() {
    _box(43, 8, 14, 14, 4, _Ink.coralDeep);
    _line('M74 26 L80 20', _Ink.coralDeep, 7);
    _dot(50, 56, 35, _Ink.coral);
    _dot(50, 56, 26, _Ink.white);
    _fill('M50 56 L50 34 C62 34 72 44 72 56 Z', _Ink.butter);
    _line('M50 56 L50 38', _Ink.line, 4);
    _line('M50 56 L62 56', _Ink.line, 4);
    _dot(50, 56, 4, _Ink.line);
  }

  void _bottle() {
    _fill('M41 24 C41 12 45 8 50 8 C55 8 59 12 59 24 Z', _Ink.skinShade);
    _box(32, 23, 36, 13, 4, _Ink.skyDeep);
    _box(29, 38, 42, 54, 12, _Ink.paper);
    _fill(
        'M29 58 L71 58 L71 80 C71 88 67 92 59 92 L41 92 '
        'C33 92 29 88 29 80 Z',
        _Ink.butter);
    for (final y in [50.0, 62.0, 74.0]) {
      _line('M56 $y L65 $y', _Ink.skyDeep, 3);
    }
  }

  void _pump() {
    _fill('M20 14 L56 26 L44 44 L16 32 C10 26 13 14 20 14 Z', _Ink.sky);
    _box(40, 26, 24, 16, 5, _Ink.skyDeep);
    _line('M62 30 C76 26 84 34 82 46', _Ink.skyDeep, 7);
    _box(33, 44, 38, 48, 11, _Ink.paper);
    _fill(
        'M33 64 L71 64 L71 81 C71 88 67 92 60 92 L44 92 '
        'C37 92 33 88 33 81 Z',
        _Ink.butter);
  }

  void _milk() {
    _box(22, 14, 56, 76, 9, _Ink.paper);
    _box(22, 14, 56, 13, 6, _Ink.sky);
    _fill(
        'M22 58 Q36 50 50 58 Q64 66 78 58 L78 81 '
        'C78 87 75 90 69 90 L31 90 C25 90 22 87 22 81 Z',
        _Ink.butter);
    _drop(50, 32, 0.26, _Ink.skyDeep);
  }

  void _diaper() {
    _fill(
        'M12 28 L88 28 C90 28 91 30 91 32 L89 48 C70 50 66 62 64 80 '
        'C58 86 42 86 36 80 C34 62 30 50 11 48 L9 32 C9 30 10 28 12 28 Z',
        _Ink.paper);
    _line('M89 47 C70 50 66 62 64 79', _Ink.sky, 4);
    _line('M11 47 C30 50 34 62 36 79', _Ink.sky, 4);
    _box(10, 32, 15, 11, 4, _Ink.coral);
    _box(75, 32, 15, 11, 4, _Ink.coral);
    _heart(50, 48, 0.9, _Ink.butter);
  }

  void _kangaroo() {
    _fill('M14 100 C13 74 28 60 48 60 C70 60 86 74 85 100 Z', _Ink.skin);
    _fill('M14 100 C13 78 20 68 31 63 L36 100 Z', _Ink.sky);
    _fill('M85 100 C86 78 80 68 69 63 L66 100 Z', _Ink.sky);
    _box(41, 48, 16, 18, 7, _Ink.skinShade);
    _oval(49, 33, 17, 19, _Ink.skin);
    _fill(
        'M30 34 C28 12 42 9 52 10 C66 11 71 22 67 36 '
        'C64 26 56 24 46 24 C38 24 32 26 30 34 Z',
        _Ink.hair);
    _face(49, 35, 0.95);
    _fill('M33 100 C32 84 40 79 51 79 C63 79 70 85 69 100 Z', _Ink.butter);
    _dot(51, 75, 11, _Ink.skinShade);
    _fill('M39.5 74 C40 60 62 60 62.5 74 C54 69 47 69 39.5 74 Z', _Ink.coral);
    _heart(80, 26, 1, _Ink.coral);
  }

  void _scale() {
    _box(12, 24, 76, 62, 14, _Ink.teal);
    _box(18, 29, 64, 50, 10, _Ink.tealDeep);
    _fill('M30 58 C30 44 39 36 50 36 C61 36 70 44 70 58 Z', _Ink.white);
    _line('M50 57 L58 45', _Ink.coral, 4);
    _dot(50, 57, 3.6, _Ink.line);
    _box(36, 66, 28, 5, 2.5, _Ink.teal);
  }

  void _testPack() {
    _c
      ..save()
      ..translate(50, 50)
      ..rotate(-0.6);
    _box(-42, -13, 66, 26, 10, _Ink.paper);
    _box(18, -9, 26, 18, 6, _Ink.sky);
    _box(-30, -7, 32, 14, 5, _Ink.white);
    _line('M-20 -4 L-20 4', _Ink.coral, 4);
    _line('M-9 -4 L-9 4', _Ink.coral, 4);
    _c.restore();
  }

  void _checklist() {
    _box(20, 16, 60, 74, 10, _Ink.lilac);
    _box(26, 23, 48, 60, 6, _Ink.white);
    _box(37, 10, 26, 14, 6, _Ink.lilacDeep);
    for (final y in [38.0, 54.0, 70.0]) {
      _line('M33 $y L36 ${y + 3} L41 ${y - 3}', _Ink.teal, 3.6);
      _line('M49 $y L66 $y', _Ink.steel, 4);
    }
  }

  @override
  bool shouldRepaint(_ArtPainter old) => old.art != art;
}
