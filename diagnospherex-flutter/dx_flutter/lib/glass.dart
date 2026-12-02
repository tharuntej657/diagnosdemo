import 'dart:async';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'state.dart';
import 'theme.dart';

void tap([int k = 0]) {
  if (k == 0) HapticFeedback.selectionClick();
  if (k == 1) HapticFeedback.lightImpact();
  if (k == 2) HapticFeedback.mediumImpact();
  if (k == 3) HapticFeedback.heavyImpact();
}

Future<void> hOk() async {
  HapticFeedback.mediumImpact();
  await Future.delayed(const Duration(milliseconds: 90));
  HapticFeedback.lightImpact();
}

Color stColor(St s) => s == St.normal ? C.ok : (s == St.watch ? C.am : C.rd);
String stLabel(St s) => s == St.normal ? 'Within range' : (s == St.watch ? 'Borderline' : 'Needs attention');

/// Device tilt drives the moving specular reflection on every glass surface.
class Tilt {
  static final v = ValueNotifier<Offset>(Offset.zero);
  static StreamSubscription? _s;
  static void start() {
    if (_s != null) return;
    try {
      _s = accelerometerEventStream().listen((e) {
        final t = Offset((-e.x / 9.8).clamp(-1.0, 1.0).toDouble(), (e.y / 9.8).clamp(-1.0, 1.0).toDouble());
        v.value = Offset.lerp(v.value, t, .12)!;
      }, onError: (_) {});
    } catch (_) {}
  }
}

class PressScale extends StatefulWidget {
  const PressScale({super.key, required this.child, this.onTap});
  final Widget child;
  final VoidCallback? onTap;
  @override
  State<PressScale> createState() => _PS();
}

class _PS extends State<PressScale> {
  bool p = false;
  @override
  Widget build(BuildContext context) {
    if (widget.onTap == null) return widget.child;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) {
        setState(() => p = true);
        tap(0);
      },
      onTapUp: (_) => setState(() => p = false),
      onTapCancel: () => setState(() => p = false),
      onTap: widget.onTap,
      child: AnimatedScale(
          scale: p ? .96 : 1, duration: const Duration(milliseconds: 160), curve: Curves.easeOutBack, child: widget.child),
    );
  }
}

class _Rim extends CustomPainter {
  _Rim(this.t, this.r, this.d);
  final Offset t;
  final double r;
  final bool d;
  @override
  void paint(Canvas c, Size s) {
    final box = Offset.zero & s;
    final rr = RRect.fromRectAndRadius(box, Radius.circular(r)).deflate(.7);
    final a = atan2(t.dy + .0001, t.dx + .0001);
    c.drawRRect(
        rr,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3
          ..shader = SweepGradient(startAngle: a, endAngle: a + 2 * pi, colors: [
            Colors.white.withOpacity(d ? .55 : .95),
            Colors.white.withOpacity(.1),
            C.cyan.withOpacity(.4),
            Colors.white.withOpacity(.1),
            Colors.white.withOpacity(d ? .55 : .95),
          ]).createShader(box));
    // chromatic dispersion hint on the edge
    c.drawRRect(
        rr.shift(const Offset(.9, .9)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = .9
          ..color = C.violet.withOpacity(.14));
    // refracted caustic glow along the lower inner edge
    c.drawRRect(
        rr.deflate(2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..shader = LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.white.withOpacity(d ? .12 : .55)],
                  stops: const [.55, 1])
              .createShader(box));
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => true;
}

class Glass extends StatelessWidget {
  const Glass(
      {super.key, required this.child, this.radius = 26, this.padding = const EdgeInsets.all(16), this.onTap, this.blur = 24});
  final Widget child;
  final double radius, blur;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final d = isDark(context);
    final br = BorderRadius.circular(radius);
    return PressScale(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
            borderRadius: br, boxShadow: [BoxShadow(color: C.navy.withOpacity(d ? .35 : .09), blurRadius: 30, offset: const Offset(0, 14))]),
        child: ClipRRect(
          borderRadius: br,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
            child: ValueListenableBuilder<Offset>(
              valueListenable: Tilt.v,
              builder: (c, t, _) => CustomPaint(
                foregroundPainter: _Rim(t, radius, d),
                child: Container(
                  padding: padding,
                  decoration: BoxDecoration(
                    borderRadius: br,
                    gradient: LinearGradient(
                      begin: Alignment(-1 + t.dx * .8, -1 + t.dy * .8),
                      end: Alignment(1 + t.dx * .8, 1 + t.dy * .8),
                      colors: d
                          ? [Colors.white.withOpacity(.14), Colors.white.withOpacity(.04)]
                          : [Colors.white.withOpacity(.8), Colors.white.withOpacity(.36)],
                    ),
                  ),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class GBtn extends StatelessWidget {
  const GBtn(this.label, this.onTap, {super.key, this.icon, this.ghost = false, this.expand = false});
  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final bool ghost, expand;
  @override
  Widget build(BuildContext context) {
    final d = isDark(context);
    final fg = ghost ? ink(context) : Colors.white;
    return PressScale(
      onTap: onTap,
      child: Container(
        width: expand ? double.infinity : null,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: ghost
              ? null
              : const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF16408F), C.teal]),
          color: ghost ? Colors.white.withOpacity(d ? .1 : .7) : null,
          border: ghost ? Border.all(color: Colors.white.withOpacity(.8)) : null,
          boxShadow: ghost ? [] : [BoxShadow(color: C.teal.withOpacity(.35), blurRadius: 22, offset: const Offset(0, 10))],
        ),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[Icon(icon, size: 18, color: fg), const SizedBox(width: 8)],
            Flexible(child: Text(label, style: TextStyle(fontWeight: FontWeight.w600, color: fg))),
          ],
        ),
      ),
    );
  }
}

class Pill extends StatelessWidget {
  const Pill(this.text, this.color, {super.key});
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(color: color.withOpacity(.14), borderRadius: BorderRadius.circular(20)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 7, height: 7, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Text(text, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: color)),
        ]),
      );
}

class Avatar extends StatelessWidget {
  const Avatar(this.name, {super.key, this.size = 42});
  final String name;
  final double size;
  @override
  Widget build(BuildContext context) {
    const g = [
      [C.navy, C.teal],
      [C.violet, C.cyan],
      [C.teal, C.cyan],
      [Color(0xFF16408F), C.violet]
    ];
    final p = g[name.isEmpty ? 0 : name.codeUnitAt(0) % g.length];
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: p),
          border: Border.all(color: Colors.white.withOpacity(.8), width: 1.5)),
      child: Text(name.isEmpty ? '?' : name[0].toUpperCase(),
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: size * .38)),
    );
  }
}

/// Animated liquid background shared by every screen.
class Backdrop extends StatefulWidget {
  const Backdrop({super.key, this.child});
  final Widget? child;
  @override
  State<Backdrop> createState() => _BS();
}

class _BS extends State<Backdrop> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(seconds: 20))..repeat();
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = isDark(context);
    final sz = MediaQuery.of(context).size;
    Widget blob(double x, double y, double s, Color col) => Positioned(
        left: x - s / 2,
        top: y - s / 2,
        child: IgnorePointer(
            child: Container(
                width: s,
                height: s,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [col.withOpacity(d ? .28 : .42), col.withOpacity(0)])))));
    return AnimatedBuilder(
      animation: c,
      child: widget.child,
      builder: (_, ch) {
        final t = c.value * 2 * pi;
        return Stack(fit: StackFit.expand, children: [
          DecoratedBox(
              decoration: BoxDecoration(
                  gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: d
                          ? const [Color(0xFF050E24), Color(0xFF0A1B3D), Color(0xFF08142E)]
                          : const [Color(0xFFF8FBFF), Color(0xFFEAF3FF), Color(0xFFF2EEFF)])),
              child: const SizedBox.expand()),
          blob(sz.width * .15 + sin(t) * 50, sz.height * .12 + cos(t) * 40, sz.width, C.cyan),
          blob(sz.width * .9 + cos(t) * 40, sz.height * .45 + sin(t) * 60, sz.width * .9, C.violet),
          blob(sz.width * .3 + sin(t + 2) * 50, sz.height * .95 + cos(t) * 30, sz.width * 1.1, C.teal),
          if (ch != null) ch,
        ]);
      },
    );
  }
}

class LiquidSphere extends StatefulWidget {
  const LiquidSphere({super.key, this.size = 180});
  final double size;
  @override
  State<LiquidSphere> createState() => _LS();
}

class _LS extends State<LiquidSphere> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(seconds: 6))..repeat();
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: c, builder: (_, __) => SizedBox(width: widget.size, height: widget.size, child: CustomPaint(painter: _SP(c.value))));
}

class _SP extends CustomPainter {
  _SP(this.t);
  final double t;
  @override
  void paint(Canvas c, Size s) {
    final r = s.width / 2;
    final box = Offset.zero & s;
    c.drawCircle(
        Offset(r, r),
        r,
        Paint()
          ..shader = RadialGradient(center: const Alignment(-.4, -.5), colors: [
            Colors.white.withOpacity(.9),
            Colors.white.withOpacity(.25)
          ]).createShader(box));
    c.save();
    c.clipPath(Path()..addOval(box));
    for (final k in [0, 1]) {
      final p = Path()..moveTo(0, s.height);
      for (double x = 0; x <= s.width; x += 3) {
        p.lineTo(x, s.height * .52 + sin(x * .045 + t * 2 * pi * (k == 0 ? 1 : -1) + k) * (k == 0 ? 7 : 5));
      }
      p.lineTo(s.width, s.height);
      p.close();
      c.drawPath(
          p,
          Paint()
            ..shader = LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: k == 0 ? [C.cyan, C.navy] : [C.teal.withOpacity(.55), C.violet.withOpacity(.55)])
                .createShader(box));
    }
    c.restore();
    c.drawCircle(
        Offset(r, r),
        r - 1,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = Colors.white.withOpacity(.9));
    c.drawOval(Rect.fromLTWH(s.width * .18, s.height * .08, s.width * .42, s.height * .22),
        Paint()..color = Colors.white.withOpacity(.55));
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => true;
}

class Rise extends StatefulWidget {
  const Rise({super.key, required this.child, this.delay = 0});
  final Widget child;
  final int delay;
  @override
  State<Rise> createState() => _RS();
}

class _RS extends State<Rise> {
  bool on = false;
  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: 40 + widget.delay), () {
      if (mounted) setState(() => on = true);
    });
  }

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
      opacity: on ? 1 : 0,
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOut,
      child: AnimatedSlide(
          offset: on ? Offset.zero : const Offset(0, .08),
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeOutCubic,
          child: widget.child));
}

class Chips extends StatelessWidget {
  const Chips(this.labels, this.index, this.onTap, {super.key});
  final List<String> labels;
  final int index;
  final void Function(int) onTap;
  @override
  Widget build(BuildContext context) => Wrap(spacing: 8, runSpacing: 8, children: [
        for (var k = 0; k < labels.length; k++)
          GestureDetector(
            onTap: () {
              tap(1);
              onTap(k);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  color: k == index ? C.teal.withOpacity(.18) : Colors.white.withOpacity(isDark(context) ? .08 : .6),
                  border: Border.all(color: k == index ? C.teal : Colors.white.withOpacity(.7))),
              child: Text(labels[k],
                  style: TextStyle(fontSize: 13.5, fontWeight: k == index ? FontWeight.w600 : FontWeight.w400, color: ink(context))),
            ),
          ),
      ]);
}

Widget sec(BuildContext c, String s) => Padding(
    padding: const EdgeInsets.only(top: 26, bottom: 12),
    child: Text(s, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: ink(c))));

class PageScroll extends StatelessWidget {
  const PageScroll({super.key, required this.title, required this.desc, required this.children, this.action});
  final String title, desc;
  final List<Widget> children;
  final Widget? action;
  @override
  Widget build(BuildContext c) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 140),
        physics: const BouncingScrollPhysics(),
        children: [
          Rise(
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700, letterSpacing: -.8, color: ink(c))),
              const SizedBox(height: 6),
              Text(desc, style: TextStyle(fontSize: 14.5, height: 1.5, color: muted(c))),
            ])),
            if (action != null) action!,
          ])),
          const SizedBox(height: 22),
          ...children,
        ],
      );
}

class Empty extends StatelessWidget {
  const Empty(this.icon, this.text, this.btn, this.onTap, {super.key});
  final IconData icon;
  final String text, btn;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext c) => Glass(
      padding: const EdgeInsets.all(28),
      child: Column(children: [
        Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(shape: BoxShape.circle, color: C.teal.withOpacity(.12)),
            child: Icon(icon, size: 32, color: C.teal)),
        const SizedBox(height: 16),
        Text(text, textAlign: TextAlign.center, style: TextStyle(fontSize: 15, height: 1.5, color: muted(c))),
        const SizedBox(height: 18),
        GBtn(btn, onTap),
      ]));
}

void info(BuildContext c, String title, String body) => showDialog(
    context: c,
    builder: (_) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('OK'))],
        ));

void toast(BuildContext c, String m) => ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));

const disclaimer =
    'This analysis is for informational purposes only. DiagnoSphereX does not provide medical diagnosis. Always consult a qualified doctor for medical decisions.';
