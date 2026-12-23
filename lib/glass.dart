import 'dart:math';
import 'package:flutter/material.dart';
import 'liquid.dart';
import 'state.dart';
import 'theme.dart';

// The liquid-glass engine (Glass, GBtn, LiquidToggle, LiquidTabBar, dialogs ...) lives in
// liquid.dart; screens keep importing glass.dart and get everything from here.
export 'liquid.dart';

Color stColor(St s) => s == St.normal ? C.ok : (s == St.watch ? C.am : C.rd);
String stLabel(St s) => s == St.normal ? 'Within range' : (s == St.watch ? 'Borderline' : 'Needs attention');

/// Status pill: tinted glass capsule with a hairline rim.
class Pill extends StatelessWidget {
  const Pill(this.text, this.color, {super.key});
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        decoration: ShapeDecoration(
          color: color.withOpacity(.15),
          shape: StadiumBorder(side: BorderSide(color: color.withOpacity(.38), width: 1)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle, boxShadow: [BoxShadow(color: color.withOpacity(.6), blurRadius: 6)])),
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
          border: Border.all(color: Colors.white.withOpacity(.85), width: 1.5),
          boxShadow: [BoxShadow(color: p.first.withOpacity(.35), blurRadius: 10, offset: const Offset(0, 4))]),
      child: Text(name.isEmpty ? '?' : name[0].toUpperCase(),
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: size * .38)),
    );
  }
}

/// Animated liquid background shared by every screen. Glass needs colour behind it to
/// refract and saturate, so the blobs are a little richer than before.
/// The animated layer and the page content sit in separate repaint boundaries, so the
/// 20s colour drift never forces the UI above it to re-record.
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
    Widget blob(double x, double y, double s, Color col, double a) => Positioned(
        left: x - s / 2,
        top: y - s / 2,
        child: IgnorePointer(
            child: Container(
                width: s,
                height: s,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [col.withOpacity(d ? a * .75 : a), col.withOpacity(0)])))));
    return Stack(fit: StackFit.expand, children: [
      DecoratedBox(
          decoration: BoxDecoration(
              gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: d
                          ? const [Color(0xFF18232F), Color(0xFF202D3B), Color(0xFF293847)]
                          : const [Color(0xFFF5F7FA), Color(0xFFEDF2F7), Color(0xFFF0EDFA)])),
          child: const SizedBox.expand()),
      RepaintBoundary(
        child: AnimatedBuilder(
          animation: c,
          builder: (_, __) {
            final t = c.value * 2 * pi;
            return Stack(fit: StackFit.expand, children: [
              blob(sz.width * .12 + sin(t) * 24, sz.height * .12 + cos(t) * 20, sz.width * 1.05, d ? C.cyan : const Color(0xFFE7F0FA), .12),
              blob(sz.width * .91 + cos(t) * 24, sz.height * .38 + sin(t) * 28, sz.width * .92, d ? C.violet : const Color(0xFFF0EDFA), .10),
              blob(sz.width * .30 + sin(t + 2) * 26, sz.height * .94 + cos(t) * 18, sz.width * 1.08, d ? C.teal : const Color(0xFFE8F5F0), .12),
              blob(sz.width * .76 + cos(t + 1) * 20, sz.height * .72 + sin(t + 3) * 22, sz.width * .68, C.violet, .035),
            ]);
          },
        ),
      ),
      if (widget.child != null) RepaintBoundary(child: widget.child!),
    ]);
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
  Widget build(BuildContext context) => RepaintBoundary(
      child: AnimatedBuilder(
          animation: c, builder: (_, __) => SizedBox(width: widget.size, height: widget.size, child: CustomPaint(painter: _SP(c.value)))));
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

  // Slide only: fading would sandbox the glass children and drop their backdrop blur.
  @override
  Widget build(BuildContext context) => AnimatedSlide(
      offset: on ? Offset.zero : const Offset(0, .10),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutCubic,
      child: widget.child);
}

/// Option pills: clear glass at rest, tinted liquid glass when selected.
class Chips extends StatelessWidget {
  const Chips(this.labels, this.index, this.onTap, {super.key});
  final List<String> labels;
  final int index;
  final void Function(int) onTap;
  @override
  Widget build(BuildContext context) => Wrap(spacing: 8, runSpacing: 8, children: [
        for (var k = 0; k < labels.length; k++)
          Squish(
            onTap: () {
              tap(1);
              onTap(k);
            },
            grow: .05,
            builder: (c, ctl) {
              final on = k == index;
              return LiquidPane(
                radius: 20,
                blur: 0,
                shadow: false,
                press: ctl,
                rim: on ? 1 : .7,
                gradient: on ? LinearGradient(colors: [C.teal.withOpacity(.36), C.cyan.withOpacity(.20)]) : null,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Text(labels[k],
                    style: TextStyle(fontSize: 13.5, fontWeight: on ? FontWeight.w700 : FontWeight.w500, color: on ? LG.accent(isDark(c)) : ink(c))),
              );
            },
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
            decoration: ShapeDecoration(
              shape: CircleBorder(side: BorderSide(color: C.teal.withOpacity(.35))),
              gradient: RadialGradient(center: const Alignment(-.3, -.4), colors: [C.teal.withOpacity(.28), C.teal.withOpacity(.08)]),
            ),
            child: Icon(icon, size: 32, color: C.teal)),
        const SizedBox(height: 16),
        Text(text, textAlign: TextAlign.center, style: TextStyle(fontSize: 15, height: 1.5, color: muted(c))),
        const SizedBox(height: 18),
        GBtn(btn, onTap),
      ]));
}

void info(BuildContext c, String title, String body) =>
    showGlassDialog(c, title: title, body: body, actions: const [GDialogAction('OK', primary: true)]);

void toast(BuildContext c, String m) {
  final sm = ScaffoldMessenger.of(c);
  sm.hideCurrentSnackBar();
  sm.showSnackBar(SnackBar(
    behavior: SnackBarBehavior.floating,
    backgroundColor: Colors.transparent,
    elevation: 0,
    padding: EdgeInsets.zero,
    margin: const EdgeInsets.fromLTRB(16, 0, 16, 100),
    duration: const Duration(milliseconds: 2600),
    content: Glass(
      strong: true,
      radius: 22,
      blur: 24,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(children: [
        const Icon(Icons.auto_awesome_rounded, size: 18, color: C.teal),
        const SizedBox(width: 12),
        Expanded(child: Text(m, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: ink(c)))),
      ]),
    ),
  ));
}

const disclaimer =
    'This analysis is for informational purposes only. DiagnoSphereX does not provide medical diagnosis. Always consult a qualified doctor for medical decisions.';
