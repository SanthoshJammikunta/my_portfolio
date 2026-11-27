import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import 'brand_icons.dart';
import 'data.dart' as d;
import 'splash.dart';

// Always-light palette: white page, ink text, Android green + Flutter blue.
const white = Colors.white;
const ink = Color(0xFF0B0F19);
const muted = Color(0xFF5B6475);
const line = Color(0xFFE8EAF0);
const dotColor = Color(0xFFC3C9D4);
const green = Color(0xFF3DDC84);
const greenDark = Color(0xFF0A8F4F);
const blue = Color(0xFF027DFD);
const blueLight = Color(0xFF54C5F8);
const maxWidth = 1160.0;

const projectIcons = [
  Icons.nfc,
  Icons.inventory_2_outlined,
  Icons.point_of_sale,
  Icons.soup_kitchen_outlined,
  Icons.forum_outlined,
  Icons.document_scanner_outlined,
];

void main() {
  // Clean URLs like /work instead of /#/work.
  usePathUrlStrategy();
  runApp(const PortfolioApp());
}

/// One entry per nav tab; each gets its own page and URL.
class SitePage {
  final String name, path, index, label;
  final String? title;
  final Widget Function() body;
  const SitePage(
      this.name, this.path, this.index, this.label, this.title, this.body);
}

final sitePages = [
  SitePage('Work', '/work', '01', 'Experience', 'Where I\'ve shipped.',
      () => const Experience()),
  SitePage('Skills', '/skills', '02', 'Skills', 'My toolbox.',
      () => const Skills()),
  SitePage('Projects', '/projects', '03', 'Projects', 'Things I\'ve built.',
      () => const Projects()),
  SitePage('Background', '/background', '04', 'Background',
      'Education & wins.', () => const Background()),
  SitePage('Contact', '/contact', '05', 'Contact', null, () => const Contact()),
];

/// Navigate to [path] unless it's already the current page.
void goTo(BuildContext context, String path) {
  if (ModalRoute.of(context)?.settings.name == path) return;
  if (path == '/') {
    Navigator.of(context).pushNamedAndRemoveUntil('/', (_) => false);
  } else {
    Navigator.of(context).pushNamed(path);
  }
}

Route<void> _route(RouteSettings settings) {
  final name = settings.name ?? '/';
  final match = sitePages.where((p) => p.path == name);
  final Widget page = match.isEmpty ? const HomePage() : TabPage(match.first);
  return PageRouteBuilder(
    settings: RouteSettings(
        name: match.isEmpty ? '/' : name, arguments: settings.arguments),
    transitionDuration: const Duration(milliseconds: 450),
    reverseTransitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (_, animation, _, child) {
      final a = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: a,
        child: SlideTransition(
          position: Tween(begin: const Offset(0, 0.03), end: Offset.zero)
              .animate(a),
          child: child,
        ),
      );
    },
  );
}

class PortfolioApp extends StatelessWidget {
  const PortfolioApp({super.key});

  @override
  Widget build(BuildContext context) {
    final base = ThemeData(brightness: Brightness.light, useMaterial3: true);
    return MaterialApp(
      title: '${d.name} · ${d.title}',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.light,
      theme: base.copyWith(
        scaffoldBackgroundColor: white,
        canvasColor: white,
        colorScheme: const ColorScheme.light(
          primary: ink,
          secondary: blue,
          surface: white,
        ),
        textTheme: GoogleFonts.interTextTheme(base.textTheme)
            .apply(bodyColor: ink, displayColor: ink),
      ),
      onGenerateRoute: _route,
      // The splash plays once on first load, whichever page was opened.
      builder: (context, child) => SplashGate(child: child!),
    );
  }
}

/// Plays the splash intro, then reveals the app (and its pages) underneath.
class SplashGate extends StatefulWidget {
  final Widget child;
  const SplashGate({super.key, required this.child});

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> {
  bool showPage = false, splashDone = false;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: white,
      child: Stack(
        children: [
          if (showPage) widget.child,
          if (!splashDone)
            Positioned.fill(
              child: SplashScreen(
                onReveal: () => setState(() => showPage = true),
                onDone: () => setState(() => splashDone = true),
              ),
            ),
        ],
      ),
    );
  }
}

Future<void> openLink(String url) =>
    launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

TextStyle display(double size, {Color color = ink}) => GoogleFonts.spaceGrotesk(
    fontSize: size,
    fontWeight: FontWeight.w700,
    color: color,
    height: 1.02,
    letterSpacing: -size * 0.03);

TextStyle mono(double size, {Color color = muted}) =>
    GoogleFonts.jetBrainsMono(fontSize: size, color: color);

bool isWide(BuildContext context) => MediaQuery.sizeOf(context).width >= 900;

// ---------------------------------------------------------------------------
// Page
// ---------------------------------------------------------------------------

/// Shared frame for every page: nav bar (with the current tab marked),
/// mobile drawer, scrolling body and footer.
class PageShell extends StatefulWidget {
  /// The nav tab this page belongs to, or null for the home page.
  final SitePage? current;
  final List<Widget> children;
  const PageShell({super.key, required this.current, required this.children});

  @override
  State<PageShell> createState() => _PageShellState();
}

class _PageShellState extends State<PageShell> {
  final scroll = ScrollController();

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final current = widget.current;
    return Title(
      title: current == null
          ? '${d.name} · ${d.title}'
          : '${current.name} · ${d.name}',
      color: ink,
      child: Scaffold(
        backgroundColor: white,
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(72),
          child: NavBar(
            items: [for (final p in sitePages) p.name],
            active: current?.name,
            onTap: (name) => goTo(
                context, sitePages.firstWhere((p) => p.name == name).path),
            onLogo: () => goTo(context, '/'),
            onHire: () => goTo(context, '/contact'),
            wide: wide,
          ),
        ),
        endDrawer: wide
            ? null
            : Drawer(
                backgroundColor: white,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 64, 24, 24),
                  children: [
                    for (final p in [null, ...sitePages])
                      Builder(
                        builder: (ctx) {
                          final active = p?.name == current?.name;
                          return InkWell(
                            onTap: () {
                              Navigator.pop(ctx);
                              goTo(context, p?.path ?? '/');
                            },
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 14),
                              child: Row(children: [
                                Text(p?.index ?? '00',
                                    style: mono(12, color: greenDark)),
                                const SizedBox(width: 14),
                                Text(p?.name ?? 'Home',
                                    style: display(26,
                                        color: active ? ink : muted)),
                                if (active) ...[
                                  const SizedBox(width: 10),
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                        color: green, shape: BoxShape.circle),
                                  ),
                                ],
                              ]),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
        body: SingleChildScrollView(
          controller: scroll,
          child: Column(
            children: [
              ...widget.children,
              Footer(
                onTop: () => scroll.animateTo(0,
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.easeInOutCubic),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) => PageShell(
        current: null,
        children: [
          HeroSection(
            onContact: () => goTo(context, '/contact'),
            onProjects: () => goTo(context, '/projects'),
          ),
          const Marquee(),
          const Stats(),
          const Section(
            index: '00',
            label: 'Explore',
            title: 'Take a look around.',
            child: ExploreLinks(),
          ),
        ],
      );
}

class TabPage extends StatelessWidget {
  final SitePage page;
  const TabPage(this.page, {super.key});

  @override
  Widget build(BuildContext context) {
    final i = sitePages.indexOf(page);
    final next = i + 1 < sitePages.length ? sitePages[i + 1] : null;
    return PageShell(
      current: page,
      children: [
        Section(
          index: page.index,
          label: page.label,
          title: page.title,
          child: page.body(),
        ),
        NextPageLink(next: next),
      ],
    );
  }
}

/// Grid of cards on the home page, one per tab page.
class ExploreLinks extends StatelessWidget {
  const ExploreLinks({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final cols = c.maxWidth >= 900 ? 3 : (c.maxWidth >= 560 ? 2 : 1);
      final w = (c.maxWidth - (cols - 1) * 16) / cols;
      return Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          for (final (i, p) in sitePages.indexed)
            Reveal(
              delay: Duration(milliseconds: 80 * i),
              child: SizedBox(width: w, child: _ExploreCard(page: p)),
            ),
        ],
      );
    });
  }
}

class _ExploreCard extends StatefulWidget {
  final SitePage page;
  const _ExploreCard({required this.page});

  @override
  State<_ExploreCard> createState() => _ExploreCardState();
}

class _ExploreCardState extends State<_ExploreCard> {
  bool hover = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.page;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => hover = true),
      onExit: (_) => setState(() => hover = false),
      child: GestureDetector(
        onTap: () => goTo(context, p.path),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          transform: Matrix4.translationValues(0, hover ? -4 : 0, 0),
          padding: const EdgeInsets.all(26),
          decoration: BoxDecoration(
            color: white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: hover ? ink : line, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: ink.withValues(alpha: hover ? 0.10 : 0.03),
                blurRadius: hover ? 30 : 12,
                offset: Offset(0, hover ? 14 : 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.index, style: mono(13, color: greenDark)),
                    const SizedBox(height: 10),
                    Text(p.name, style: display(28)),
                    const SizedBox(height: 6),
                    Text(p.title ?? 'Let\'s build something great.',
                        style: const TextStyle(color: muted, fontSize: 15)),
                  ],
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: hover ? ink : white,
                  shape: BoxShape.circle,
                  border: Border.all(color: hover ? ink : line, width: 1.5),
                ),
                child: Icon(Icons.arrow_outward,
                    size: 20, color: hover ? white : ink),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Next: Skills →" at the bottom of a tab page (or back home on the last).
class NextPageLink extends StatefulWidget {
  final SitePage? next;
  const NextPageLink({super.key, required this.next});

  @override
  State<NextPageLink> createState() => _NextPageLinkState();
}

class _NextPageLinkState extends State<NextPageLink> {
  bool hover = false;

  @override
  Widget build(BuildContext context) {
    final next = widget.next;
    final wide = isWide(context);
    return Constrained(
      padding: EdgeInsets.fromLTRB(20, wide ? 96 : 64, 20, 0),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => hover = true),
        onExit: (_) => setState(() => hover = false),
        child: GestureDetector(
          onTap: () => goTo(context, next?.path ?? '/'),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 28),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: line)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(next == null ? 'BACK TO' : 'NEXT',
                          style: const TextStyle(
                              letterSpacing: 2.5,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: muted)),
                      const SizedBox(height: 8),
                      Text(next?.name ?? 'Home',
                          style: display(wide ? 48 : 34,
                              color: hover ? greenDark : ink)),
                    ],
                  ),
                ),
                AnimatedPadding(
                  duration: const Duration(milliseconds: 250),
                  padding: EdgeInsets.only(right: hover ? 0 : 12),
                  child: Icon(Icons.arrow_forward,
                      size: wide ? 36 : 28, color: hover ? greenDark : ink),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared building blocks
// ---------------------------------------------------------------------------

class Constrained extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const Constrained({super.key, required this.child, required this.padding});

  @override
  Widget build(BuildContext context) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: maxWidth),
          child: Padding(padding: padding, child: child),
        ),
      );
}

/// Fades and slides its child in the first time it scrolls into view.
/// Pass [builder] instead of [child] to drive custom effects from the
/// animation value (0 → 1).
class Reveal extends StatefulWidget {
  final Widget? child;
  final Widget Function(BuildContext, double)? builder;
  final Duration delay;
  const Reveal({super.key, this.child, this.builder, this.delay = Duration.zero});

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final controller = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 900));
  late final curve =
      CurvedAnimation(parent: controller, curve: Curves.easeOutCubic);
  ScrollPosition? position;
  Timer? timer;
  bool shown = false;
  double viewport = 800;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    position?.removeListener(check);
    position = Scrollable.maybeOf(context)?.position;
    position?.addListener(check);
    WidgetsBinding.instance.addPostFrameCallback((_) => check());
  }

  void check() {
    if (shown || !mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.attached || !box.hasSize) return;
    if (box.localToGlobal(Offset.zero).dy < viewport * 0.92) {
      shown = true;
      position?.removeListener(check);
      timer = Timer(widget.delay, () {
        if (mounted) controller.forward();
      });
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    position?.removeListener(check);
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    viewport = MediaQuery.sizeOf(context).height;
    return AnimatedBuilder(
      animation: curve,
      builder: (context, _) {
        final t = curve.value;
        final content = widget.builder?.call(context, t) ?? widget.child!;
        return Opacity(
          opacity: t,
          child: Transform.translate(
              offset: Offset(0, (1 - t) * 40), child: content),
        );
      },
    );
  }
}

/// A white card that lifts and casts a soft shadow on hover.
class HoverCard extends StatefulWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color accent;
  final VoidCallback? onTap;
  const HoverCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(28),
    this.accent = green,
    this.onTap,
  });

  @override
  State<HoverCard> createState() => _HoverCardState();
}

class _HoverCardState extends State<HoverCard> {
  bool hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => hover = true),
      onExit: (_) => setState(() => hover = false),
      cursor: widget.onTap != null
          ? SystemMouseCursors.click
          : MouseCursor.defer,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          transform: Matrix4.translationValues(0, hover ? -6 : 0, 0),
          padding: widget.padding,
          decoration: BoxDecoration(
            color: white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
                color: hover ? widget.accent.withValues(alpha: 0.5) : line),
            boxShadow: [
              BoxShadow(
                color: (hover ? widget.accent : ink)
                    .withValues(alpha: hover ? 0.14 : 0.03),
                blurRadius: hover ? 36 : 12,
                offset: Offset(0, hover ? 18 : 4),
              ),
            ],
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

class Pill extends StatelessWidget {
  final String text;
  final Color color;
  final double size;
  const Pill(this.text, {super.key, this.color = blue, this.size = 13});

  @override
  Widget build(BuildContext context) {
    final fg = color == green
        ? greenDark
        : color == blueLight
            ? const Color(0xFF0277BD)
            : color;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: size, vertical: size * 0.5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.22)),
      ),
      child: Text(text,
          style: TextStyle(
              color: fg, fontSize: size, fontWeight: FontWeight.w600)),
    );
  }
}

class GradientText extends StatelessWidget {
  final String text;
  final TextStyle style;
  const GradientText(this.text, {super.key, required this.style});

  @override
  Widget build(BuildContext context) => ShaderMask(
        blendMode: BlendMode.srcIn,
        shaderCallback: (r) => const LinearGradient(
          colors: [greenDark, green, blueLight, blue],
          stops: [0, 0.35, 0.7, 1],
        ).createShader(r),
        // Extra line height so descenders (g, y) aren't clipped by the mask.
        child: Text(text, style: style.copyWith(height: 1.25)),
      );
}

class PulseDot extends StatefulWidget {
  const PulseDot({super.key});

  @override
  State<PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<PulseDot>
    with SingleTickerProviderStateMixin {
  late final c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1600))
    ..repeat();

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 18,
        height: 18,
        child: AnimatedBuilder(
          animation: c,
          builder: (_, _) => Stack(alignment: Alignment.center, children: [
            Container(
              width: 8 + 10 * c.value,
              height: 8 + 10 * c.value,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: green.withValues(alpha: 0.5 * (1 - c.value)),
              ),
            ),
            Container(
                width: 8,
                height: 8,
                decoration:
                    const BoxDecoration(shape: BoxShape.circle, color: green)),
          ]),
        ),
      );
}

/// Faint dot grid that fades out from a focal point.
class DotGridPainter extends CustomPainter {
  final Alignment focus;
  const DotGridPainter({this.focus = const Alignment(0.7, -0.4)});

  @override
  void paint(Canvas canvas, Size size) {
    const gap = 22.0;
    final fx = (focus.x + 1) / 2 * size.width;
    final fy = (focus.y + 1) / 2 * size.height;
    final reach = math.max(size.width, size.height) * 0.6;
    final paint = Paint();
    for (var x = gap / 2; x < size.width; x += gap) {
      for (var y = gap / 2; y < size.height; y += gap) {
        final dist = math.sqrt(math.pow(x - fx, 2) + math.pow(y - fy, 2));
        final o = (1 - dist / reach).clamp(0.0, 1.0);
        if (o < 0.03) continue;
        paint.color = dotColor.withValues(alpha: o);
        canvas.drawCircle(Offset(x, y), 1.3, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant DotGridPainter old) => old.focus != focus;
}

// ---------------------------------------------------------------------------
// Nav
// ---------------------------------------------------------------------------

class Logo extends StatelessWidget {
  const Logo({super.key});

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 38,
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
              color: ink, borderRadius: BorderRadius.circular(11)),
          child: Text('SJ', style: display(15, color: white)),
        ),
        const SizedBox(width: 10),
        Text.rich(TextSpan(children: [
          TextSpan(text: 'santhosh', style: display(18)),
          TextSpan(text: '.dev', style: display(18, color: greenDark)),
        ])),
      ]);
}

class NavBar extends StatelessWidget {
  final List<String> items;
  final String? active;
  final void Function(String) onTap;
  final VoidCallback onLogo, onHire;
  final bool wide;
  const NavBar({
    super.key,
    required this.items,
    this.active,
    required this.onTap,
    required this.onLogo,
    required this.onHire,
    required this.wide,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: white.withValues(alpha: 0.96),
        border: const Border(bottom: BorderSide(color: line)),
      ),
      child: SafeArea(
        child: Constrained(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SizedBox(
            height: 72,
            child: Row(
              children: [
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(onTap: onLogo, child: const Logo()),
                ),
                const Spacer(),
                if (wide) ...[
                  for (final i in items)
                    NavLink(i, active: i == active, onTap: () => onTap(i)),
                  const SizedBox(width: 16),
                  FilledButton(
                    onPressed: onHire,
                    style: FilledButton.styleFrom(
                      backgroundColor: ink,
                      foregroundColor: white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 22, vertical: 16),
                    ),
                    child: const Text('Let\'s talk  →'),
                  ),
                ] else
                  Builder(
                    builder: (ctx) => IconButton(
                      icon: const Icon(Icons.menu_rounded, color: ink),
                      onPressed: () => Scaffold.of(ctx).openEndDrawer(),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class NavLink extends StatefulWidget {
  final String text;
  final bool active;
  final VoidCallback onTap;
  const NavLink(this.text,
      {super.key, required this.onTap, this.active = false});

  @override
  State<NavLink> createState() => _NavLinkState();
}

class _NavLinkState extends State<NavLink> {
  bool hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => hover = true),
      onExit: (_) => setState(() => hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(widget.text,
                style: TextStyle(
                    color: hover || widget.active ? ink : muted,
                    fontWeight:
                        widget.active ? FontWeight.w700 : FontWeight.w500)),
            const SizedBox(height: 4),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 2,
              width: widget.active ? 28 : (hover ? 20 : 0),
              color: green,
            ),
          ]),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Hero
// ---------------------------------------------------------------------------

class HeroSection extends StatelessWidget {
  final VoidCallback onContact, onProjects;
  const HeroSection(
      {super.key, required this.onContact, required this.onProjects});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 1000;
    final nameSize = wide ? 96.0 : (width >= 600 ? 72.0 : 52.0);

    final intro = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(10, 8, 16, 8),
          decoration: BoxDecoration(
            color: white,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: line),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const PulseDot(),
            const SizedBox(width: 8),
            Flexible(
              child: Text.rich(
                TextSpan(children: [
                  const TextSpan(text: 'Now building '),
                  const TextSpan(
                      text: 'Kavach 4.0',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  TextSpan(
                      text: ' @ Soulfide',
                      style: const TextStyle(color: muted)),
                ]),
                style: const TextStyle(fontSize: 14),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 28),
        // Scale the name down rather than letting "Jammikunta" break mid-word.
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Santhosh', style: display(nameSize)),
              Text.rich(TextSpan(children: [
                TextSpan(text: 'Jammikunta', style: display(nameSize)),
                TextSpan(text: '.', style: display(nameSize, color: green)),
              ])),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text('I build ', style: display(wide ? 34 : 26, color: muted)),
            Typewriter(
              words: const [
                'Android apps.',
                'Flutter apps.',
                'RFID field tools.',
                'POS & kiosk systems.',
                'mobile teams.',
              ],
              style: display(wide ? 34 : 26, color: blue),
            ),
          ],
        ),
        const SizedBox(height: 24),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: const Text(d.summary,
              style: TextStyle(color: muted, fontSize: 17, height: 1.65)),
        ),
        const SizedBox(height: 36),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            FilledButton(
              onPressed: onContact,
              style: FilledButton.styleFrom(
                backgroundColor: ink,
                foregroundColor: white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 22),
                textStyle:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              child: const Text('Get in touch  →'),
            ),
            OutlinedButton(
              onPressed: onProjects,
              style: OutlinedButton.styleFrom(
                foregroundColor: ink,
                side: const BorderSide(color: line, width: 1.5),
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 22),
                textStyle:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              child: const Text('See my work'),
            ),
            SocialCircle(
              brand: Brand.linkedin,
              tooltip: 'LinkedIn',
              onTap: () => openLink(d.linkedin),
            ),
            SocialCircle(
              brand: Brand.github,
              tooltip: 'GitHub',
              onTap: () => openLink(d.github),
            ),
          ],
        ),
      ],
    );

    return Stack(
      children: [
        const Positioned.fill(child: CustomPaint(painter: DotGridPainter())),
        Constrained(
          padding: EdgeInsets.fromLTRB(20, wide ? 72 : 48, 20, wide ? 80 : 56),
          child: wide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(child: Reveal(child: intro)),
                    const SizedBox(width: 24),
                    const Reveal(
                        delay: Duration(milliseconds: 250),
                        child: PhoneShowcase(floatingChips: true)),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Reveal(child: intro),
                    const SizedBox(height: 56),
                    const Center(child: PhoneShowcase(floatingChips: false)),
                  ],
                ),
        ),
      ],
    );
  }
}

class Typewriter extends StatefulWidget {
  final List<String> words;
  final TextStyle style;
  const Typewriter({super.key, required this.words, required this.style});

  @override
  State<Typewriter> createState() => _TypewriterState();
}

class _TypewriterState extends State<Typewriter> {
  int word = 0, chars = 0, pause = 0;
  bool deleting = false;
  late final Timer timer;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(milliseconds: 65), (_) => tick());
  }

  void tick() {
    setState(() {
      if (pause > 0) {
        pause--;
      } else if (!deleting) {
        if (chars < widget.words[word].length) {
          chars++;
        } else {
          deleting = true;
          pause = 28;
        }
      } else if (chars > 0) {
        chars--;
      } else {
        deleting = false;
        word = (word + 1) % widget.words.length;
        pause = 4;
      }
    });
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final blinkOn = (DateTime.now().millisecondsSinceEpoch ~/ 450).isEven;
    final size = widget.style.fontSize ?? 30;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(widget.words[word].substring(0, chars), style: widget.style),
        const SizedBox(width: 3),
        Opacity(
          opacity: blinkOn || pause == 0 ? 1 : 0,
          child: Container(width: 3, height: size * 1.05, color: green),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Phone mockup: a tiny working "portfolio app" inside an Android device.
// ---------------------------------------------------------------------------

class PhoneShowcase extends StatefulWidget {
  final bool floatingChips;
  const PhoneShowcase({super.key, required this.floatingChips});

  @override
  State<PhoneShowcase> createState() => _PhoneShowcaseState();
}

class _PhoneShowcaseState extends State<PhoneShowcase>
    with SingleTickerProviderStateMixin {
  late final float = AnimationController(
      vsync: this, duration: const Duration(seconds: 6))
    ..repeat();

  @override
  void dispose() {
    float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const chips = [
      // label, color, left, top, right, phase
      ('Kotlin', blue, 0.0, 90.0, null, 0.0),
      ('Jetpack Compose', green, null, 40.0, 0.0, 0.25),
      ('Dart', blueLight, null, 250.0, 0.0, 0.5),
      ('RFID', green, 10.0, 380.0, null, 0.7),
      ('Firebase', Color(0xFFFFA000), null, 490.0, 20.0, 0.4),
    ];

    Widget glow = Positioned.fill(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            colors: [
              green.withValues(alpha: 0.18),
              blueLight.withValues(alpha: 0.10),
              white.withValues(alpha: 0),
            ],
            stops: const [0, 0.4, 0.72],
          ),
        ),
      ),
    );

    if (!widget.floatingChips) {
      return SizedBox(
        width: 340,
        height: 620,
        child: Stack(alignment: Alignment.center, children: [
          glow,
          AnimatedBuilder(
            animation: float,
            builder: (_, child) => Transform.translate(
                offset: Offset(0, math.sin(float.value * 2 * math.pi) * 6),
                child: child),
            child: const Phone(),
          ),
        ]),
      );
    }

    return SizedBox(
      width: 440,
      height: 620,
      child: AnimatedBuilder(
        animation: float,
        builder: (context, phone) {
          double bob(double phase, double amp) =>
              math.sin((float.value + phase) * 2 * math.pi) * amp;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              glow,
              Positioned(
                left: 80,
                top: 20 + bob(0, 6),
                child: phone!,
              ),
              for (final (label, color, left, top, right, phase) in chips)
                Positioned(
                  left: left,
                  right: right,
                  top: top + bob(phase, 10),
                  child: FloatChip(label, color: color),
                ),
            ],
          );
        },
        child: const Phone(),
      ),
    );
  }
}

class FloatChip extends StatelessWidget {
  final String label;
  final Color color;
  const FloatChip(this.label, {super.key, required this.color});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: line),
          boxShadow: [
            BoxShadow(
                color: ink.withValues(alpha: 0.08),
                blurRadius: 24,
                offset: const Offset(0, 10)),
          ],
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 8),
          Text(label,
              style:
                  const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        ]),
      );
}

class Phone extends StatefulWidget {
  const Phone({super.key});

  @override
  State<Phone> createState() => _PhoneState();
}

class _PhoneState extends State<Phone> {
  int tab = 0;
  bool userTouched = false;
  late final Timer timer;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(milliseconds: 3800), (_) {
      if (!userTouched) setState(() => tab = (tab + 1) % 3);
    });
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const tabs = [
      (Icons.person_outline, Icons.person, 'Profile'),
      (Icons.work_outline, Icons.work, 'Work'),
      (Icons.apps_outlined, Icons.apps, 'Apps'),
    ];
    final screens = [
      const _ProfileScreen(),
      const _WorkScreen(),
      const _AppsScreen(),
    ];

    return Container(
      width: 280,
      height: 580,
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: ink,
        borderRadius: BorderRadius.circular(46),
        boxShadow: [
          BoxShadow(
              color: ink.withValues(alpha: 0.25),
              blurRadius: 50,
              offset: const Offset(0, 30)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(38),
        child: ColoredBox(
          color: white,
          child: Column(
            children: [
              // Status bar with punch-hole camera
              SizedBox(
                height: 34,
                child: Stack(alignment: Alignment.center, children: [
                  Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                          color: ink, shape: BoxShape.circle)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    child: Row(children: [
                      const Text('9:41',
                          style: TextStyle(
                              fontSize: 11, fontWeight: FontWeight.w700)),
                      const Spacer(),
                      for (final i in [
                        Icons.signal_cellular_alt,
                        Icons.wifi,
                        Icons.battery_full
                      ])
                        Padding(
                          padding: const EdgeInsets.only(left: 3),
                          child: Icon(i, size: 12),
                        ),
                    ]),
                  ),
                ]),
              ),
              // App bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                child: Row(children: [
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                          colors: [green, blue],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight),
                    ),
                    child: Text('SJ', style: display(14, color: white)),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(d.name,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w700)),
                        Text(d.title,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 10, color: muted)),
                      ],
                    ),
                  ),
                  const Icon(Icons.more_vert, size: 18, color: muted),
                ]),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 380),
                  switchInCurve: Curves.easeOutCubic,
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: SlideTransition(
                      position: Tween(
                              begin: const Offset(0.08, 0), end: Offset.zero)
                          .animate(anim),
                      child: child,
                    ),
                  ),
                  child: KeyedSubtree(key: ValueKey(tab), child: screens[tab]),
                ),
              ),
              // Bottom navigation
              Container(
                height: 62,
                decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: line))),
                child: Row(
                  children: [
                    for (final (i, (icon, activeIcon, label)) in tabs.indexed)
                      Expanded(
                        child: InkWell(
                          onTap: () => setState(() {
                            userTouched = true;
                            tab = i;
                          }),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 3),
                                decoration: BoxDecoration(
                                  color: tab == i
                                      ? green.withValues(alpha: 0.18)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Icon(tab == i ? activeIcon : icon,
                                    size: 18,
                                    color: tab == i ? greenDark : muted),
                              ),
                              const SizedBox(height: 3),
                              Text(label,
                                  style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: tab == i
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: tab == i ? ink : muted)),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              // Gesture bar
              Padding(
                padding: const EdgeInsets.only(bottom: 7, top: 2),
                child: Container(
                  width: 90,
                  height: 4,
                  decoration: BoxDecoration(
                      color: ink, borderRadius: BorderRadius.circular(9)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileScreen extends StatelessWidget {
  const _ProfileScreen();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: [
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 1.6,
          children: [
            for (final (i, (value, label)) in d.stats.indexed)
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: (i.isEven ? green : blue).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(value,
                        style: display(20,
                            color: i.isEven ? greenDark : blue)),
                    const SizedBox(height: 2),
                    Text(label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 9.5, color: muted)),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: ink,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Row(children: [
            Icon(Icons.train_outlined, color: green, size: 22),
            SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('NOW BUILDING',
                      style: TextStyle(
                          fontSize: 8.5,
                          letterSpacing: 1.2,
                          color: green,
                          fontWeight: FontWeight.w700)),
                  SizedBox(height: 2),
                  Text('Kavach 4.0 · Indian Railways',
                      style: TextStyle(
                          fontSize: 11,
                          color: white,
                          fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 5,
          runSpacing: 5,
          children: [
            for (final s in ['Kotlin', 'Dart', 'Compose', 'Bloc', 'Hilt', 'Room'])
              Pill(s, color: s == 'Dart' || s == 'Bloc' ? blue : green, size: 9.5),
          ],
        ),
      ],
    );
  }
}

class _WorkScreen extends StatelessWidget {
  const _WorkScreen();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: [
        const Text('Experience',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        for (final (i, j) in d.jobs.indexed)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              border: Border.all(color: line),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: [green, blue, blueLight][i].withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(j.company[0],
                    style: display(14, color: [greenDark, blue, blue][i])),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(j.role,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 11, fontWeight: FontWeight.w700)),
                    Text(j.company,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 10, color: muted)),
                    Text(j.period,
                        style: const TextStyle(fontSize: 9, color: muted)),
                  ],
                ),
              ),
            ]),
          ),
      ],
    );
  }
}

class _AppsScreen extends StatelessWidget {
  const _AppsScreen();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: [
        const Text('Shipped apps',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        for (final (i, p) in d.projects.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: i.isEven
                        ? [green, const Color(0xFF1DB96B)]
                        : [blueLight, blue],
                  ),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(projectIcons[i], size: 16, color: white),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.title,
                        style: const TextStyle(
                            fontSize: 11, fontWeight: FontWeight.w700)),
                    Text(p.tag,
                        style: const TextStyle(fontSize: 9.5, color: muted)),
                  ],
                ),
              ),
              if (p.link != null)
                const Icon(Icons.star_rounded, size: 14, color: Color(0xFFFFB300)),
            ]),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Marquee strip of skills
// ---------------------------------------------------------------------------

class Marquee extends StatefulWidget {
  const Marquee({super.key});

  @override
  State<Marquee> createState() => _MarqueeState();
}

class _MarqueeState extends State<Marquee> with SingleTickerProviderStateMixin {
  final controller = ScrollController();
  late final ticker = createTicker(onTick);
  Duration last = Duration.zero;

  static final items = {
    ...d.languages,
    ...d.skillGroups.values.expand((e) => e),
  }.toList();

  @override
  void initState() {
    super.initState();
    ticker.start();
  }

  void onTick(Duration elapsed) {
    final dt = (elapsed - last).inMicroseconds / 1e6;
    last = elapsed;
    if (controller.hasClients) controller.jumpTo(controller.offset + dt * 50);
  }

  @override
  void dispose() {
    ticker.dispose();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 76,
      decoration: const BoxDecoration(
        border: Border.symmetric(horizontal: BorderSide(color: line)),
      ),
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (r) => const LinearGradient(colors: [
          Colors.transparent,
          Colors.black,
          Colors.black,
          Colors.transparent
        ], stops: [0, 0.08, 0.92, 1])
            .createShader(r),
        child: ListView.builder(
          controller: controller,
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          itemBuilder: (_, i) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(children: [
              Text(items[i % items.length],
                  style: display(24,
                      color: i.isEven ? ink : ink.withValues(alpha: 0.35))),
              const SizedBox(width: 36),
              Text('✦',
                  style: TextStyle(
                      fontSize: 18, color: i.isEven ? green : blueLight)),
            ]),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Stats
// ---------------------------------------------------------------------------

class Stats extends StatelessWidget {
  const Stats({super.key});

  @override
  Widget build(BuildContext context) {
    return Constrained(
      padding: const EdgeInsets.fromLTRB(20, 64, 20, 16),
      child: LayoutBuilder(builder: (context, c) {
        final cols = c.maxWidth >= 800 ? 4 : 2;
        final w = (c.maxWidth - 16 * (cols - 1)) / cols;
        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            for (final (i, (value, label)) in d.stats.indexed)
              SizedBox(
                width: w,
                child: Reveal(
                  delay: Duration(milliseconds: 100 * i),
                  builder: (context, t) {
                    final number = int.parse(value.replaceAll(RegExp(r'\D'), ''));
                    final suffix = value.replaceAll(RegExp(r'\d'), '');
                    return HoverCard(
                      accent: i.isEven ? green : blue,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text.rich(TextSpan(children: [
                            TextSpan(
                                text: '${(number * t).round()}',
                                style: display(c.maxWidth >= 800 ? 56 : 44)),
                            TextSpan(
                                text: suffix,
                                style: display(c.maxWidth >= 800 ? 56 : 44,
                                    color: i.isEven ? green : blue)),
                          ])),
                          const SizedBox(height: 8),
                          Text(label,
                              style: const TextStyle(
                                  color: muted, fontWeight: FontWeight.w500)),
                        ],
                      ),
                    );
                  },
                ),
              ),
          ],
        );
      }),
    );
  }
}

// ---------------------------------------------------------------------------
// Section wrapper
// ---------------------------------------------------------------------------

class Section extends StatelessWidget {
  final String index, label;
  final String? title;
  final Widget child;
  const Section({
    super.key,
    required this.index,
    required this.label,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    return Constrained(
      padding: EdgeInsets.fromLTRB(20, wide ? 96 : 64, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Reveal(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Text(index, style: mono(13, color: greenDark)),
                  const SizedBox(width: 12),
                  Container(width: 32, height: 1.5, color: green),
                  const SizedBox(width: 12),
                  Text(label.toUpperCase(),
                      style: const TextStyle(
                          letterSpacing: 2.5,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: muted)),
                ]),
                if (title != null) ...[
                  const SizedBox(height: 16),
                  Text(title!, style: display(wide ? 60 : 40)),
                ],
                const SizedBox(height: 40),
              ],
            ),
          ),
          child,
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Experience
// ---------------------------------------------------------------------------

class Experience extends StatelessWidget {
  const Experience({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: line))),
      child: Column(
        children: [
          for (final (i, j) in d.jobs.indexed)
            Reveal(
              delay: Duration(milliseconds: 120 * i),
              child: JobRow(job: j, index: i),
            ),
        ],
      ),
    );
  }
}

class JobRow extends StatefulWidget {
  final d.Job job;
  final int index;
  const JobRow({super.key, required this.job, required this.index});

  @override
  State<JobRow> createState() => _JobRowState();
}

class _JobRowState extends State<JobRow> {
  bool hover = false;

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final j = widget.job;
    final accent = widget.index.isEven ? green : blue;

    final meta = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('0${widget.index + 1}',
            style: display(wide ? 56 : 40,
                color: hover ? accent : ink.withValues(alpha: 0.12))),
        const SizedBox(height: 8),
        Text(j.period, style: mono(12)),
      ],
    );

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(j.role, style: display(wide ? 30 : 24)),
        const SizedBox(height: 6),
        Text(j.company,
            style: TextStyle(
                color: accent == green ? greenDark : blue,
                fontWeight: FontWeight.w700,
                fontSize: 16)),
        const SizedBox(height: 18),
        for (final p in j.points)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 9, right: 14),
                  width: 6,
                  height: 6,
                  decoration:
                      BoxDecoration(color: accent, shape: BoxShape.circle),
                ),
                Expanded(
                  child: Text(p,
                      style: const TextStyle(
                          color: muted, height: 1.65, fontSize: 15.5)),
                ),
              ],
            ),
          ),
      ],
    );

    return MouseRegion(
      onEnter: (_) => setState(() => hover = true),
      onExit: (_) => setState(() => hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: EdgeInsets.symmetric(
            vertical: wide ? 40 : 28, horizontal: hover && wide ? 24 : 0),
        decoration: BoxDecoration(
          color: white,
          border: Border(
            bottom: const BorderSide(color: line),
            left: BorderSide(
                color: hover ? accent : Colors.transparent, width: 3),
          ),
        ),
        child: wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 220, child: meta),
                  Expanded(child: body),
                  AnimatedRotation(
                    duration: const Duration(milliseconds: 300),
                    turns: hover ? 0 : -0.125,
                    child: Icon(Icons.arrow_forward,
                        color: hover ? accent : line, size: 28),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [meta, const SizedBox(height: 16), body],
              ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Skills
// ---------------------------------------------------------------------------

class Skills extends StatelessWidget {
  const Skills({super.key});

  @override
  Widget build(BuildContext context) {
    final groups = [
      ('Languages', 'What I write in', d.languages, blue,
          const Icon(Icons.code_rounded, color: blue, size: 28)),
      ('Android', 'Native, modern, Compose-first', d.skillGroups['Android']!,
          green, const Icon(Icons.android, color: green, size: 30)),
      ('Flutter', 'Mobile & Windows desktop', d.skillGroups['Flutter']!,
          blueLight, const FlutterLogo(size: 28)),
      ('Backend & Tools', 'Shipping it end to end',
          d.skillGroups['Backend & Tools']!, ink,
          const Icon(Icons.dns_outlined, color: ink, size: 28)),
    ];

    return LayoutBuilder(builder: (context, c) {
      final cols = c.maxWidth >= 800 ? 2 : 1;
      final w = (c.maxWidth - 20 * (cols - 1)) / cols;
      return Wrap(
        spacing: 20,
        runSpacing: 20,
        children: [
          for (final (i, (name, sub, items, color, icon)) in groups.indexed)
            SizedBox(
              width: w,
              child: Reveal(
                delay: Duration(milliseconds: 100 * i),
                child: HoverCard(
                  accent: color == ink ? blue : color,
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Container(
                          width: 56,
                          height: 56,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: icon,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(name, style: display(24)),
                              const SizedBox(height: 4),
                              Text(sub,
                                  style: const TextStyle(
                                      color: muted, fontSize: 14)),
                            ],
                          ),
                        ),
                        Text('${items.length}'.padLeft(2, '0'),
                            style: mono(14, color: dotColor)),
                      ]),
                      const SizedBox(height: 24),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final s in items)
                            Pill(s, color: color == ink ? muted : color),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      );
    });
  }
}

// ---------------------------------------------------------------------------
// Projects
// ---------------------------------------------------------------------------

class Projects extends StatelessWidget {
  const Projects({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final cols = c.maxWidth >= 950 ? 3 : c.maxWidth >= 600 ? 2 : 1;
      final w = (c.maxWidth - 20 * (cols - 1)) / cols;
      return Wrap(
        spacing: 20,
        runSpacing: 20,
        children: [
          for (final (i, p) in d.projects.indexed)
            SizedBox(
              width: w,
              child: Reveal(
                delay: Duration(milliseconds: 90 * (i % cols)),
                child: TiltCard(project: p, index: i),
              ),
            ),
        ],
      );
    });
  }
}

/// Project card that tilts in 3D toward the cursor.
class TiltCard extends StatefulWidget {
  final d.Project project;
  final int index;
  const TiltCard({super.key, required this.project, required this.index});

  @override
  State<TiltCard> createState() => _TiltCardState();
}

class _TiltCardState extends State<TiltCard> {
  Offset tilt = Offset.zero;
  bool hover = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.project;
    final i = widget.index;
    final flutter = p.tag.startsWith('Flutter');
    final colors = flutter || i.isOdd
        ? [blueLight, blue]
        : [green, const Color(0xFF1DB96B)];
    final accent = colors.last;

    return LayoutBuilder(builder: (context, c) {
      return MouseRegion(
        cursor: p.link != null || p.shots.isNotEmpty
            ? SystemMouseCursors.click
            : MouseCursor.defer,
        onEnter: (_) => setState(() => hover = true),
        onExit: (_) => setState(() {
          hover = false;
          tilt = Offset.zero;
        }),
        onHover: (e) => setState(() => tilt = Offset(
              (e.localPosition.dx / c.maxWidth) * 2 - 1,
              (e.localPosition.dy / 400) * 2 - 1,
            )),
        child: GestureDetector(
          onTap: p.shots.isNotEmpty
              ? () => openGallery(context, p)
              : p.link != null
                  ? () => openLink(p.link!)
                  : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            transformAlignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0012)
              ..rotateX(-tilt.dy * 0.07)
              ..rotateY(tilt.dx * 0.07),
            decoration: BoxDecoration(
              color: white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                  color: hover ? accent.withValues(alpha: 0.45) : line),
              boxShadow: [
                BoxShadow(
                  color: (hover ? accent : ink)
                      .withValues(alpha: hover ? 0.18 : 0.03),
                  blurRadius: hover ? 40 : 12,
                  offset: Offset(-tilt.dx * 10, hover ? 20 : 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Screenshot preview, or the colorful icon panel when the
                // project has no screenshots.
                if (p.shots.isNotEmpty)
                  ShotsHeader(
                      project: p, index: i, accent: accent, hover: hover)
                else
                Container(
                  height: 200,
                  margin: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        colors.first.withValues(alpha: 0.16),
                        colors.last.withValues(alpha: 0.06),
                      ],
                    ),
                  ),
                  child: Stack(children: [
                    Positioned(
                      right: -20,
                      bottom: -30,
                      child: Icon(projectIcons[i],
                          size: 150, color: accent.withValues(alpha: 0.10)),
                    ),
                    Center(
                      child: AnimatedScale(
                        duration: const Duration(milliseconds: 300),
                        scale: hover ? 1.1 : 1,
                        child: Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                                colors: colors,
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight),
                            borderRadius: BorderRadius.circular(22),
                            boxShadow: [
                              BoxShadow(
                                  color: accent.withValues(alpha: 0.35),
                                  blurRadius: 24,
                                  offset: const Offset(0, 10)),
                            ],
                          ),
                          child: Icon(projectIcons[i], color: white, size: 34),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 14,
                      top: 14,
                      child: Text('0${i + 1}', style: mono(12, color: accent)),
                    ),
                    if (p.link != null)
                      Positioned(
                        right: 14,
                        top: 14,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: hover ? ink : white,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.arrow_outward,
                              size: 16, color: hover ? white : ink),
                        ),
                      ),
                  ]),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 10, 22, 24),
                  child: SizedBox(
                    height: 215,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Pill(p.tag,
                            color: flutter
                                ? blue
                                : p.tag == 'Android'
                                    ? green
                                    : muted,
                            size: 11.5),
                        const SizedBox(height: 14),
                        Text(p.title, style: display(24)),
                        const SizedBox(height: 10),
                        Text(p.description,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: muted, height: 1.55, fontSize: 14.5)),
                        const Spacer(),
                        Wrap(
                          spacing: 14,
                          runSpacing: 4,
                          children: [
                            for (final f in p.features)
                              Row(mainAxisSize: MainAxisSize.min, children: [
                                Icon(Icons.check_circle,
                                    size: 14, color: accent),
                                const SizedBox(width: 6),
                                Text(f,
                                    style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w500)),
                              ]),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}

/// Card header showing a project's screenshots: a fan of phone screens for
/// mobile apps, or the cover image for wide shots. Spreads out on hover.
class ShotsHeader extends StatelessWidget {
  final d.Project project;
  final int index;
  final Color accent;
  final bool hover;
  const ShotsHeader({
    super.key,
    required this.project,
    required this.index,
    required this.accent,
    required this.hover,
  });

  @override
  Widget build(BuildContext context) {
    final p = project;
    const height = 200.0;
    const dur = Duration(milliseconds: 350);
    const curve = Curves.easeOutCubic;

    Widget phone(String path, double w) => Container(
          width: w,
          height: w / 0.565,
          decoration: BoxDecoration(
            color: white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: white, width: 3),
            boxShadow: [
              BoxShadow(
                color: ink.withValues(alpha: 0.18),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(9),
            child: Image.asset(path, fit: BoxFit.cover),
          ),
        );

    final Widget preview;
    if (p.deviceShots) {
      // Product photos side by side on white, lifting on hover.
      preview = Positioned.fill(
        child: Container(
          color: white,
          padding: const EdgeInsets.fromLTRB(12, 30, 12, 34),
          child: Row(children: [
            for (final (k, path) in p.shots.take(3).indexed)
              Expanded(
                child: AnimatedSlide(
                  duration: dur,
                  curve: curve,
                  offset: Offset(0, hover ? -0.04 - k * 0.02 : 0),
                  child: AnimatedScale(
                    duration: dur,
                    curve: curve,
                    scale: hover ? 1.06 : 1,
                    child: Image.asset(path, fit: BoxFit.contain),
                  ),
                ),
              ),
          ]),
        ),
      );
    } else if (p.phoneShots) {
      final shown = p.shots.take(3).toList();
      const w = 88.0;
      final spread = hover ? 70.0 : 54.0;
      // Paint the sides first so the middle screen sits on top.
      final order = [
        if (shown.length > 1) (shown[1], -1),
        if (shown.length > 2) (shown[2], 1),
        (shown[0], 0),
      ];
      preview = Stack(
        alignment: Alignment.center,
        children: [
          for (final (path, side) in order)
            AnimatedContainer(
              duration: dur,
              curve: curve,
              transformAlignment: Alignment.bottomCenter,
              transform: Matrix4.identity()
                ..translateByDouble(side * spread, side == 0 ? (hover ? -6 : 0) : 14, 0, 1)
                ..rotateZ(side * (hover ? 0.14 : 0.10)),
              child: phone(path, side == 0 ? w : w * 0.9),
            ),
        ],
      );
    } else {
      preview = Positioned.fill(
        child: AnimatedScale(
          duration: dur,
          curve: curve,
          scale: hover ? 1.06 : 1,
          child: Image.asset(p.shots.first, fit: BoxFit.cover),
        ),
      );
    }

    return Container(
      width: double.infinity,
      height: height,
      margin: const EdgeInsets.all(10),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [accent.withValues(alpha: 0.16), accent.withValues(alpha: 0.05)],
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          preview,
          // Number badge
          Positioned(
            left: 12,
            top: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: white.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text('0${index + 1}', style: mono(11, color: accent)),
            ),
          ),
          // "View N screens" chip
          Positioned(
            left: 12,
            bottom: 12,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: hover ? ink : white.withValues(alpha: 0.94),
                borderRadius: BorderRadius.circular(999),
                boxShadow: [
                  BoxShadow(
                    color: ink.withValues(alpha: 0.10),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.photo_library_outlined,
                    size: 14, color: hover ? white : ink),
                const SizedBox(width: 6),
                Text(
                    p.deviceShots
                        ? 'See the ${p.shotsLabel}'
                        : 'View ${p.shots.length} ${p.shotsLabel}',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: hover ? white : ink)),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

/// Opens a full-screen gallery of a project's screenshots.
Future<void> openGallery(BuildContext context, d.Project project) {
  return showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close gallery',
    barrierColor: ink.withValues(alpha: 0.95),
    transitionDuration: const Duration(milliseconds: 280),
    pageBuilder: (_, _, _) => ProjectGallery(project: project),
    transitionBuilder: (_, a, _, child) {
      final c = CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: c,
        child: ScaleTransition(
            scale: Tween(begin: 0.96, end: 1.0).animate(c), child: child),
      );
    },
  );
}

class ProjectGallery extends StatefulWidget {
  final d.Project project;
  const ProjectGallery({super.key, required this.project});

  @override
  State<ProjectGallery> createState() => _ProjectGalleryState();
}

class _ProjectGalleryState extends State<ProjectGallery> {
  final pages = PageController();
  int current = 0;

  @override
  void dispose() {
    pages.dispose();
    super.dispose();
  }

  void go(int delta) {
    final n = widget.project.shots.length;
    final next = (current + delta).clamp(0, n - 1);
    pages.animateToPage(next,
        duration: const Duration(milliseconds: 350), curve: Curves.easeOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.project;
    final size = MediaQuery.sizeOf(context);
    final wide = size.width >= 700;
    // A caption can point at its own page (e.g. one reader's product page).
    final captionLink =
        current < p.captions.length ? p.captions[current].$3 : null;
    final link = captionLink ?? p.link;

    Widget roundButton(IconData icon, VoidCallback? onTap, String tip) =>
        Tooltip(
          message: tip,
          child: Material(
            color: onTap == null
                ? white.withValues(alpha: 0.08)
                : white.withValues(alpha: 0.16),
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Icon(icon,
                    color: onTap == null
                        ? white.withValues(alpha: 0.3)
                        : white,
                    size: 22),
              ),
            ),
          ),
        );

    return Focus(
      autofocus: true,
      onKeyEvent: (_, e) {
        if (e is! KeyDownEvent) return KeyEventResult.ignored;
        if (e.logicalKey == LogicalKeyboardKey.arrowRight) go(1);
        if (e.logicalKey == LogicalKeyboardKey.arrowLeft) go(-1);
        if (e.logicalKey == LogicalKeyboardKey.escape) Navigator.pop(context);
        return KeyEventResult.handled;
      },
      child: Material(
        type: MaterialType.transparency,
        child: SafeArea(
          child: Column(
            children: [
              // Top bar: title, counter, close
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
                child: Row(children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.title,
                            style: display(wide ? 26 : 20, color: white)),
                        const SizedBox(height: 4),
                        Text('${current + 1} / ${p.shots.length}',
                            style: mono(12,
                                color: white.withValues(alpha: 0.6))),
                      ],
                    ),
                  ),
                  roundButton(
                      Icons.close, () => Navigator.pop(context), 'Close'),
                ]),
              ),
              // Images
              Expanded(
                child: Row(children: [
                  if (wide)
                    Padding(
                      padding: const EdgeInsets.only(left: 16),
                      child: roundButton(Icons.chevron_left,
                          current > 0 ? () => go(-1) : null, 'Previous'),
                    ),
                  Expanded(
                    child: ScrollConfiguration(
                      // Let mouse users drag between screenshots too.
                      behavior: ScrollConfiguration.of(context).copyWith(
                        dragDevices: PointerDeviceKind.values.toSet(),
                      ),
                      child: PageView(
                        controller: pages,
                        onPageChanged: (i) => setState(() => current = i),
                        children: [
                          for (final s in p.shots)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                              child: Center(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(
                                      p.phoneShots ? 18 : 14),
                                  child: Image.asset(s, fit: BoxFit.contain),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (wide)
                    Padding(
                      padding: const EdgeInsets.only(right: 16),
                      child: roundButton(
                          Icons.chevron_right,
                          current < p.shots.length - 1 ? () => go(1) : null,
                          'Next'),
                    ),
                ]),
              ),
              // Explanation for the current image
              if (current < p.captions.length)
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: Container(
                    key: ValueKey(current),
                    constraints: const BoxConstraints(maxWidth: 640),
                    padding: const EdgeInsets.fromLTRB(24, 4, 24, 0),
                    child: Column(children: [
                      Text(p.captions[current].$1,
                          textAlign: TextAlign.center,
                          style: display(wide ? 22 : 18, color: white)),
                      const SizedBox(height: 8),
                      Text(p.captions[current].$2,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: white.withValues(alpha: 0.72),
                              fontSize: wide ? 15 : 13.5,
                              height: 1.55)),
                    ]),
                  ),
                ),
              // Dots + link
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: Column(children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < p.shots.length; i++)
                        GestureDetector(
                          onTap: () => go(i - current),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: i == current ? 22 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: i == current
                                  ? green
                                  : white.withValues(alpha: 0.35),
                              borderRadius: BorderRadius.circular(9),
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (link != null) ...[
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () => openLink(link),
                      style: FilledButton.styleFrom(
                        backgroundColor: white,
                        foregroundColor: ink,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 22, vertical: 16),
                      ),
                      icon: const Icon(Icons.arrow_outward, size: 18),
                      label: Text(link.contains('play.google')
                          ? 'View on Google Play'
                          : link.contains('caenrfid')
                              ? 'See it on CAEN RFID'
                              : link.contains('rugtek')
                                  ? 'See the i1 on Rugtek'
                                  : 'Visit project page'),
                    ),
                  ],
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Background (education + achievements)
// ---------------------------------------------------------------------------

class Background extends StatelessWidget {
  const Background({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final wide = c.maxWidth >= 800;
      final w = wide ? (c.maxWidth - 20) / 2 : c.maxWidth;

      Widget iconBox(IconData icon, Color color) => Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: color == green ? greenDark : color),
          );

      return Wrap(
        spacing: 20,
        runSpacing: 20,
        children: [
          SizedBox(
            width: w,
            child: Reveal(
              child: HoverCard(
                accent: blue,
                padding: const EdgeInsets.all(32),
                child: SizedBox(
                  height: wide ? 210 : null,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      iconBox(Icons.school_outlined, blue),
                      const SizedBox(height: 24),
                      Text('2021 — 2023', style: mono(12)),
                      const SizedBox(height: 8),
                      Text('Master of Computer Applications',
                          style: display(26)),
                      const SizedBox(height: 8),
                      const Text('Kakatiya University, Warangal',
                          style: TextStyle(color: muted, fontSize: 16)),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            width: w,
            child: Reveal(
              delay: const Duration(milliseconds: 120),
              child: HoverCard(
                accent: green,
                padding: const EdgeInsets.all(32),
                child: SizedBox(
                  height: wide ? 210 : null,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      iconBox(Icons.emoji_events_outlined, green),
                      const SizedBox(height: 24),
                      Text('Achievements', style: display(26)),
                      const SizedBox(height: 14),
                      for (final a in d.achievements)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(top: 3, right: 10),
                                child:
                                    Text('✦', style: TextStyle(color: green)),
                              ),
                              Expanded(
                                child: Text(a,
                                    style: const TextStyle(
                                        color: muted, height: 1.5)),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    });
  }
}

// ---------------------------------------------------------------------------
// Contact + footer
// ---------------------------------------------------------------------------

class Contact extends StatelessWidget {
  const Contact({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 900;
    final big = wide ? 76.0 : (width >= 600 ? 56.0 : 40.0);

    return Reveal(
      child: Container(
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: white,
          borderRadius: BorderRadius.circular(36),
          border: Border.all(color: line),
        ),
        child: Stack(
          children: [
            const Positioned.fill(
              child: CustomPaint(
                  painter: DotGridPainter(focus: Alignment(1, 1))),
            ),
            Padding(
              padding: EdgeInsets.all(wide ? 64 : 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Have an app in mind?',
                      style: TextStyle(
                          color: muted,
                          fontSize: 18,
                          fontWeight: FontWeight.w500)),
                  const SizedBox(height: 16),
                  Text('Let\'s build', style: display(big)),
                  GradientText('something great.', style: display(big)),
                  const SizedBox(height: 40),
                  Wrap(
                    spacing: 14,
                    runSpacing: 14,
                    children: [
                      ContactButton(
                        icon: Icons.mail_outline,
                        text: d.email,
                        primary: true,
                        onTap: () => openLink('mailto:${d.email}'),
                      ),
                      ContactButton(
                        icon: Icons.phone_outlined,
                        text: d.phone,
                        onTap: () =>
                            openLink('tel:${d.phone.replaceAll(' ', '')}'),
                      ),
                      ContactButton(
                        brand: Brand.linkedin,
                        text: 'LinkedIn',
                        onTap: () => openLink(d.linkedin),
                      ),
                      ContactButton(
                        brand: Brand.github,
                        text: 'GitHub',
                        onTap: () => openLink(d.github),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ContactButton extends StatefulWidget {
  final IconData? icon;
  final Brand? brand;
  final String text;
  final bool primary;
  final VoidCallback onTap;
  const ContactButton({
    super.key,
    this.icon,
    this.brand,
    required this.text,
    required this.onTap,
    this.primary = false,
  });

  @override
  State<ContactButton> createState() => _ContactButtonState();
}

class _ContactButtonState extends State<ContactButton> {
  bool hover = false;

  @override
  Widget build(BuildContext context) {
    final fg = widget.primary ? white : ink;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => hover = true),
      onExit: (_) => setState(() => hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
          decoration: BoxDecoration(
            color: widget.primary ? (hover ? greenDark : ink) : white,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
                color: widget.primary ? Colors.transparent : (hover ? ink : line),
                width: 1.5),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            widget.brand != null
                ? BrandIcon(widget.brand!, color: fg, size: 18)
                : Icon(widget.icon, color: fg, size: 20),
            const SizedBox(width: 12),
            Flexible(
              child: Text(widget.text,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: fg, fontSize: 16, fontWeight: FontWeight.w600)),
            ),
            AnimatedPadding(
              duration: const Duration(milliseconds: 250),
              padding: EdgeInsets.only(left: hover ? 18 : 12),
              child: Icon(Icons.arrow_forward, color: fg, size: 18),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Round outlined brand-icon button that fills with ink and lifts on hover.
class SocialCircle extends StatefulWidget {
  final Brand brand;
  final String tooltip;
  final VoidCallback onTap;
  const SocialCircle({
    super.key,
    required this.brand,
    required this.tooltip,
    required this.onTap,
  });

  @override
  State<SocialCircle> createState() => _SocialCircleState();
}

class _SocialCircleState extends State<SocialCircle> {
  bool hover = false;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.tooltip,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => hover = true),
        onExit: (_) => setState(() => hover = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            width: 64,
            height: 64,
            transform: Matrix4.translationValues(0, hover ? -3 : 0, 0),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: hover ? ink : white,
              shape: BoxShape.circle,
              border: Border.all(color: hover ? ink : line, width: 1.5),
              boxShadow: [
                if (hover)
                  BoxShadow(
                    color: ink.withValues(alpha: 0.18),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
              ],
            ),
            child: BrandIcon(widget.brand, size: 20, color: hover ? white : ink),
          ),
        ),
      ),
    );
  }
}

class Footer extends StatelessWidget {
  final VoidCallback onTop;
  const Footer({super.key, required this.onTop});

  @override
  Widget build(BuildContext context) {
    return Constrained(
      padding: const EdgeInsets.fromLTRB(20, 80, 20, 32),
      child: Column(
        children: [
          const Divider(color: line, height: 1),
          const SizedBox(height: 28),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 20,
            runSpacing: 16,
            children: [
              const Row(mainAxisSize: MainAxisSize.min, children: [
                FlutterLogo(size: 18),
                SizedBox(width: 10),
                Flexible(
                  child: Text(
                      'Designed & built in Flutter · © 2026 Santhosh Jammikunta',
                      style: TextStyle(color: muted, fontSize: 13)),
                ),
              ]),
              Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton(
                  tooltip: 'LinkedIn',
                  onPressed: () => openLink(d.linkedin),
                  color: ink,
                  icon: const BrandIcon(Brand.linkedin, size: 16, color: ink),
                ),
                IconButton(
                  tooltip: 'GitHub',
                  onPressed: () => openLink(d.github),
                  color: ink,
                  icon: const BrandIcon(Brand.github, size: 18, color: ink),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                onPressed: onTop,
                style: TextButton.styleFrom(foregroundColor: ink),
                icon: const Icon(Icons.arrow_upward, size: 16),
                label: const Text('Back to top'),
              ),
              ]),
            ],
          ),
        ],
      ),
    );
  }
}
