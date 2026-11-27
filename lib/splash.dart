import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'data.dart' as d;
import 'main.dart'
    show white, ink, muted, line, green, greenDark, blue, blueLight, display, mono;

const _photoAsset = 'assets/images/profile.jpg';

/// Intro animation:
///  1. A green→blue ring draws itself around a circle.
///  2. The photo irises open inside it, unblurring and settling from a 3D tilt,
///     while ripples pulse outward.
///  3. Android and Flutter badges spring out from behind the photo and orbit it.
///  4. "Hi, I'm" and the name reveal letter by letter, then the subtitle.
///  5. A circular hole opens from the centre, revealing the site.
class SplashScreen extends StatefulWidget {
  /// Called when the site underneath should start building (just before the
  /// splash leaves), so its own entrance animations play during the exit.
  final VoidCallback onReveal;

  /// Called once the splash has fully gone.
  final VoidCallback onDone;

  const SplashScreen({super.key, required this.onReveal, required this.onDone});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final main = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 3400));
  late final idle = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 2600))
    ..repeat();
  late final orbit = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 7000))
    ..repeat();
  bool revealed = false;
  bool started = false;

  @override
  void initState() {
    super.initState();
    main.addListener(() {
      if (!revealed && main.value >= 0.86) {
        revealed = true;
        widget.onReveal();
      }
    });
    main.addStatusListener((s) {
      if (s == AnimationStatus.completed) widget.onDone();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Start only once the photo is decoded, so it never pops in half-loaded.
    if (!started) {
      started = true;
      precacheImage(const AssetImage(_photoAsset), context).whenComplete(() {
        if (mounted) main.forward();
      });
    }
  }

  @override
  void dispose() {
    main.dispose();
    idle.dispose();
    orbit.dispose();
    super.dispose();
  }

  /// Progress of [main] within [begin, end], shaped by [curve].
  double phase(double begin, double end, [Curve curve = Curves.easeOutCubic]) =>
      curve.transform(((main.value - begin) / (end - begin)).clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final small = size.width < 600;
    final p = small ? 150.0 : 210.0; // photo diameter
    final orbitR = p / 2 + (small ? 36 : 50);
    final badge = small ? 46.0 : 60.0;
    final stage = (orbitR + badge) * 2;

    return AnimatedBuilder(
      animation: Listenable.merge([main, idle, orbit]),
      builder: (context, _) {
        final glow = phase(0.00, 0.20);
        final ring = phase(0.00, 0.22, Curves.easeInOutCubic);
        final iris = phase(0.10, 0.34, Curves.easeOutCubic);
        final focus = phase(0.12, 0.42, Curves.easeOutCubic);
        final tilt = phase(0.10, 0.44, Curves.elasticOut);
        final orbitPath = phase(0.28, 0.44);
        final popA = phase(0.32, 0.50, Curves.elasticOut);
        final popF = phase(0.37, 0.55, Curves.elasticOut);
        final hi = phase(0.46, 0.56);
        final sub = phase(0.70, 0.80);
        final bar = phase(0.10, 0.90, Curves.easeInOutCubic);
        final exit = phase(0.88, 1.0, Curves.easeInCubic);

        final settled = phase(0.40, 0.52);
        final t2pi = idle.value * 2 * math.pi;
        final bob = math.sin(t2pi) * 5 * settled;
        final spin = orbit.value * 2 * math.pi;

        // Photo: irises open, unblurs, settles from a 3D tilt, then breathes.
        final blur = (1 - focus) * 14;
        Widget photo = Image.asset(_photoAsset,
            width: p, height: p, fit: BoxFit.cover, gaplessPlayback: true);
        // Blur filters are costly on phone GPUs, so phones skip them.
        if (!small && blur > 0.05) {
          photo = ImageFiltered(
            imageFilter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
            child: photo,
          );
        }
        photo = Transform.scale(scale: 1.25 - 0.25 * focus, child: photo);
        photo = Container(
          width: p,
          height: p,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: white,
            boxShadow: [
              BoxShadow(
                color: ink.withValues(alpha: 0.18 * iris),
                blurRadius: 40,
                offset: const Offset(0, 18),
              ),
            ],
          ),
          child: ClipPath(clipper: _IrisClipper(iris), child: photo),
        );
        photo = Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0015)
            ..rotateX((1 - tilt) * 0.9 + math.cos(t2pi) * 0.05 * settled)
            ..rotateY((1 - tilt) * -0.5 + math.sin(t2pi) * 0.07 * settled),
          child: photo,
        );

        Widget ripple(double t, Color c) => IgnorePointer(
              child: Opacity(
                opacity: t > 0 && t < 1 ? (1 - t) * 0.6 : 0,
                child: Container(
                  width: p * (1 + t * 1.1),
                  height: p * (1 + t * 1.1),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: c, width: 2.5 * (1 - t) + 0.5),
                  ),
                ),
              ),
            );

        Widget badgeAt(double pop, double baseAngle, Color accent, Widget icon) {
          final a = baseAngle + spin;
          return Transform.translate(
            offset: Offset.fromDirection(a, orbitR * pop.clamp(0.0, 1.2)),
            child: Transform.scale(
              scale: pop,
              child: Transform.rotate(
                angle: (1 - pop) * -math.pi,
                child: _Badge(size: badge, accent: accent, child: icon),
              ),
            ),
          );
        }

        final hero = SizedBox(
          width: stage,
          height: stage,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              // Dashed orbit path + travelling sparks
              CustomPaint(
                size: Size.square(orbitR * 2),
                painter: _OrbitPainter(t: orbitPath, spin: spin),
              ),
              ripple(phase(0.22, 0.52), green),
              ripple(phase(0.30, 0.60), blue),
              // Gradient ring that draws itself, then slowly turns
              CustomPaint(
                size: Size.square(p + 18),
                painter: _RingPainter(t: ring, spin: spin * 1.5),
              ),
              photo,
              badgeAt(popA, -math.pi * 0.78, green,
                  Icon(Icons.android, color: green, size: badge * 0.6)),
              badgeAt(popF, math.pi * 0.22, blue,
                  FlutterLogo(size: badge * 0.5)),
            ],
          ),
        );

        final content = Stack(
          alignment: Alignment.center,
          children: [
            Transform.translate(
              offset: Offset(-p * 0.35, -p * 0.55),
              child: _Glow(color: green, size: p * 3.4 * glow),
            ),
            Transform.translate(
              offset: Offset(p * 0.35, -p * 0.25),
              child: _Glow(color: blueLight, size: p * 3.4 * glow),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Transform.translate(offset: Offset(0, bob), child: hero),
                SizedBox(height: small ? 4 : 8),
                Opacity(
                  opacity: hi,
                  child: Transform.translate(
                    offset: Offset(0, (1 - hi) * 10),
                    child: Text("Hi, I'm",
                        style: mono(small ? 13 : 15, color: muted)),
                  ),
                ),
                const SizedBox(height: 6),
                // Name, letter by letter, rising out of a soft blur
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final (i, ch) in '${d.name}.'.split('').indexed)
                          Builder(builder: (_) {
                            final start = 0.50 + i * 0.010;
                            final t = phase(start, start + 0.10,
                                Curves.easeOutBack);
                            final isDot = i == d.name.length;
                            final s = (1 - t.clamp(0.0, 1.0)) * 8;
                            Widget glyph = Text(ch == ' ' ? ' ' : ch,
                                style: display(small ? 34 : 54,
                                    color: isDot ? green : ink));
                            if (!small && s > 0.05) {
                              glyph = ImageFiltered(
                                imageFilter:
                                    ui.ImageFilter.blur(sigmaX: s, sigmaY: s),
                                child: glyph,
                              );
                            }
                            return Opacity(
                              opacity: t.clamp(0.0, 1.0),
                              child: Transform.translate(
                                offset: Offset(0, (1 - t) * 28),
                                child: glyph,
                              ),
                            );
                          }),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Opacity(
                  opacity: sub,
                  child: Transform.translate(
                    offset: Offset(0, (1 - sub) * 14),
                    child: Text.rich(
                      TextSpan(children: [
                        TextSpan(
                            text: 'Android',
                            style: mono(small ? 13 : 16, color: greenDark)),
                        TextSpan(
                            text: '  ·  ', style: mono(small ? 13 : 16)),
                        TextSpan(
                            text: 'Flutter',
                            style: mono(small ? 13 : 16, color: blue)),
                        TextSpan(
                            text: '  ·  Developer',
                            style: mono(small ? 13 : 16)),
                      ]),
                    ),
                  ),
                ),
                SizedBox(height: small ? 28 : 36),
                // Progress bar
                SizedBox(
                  width: small ? 180 : 240,
                  height: 4,
                  child: Stack(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: line,
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                      FractionallySizedBox(
                        widthFactor: bar,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(9),
                            gradient: const LinearGradient(
                                colors: [green, blueLight, blue]),
                            boxShadow: [
                              BoxShadow(
                                  color: blue.withValues(alpha: 0.35 * bar),
                                  blurRadius: 10),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        );

        return IgnorePointer(
          ignoring: exit > 0.2,
          child: ClipPath(
            clipper: _HoleClipper(exit),
            child: ColoredBox(
              color: white,
              child: Opacity(
                opacity: 1 - exit,
                child: Transform.scale(scale: 1 + exit * 0.15, child: content),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Badge extends StatelessWidget {
  final double size;
  final Color accent;
  final Widget child;
  const _Badge({required this.size, required this.accent, required this.child});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [white, Color.lerp(white, accent, 0.12)!],
          ),
          border: Border.all(color: accent.withValues(alpha: 0.35), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: accent.withValues(alpha: 0.30),
              blurRadius: size * 0.45,
              offset: Offset(0, size * 0.15),
            ),
          ],
        ),
        child: child,
      );
}

class _Glow extends StatelessWidget {
  final Color color;
  final double size;
  const _Glow({required this.color, required this.size});

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(colors: [
              color.withValues(alpha: 0.16),
              color.withValues(alpha: 0),
            ]),
          ),
        ),
      );
}

/// Green→blue ring around the photo: draws from 0 to a full circle as [t]
/// goes 0 → 1, rotating by [spin].
class _RingPainter extends CustomPainter {
  final double t;
  final double spin;
  const _RingPainter({required this.t, required this.spin});

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0) return;
    final rect = (Offset.zero & size).deflate(2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        colors: const [green, blueLight, blue, green],
        transform: GradientRotation(spin),
      ).createShader(rect);
    canvas.drawArc(rect, -math.pi / 2 + spin * 0.3, t * 2 * math.pi, false, paint);
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.t != t || old.spin != spin;
}

/// Faint dashed orbit with a few sparks travelling along it.
class _OrbitPainter extends CustomPainter {
  final double t;
  final double spin;
  const _OrbitPainter({required this.t, required this.spin});

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0) return;
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final dash = Paint()
      ..color = muted.withValues(alpha: 0.28 * t)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    const n = 64;
    for (var i = 0; i < n; i++) {
      if (i / n > t) break;
      final a0 = i / n * 2 * math.pi - math.pi / 2;
      final a1 = a0 + math.pi / n;
      canvas.drawLine(c + Offset.fromDirection(a0, r),
          c + Offset.fromDirection(a1, r), dash);
    }
    for (var k = 0; k < 3; k++) {
      final a = -spin * 1.4 + k * 2 * math.pi / 3;
      canvas.drawCircle(
        c + Offset.fromDirection(a, r),
        k == 0 ? 3.5 : 2.5,
        Paint()..color = (k.isEven ? green : blue).withValues(alpha: 0.8 * t),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _OrbitPainter old) =>
      old.t != t || old.spin != spin;
}

/// Circle that grows from the centre — the photo "irises" open.
class _IrisClipper extends CustomClipper<Path> {
  final double t;
  const _IrisClipper(this.t);

  @override
  Path getClip(Size size) => Path()
    ..addOval(Rect.fromCircle(
        center: size.center(Offset.zero), radius: size.shortestSide / 2 * t));

  @override
  bool shouldReclip(covariant _IrisClipper old) => old.t != t;
}

/// Full-screen rect with a growing circular hole in the centre.
class _HoleClipper extends CustomClipper<Path> {
  final double t;
  const _HoleClipper(this.t);

  @override
  Path getClip(Size size) {
    final path = Path()..addRect(Offset.zero & size);
    if (t > 0) {
      final r = size.longestSide * 0.75 * t;
      path
        ..fillType = PathFillType.evenOdd
        ..addOval(Rect.fromCircle(center: size.center(Offset.zero), radius: r));
    }
    return path;
  }

  @override
  bool shouldReclip(covariant _HoleClipper old) => old.t != t;
}
