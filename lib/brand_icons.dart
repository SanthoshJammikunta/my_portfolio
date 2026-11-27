import 'package:flutter/material.dart';

/// LinkedIn and GitHub logos drawn as vector paths.
///
/// Replaces the font_awesome_flutter icon fonts, which added ~500 KB of font
/// downloads to every page load just for two logos.
enum Brand { linkedin, github }

class BrandIcon extends StatelessWidget {
  final Brand brand;
  final double size;
  final Color color;
  const BrandIcon(this.brand, {super.key, this.size = 20, required this.color});

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: size,
        child: CustomPaint(painter: _BrandPainter(brand, color)),
      );
}

class _BrandPainter extends CustomPainter {
  final Brand brand;
  final Color color;
  _BrandPainter(this.brand, this.color);

  // Both logos are authored on a 24×24 grid.
  static final Path _linkedin = () {
    final p = Path()
      ..addOval(Rect.fromCircle(center: const Offset(3.6, 3.7), radius: 2.4))
      ..addRect(const Rect.fromLTRB(1.5, 8, 5.7, 22))
      ..moveTo(8.4, 8)
      ..lineTo(12.4, 8)
      ..lineTo(12.4, 9.9)
      ..cubicTo(13, 8.8, 14.5, 7.7, 16.8, 7.7)
      ..cubicTo(21.2, 7.7, 22.5, 10.6, 22.5, 14.4)
      ..lineTo(22.5, 22)
      ..lineTo(18.3, 22)
      ..lineTo(18.3, 15.2)
      ..cubicTo(18.3, 13.6, 18.2, 11.5, 16, 11.5)
      ..cubicTo(13.8, 11.5, 12.6, 13.2, 12.6, 15.1)
      ..lineTo(12.6, 22)
      ..lineTo(8.4, 22)
      ..close();
    return p;
  }();

  static final Path _github = _parseSvgPath(
      'M12 .297c-6.63 0-12 5.373-12 12 0 5.303 3.438 9.8 8.205 11.385.6.113'
      '.82-.258.82-.577 0-.285-.01-1.04-.015-2.04-3.338.724-4.042-1.61-4.042'
      '-1.61C4.422 18.07 3.633 17.7 3.633 17.7c-1.087-.744.084-.729.084-.729'
      ' 1.205.084 1.838 1.236 1.838 1.236 1.07 1.835 2.809 1.305 3.495.998.108'
      '-.776.417-1.305.76-1.605-2.665-.3-5.466-1.332-5.466-5.93 0-1.31.465-2.38'
      ' 1.235-3.22-.135-.303-.54-1.523.105-3.176 0 0 1.005-.322 3.3 1.23.96-.267'
      ' 1.98-.399 3-.405 1.02.006 2.04.138 3 .405 2.28-1.552 3.285-1.23 3.285'
      '-1.23.645 1.653.24 2.873.12 3.176.765.84 1.23 1.91 1.23 3.22 0 4.61-2.805'
      ' 5.625-5.475 5.92.42.36.81 1.096.81 2.22 0 1.606-.015 2.896-.015 3.286 0'
      ' .315.21.69.825.57C20.565 22.092 24 17.592 24 12.297c0-6.627-5.373-12-12'
      '-12z');

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    canvas.drawPath(brand == Brand.github ? _github : _linkedin,
        Paint()..color = color..isAntiAlias = true);
  }

  @override
  bool shouldRepaint(covariant _BrandPainter old) =>
      old.brand != brand || old.color != color;
}

/// Minimal SVG path parser: M/m, L/l, C/c and Z/z (all the GitHub mark uses).
Path _parseSvgPath(String d) {
  final tokens = RegExp(r'[MmLlCcZz]|-?(?:\d+\.?\d*|\.\d+)')
      .allMatches(d)
      .map((m) => m.group(0)!)
      .toList();
  final path = Path();
  var i = 0;
  var cmd = 'M';
  var x = 0.0, y = 0.0;
  double n() => double.parse(tokens[i++]);
  bool isCmd(String t) => RegExp(r'^[A-Za-z]$').hasMatch(t);

  while (i < tokens.length) {
    if (isCmd(tokens[i])) cmd = tokens[i++];
    switch (cmd) {
      case 'M' || 'm':
        final rel = cmd == 'm';
        x = rel ? x + n() : n();
        y = rel ? y + n() : n();
        path.moveTo(x, y);
        cmd = rel ? 'l' : 'L'; // extra pairs are implicit lineTos
      case 'L' || 'l':
        final rel = cmd == 'l';
        x = rel ? x + n() : n();
        y = rel ? y + n() : n();
        path.lineTo(x, y);
      case 'C' || 'c':
        final rel = cmd == 'c';
        final bx = rel ? x : 0.0, by = rel ? y : 0.0;
        final x1 = bx + n(), y1 = by + n();
        final x2 = bx + n(), y2 = by + n();
        x = bx + n();
        y = by + n();
        path.cubicTo(x1, y1, x2, y2, x, y);
      case 'Z' || 'z':
        path.close();
    }
  }
  return path;
}
