import 'dart:math';
import 'dart:ui' show FragmentProgram, FragmentShader, ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

import 'liquid.dart';
import 'state.dart';
import 'theme.dart';

// The liquid-glass engine (Glass, GBtn, LiquidToggle, LiquidTabBar, dialogs ...) lives in
// liquid.dart; screens keep importing glass.dart and get everything from here.
export 'liquid.dart';

Color stColor(St s) => s == St.normal ? C.ok : (s == St.watch ? C.am : C.rd);
String stLabel(St s) => s == St.normal
    ? 'Within range'
    : (s == St.watch ? 'Borderline' : 'Needs attention');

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
      shape: StadiumBorder(
        side: BorderSide(color: color.withOpacity(.38), width: 1),
      ),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: color.withOpacity(.6), blurRadius: 6)],
          ),
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    ),
  );
}

class Avatar extends StatelessWidget {
  const Avatar(this.name, {super.key, this.size = 42});
  final String name;
  final double size;
  @override
  Widget build(BuildContext context) {
    const g = [
      [Color(0xFF5EA9B4), Color(0xFF83D6C8)],
      [Color(0xFF887BCA), Color(0xFF9BC8E6)],
      [Color(0xFF4F9F9D), Color(0xFF8BCFC5)],
      [Color(0xFF586C9C), Color(0xFFA595D9)],
    ];
    final p = g[name.isEmpty ? 0 : name.codeUnitAt(0) % g.length];
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: p,
        ),
        border: Border.all(color: Colors.white.withOpacity(.85), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: p.first.withOpacity(.22),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Text(
        name.isEmpty ? '?' : name[0].toUpperCase(),
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: size * .38,
        ),
      ),
    );
  }
}

/// Animated liquid background shared by every screen. Clear glass bends these
/// colors directly, so the background stays visible through every surface.
/// The animated layer and the page content sit in separate repaint boundaries, so the
/// 20s colour drift never forces the UI above it to re-record.
class Backdrop extends StatefulWidget {
  const Backdrop({super.key, this.child});
  final Widget? child;
  @override
  State<Backdrop> createState() => _BS();
}

class _BS extends State<Backdrop> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 20),
  )..repeat();
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = isDark(context);
    final sz = MediaQuery.of(context).size;
    Widget blob(double x, double y, double s, Color col, double a) =>
        Positioned(
          left: x - s / 2,
          top: y - s / 2,
          child: IgnorePointer(
            child: Container(
              width: s,
              height: s,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    col.withOpacity(d ? a * .75 : a),
                    col.withOpacity(0),
                  ],
                ),
              ),
            ),
          ),
        );
    return Stack(
      fit: StackFit.expand,
      children: [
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
        RepaintBoundary(
          child: AnimatedBuilder(
            animation: c,
            builder: (_, __) {
              final t = c.value * 2 * pi;
              return Stack(
                fit: StackFit.expand,
                children: [
                  blob(
                    sz.width * .12 + sin(t) * 32,
                    sz.height * .12 + cos(t) * 28,
                    sz.width * .92,
                    C.cyan,
                    .24,
                  ),
                  blob(
                    sz.width * .91 + cos(t) * 30,
                    sz.height * .38 + sin(t) * 40,
                    sz.width * .86,
                    C.violet,
                    .22,
                  ),
                  blob(
                    sz.width * .30 + sin(t + 2) * 34,
                    sz.height * .94 + cos(t) * 24,
                    sz.width * .98,
                    C.teal,
                    .23,
                  ),
                  blob(
                    sz.width * .76 + cos(t + 1) * 28,
                    sz.height * .72 + sin(t + 3) * 28,
                    sz.width * .62,
                    const Color(0xFFEAA9D2),
                    .10,
                  ),
                ],
              );
            },
          ),
        ),
        if (widget.child != null) RepaintBoundary(child: widget.child!),
      ],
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
  late final AnimationController c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  )..repeat();
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: AnimatedBuilder(
      animation: c,
      builder: (_, __) => SizedBox(
        width: widget.size,
        height: widget.size,
        child: CustomPaint(painter: _SP(c.value)),
      ),
    ),
  );
}

class LiquidIntro extends StatefulWidget {
  const LiquidIntro({super.key});
  @override
  State<LiquidIntro> createState() => _LiquidIntroState();
}

class _LiquidIntroState extends State<LiquidIntro>
    with TickerProviderStateMixin {
  static Future<FragmentProgram>? _program;
  static const _spring = SpringDescription(
    mass: 1,
    stiffness: 360,
    damping: 20,
  );
  static const _stages = [
    'A clearer view is emerging',
    'Light bends around every detail',
    'Meet DiagnoSphereX',
    'Your health story, connected',
    'Understand more. Worry less.',
  ];

  late final AnimationController _story = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 8200),
  )..forward();
  late final AnimationController _motion = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  )..repeat();
  late final AnimationController _pressure = AnimationController.unbounded(
    vsync: this,
    value: 0,
  );
  final ValueNotifier<Offset> _touch = ValueNotifier(const Offset(.5, .5));
  FragmentShader? _shader;
  bool _pointerDown = false;
  int? _pointer;

  static Future<FragmentProgram> _loadProgram() =>
      _program ??= FragmentProgram.fromAsset('shaders/liquid_lens.frag');

  @override
  void initState() {
    super.initState();
    _initializeShader();
  }

  Future<void> _initializeShader() async {
    if (!ImageFilter.isShaderFilterSupported) return;
    try {
      final program = await _loadProgram();
      if (mounted) setState(() => _shader = program.fragmentShader());
    } on Object catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'liquid intro',
          context: ErrorDescription(
            'while loading the interactive lens shader',
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _story.dispose();
    _motion.dispose();
    _pressure.dispose();
    _touch.dispose();
    _shader?.dispose();
    super.dispose();
  }

  void _down(PointerDownEvent event, Offset point) {
    if ((point - const Offset(.5, .5)).distance > .51) return;
    _pointer = event.pointer;
    _pointerDown = true;
    _touch.value = point;
    _pressure.animateWith(
      SpringSimulation(_spring, _pressure.value, 1, _pressure.velocity),
    );
    HapticFeedback.selectionClick();
  }

  void _move(PointerMoveEvent event, Offset point) {
    if (_pointer == event.pointer && _pointerDown) {
      _touch.value = point;
    }
  }

  void _up(PointerEvent event) {
    if (_pointer != event.pointer) return;
    _pointer = null;
    _pointerDown = false;
    _pressure.animateWith(SpringSimulation(_spring, _pressure.value, 0, .8));
  }

  Offset _lensPoint(
    Offset local, {
    required double lensLeft,
    required double lensTop,
    required double lensSize,
    required double scale,
    required double verticalOffset,
  }) {
    final center = lensSize / 2;
    return Offset(
      (((local.dx - lensLeft - center) / scale + center) / lensSize)
          .clamp(0.0, 1.0)
          .toDouble(),
      (((local.dy - lensTop - verticalOffset - center) / scale + center) /
              lensSize)
          .clamp(0.0, 1.0)
          .toDouble(),
    );
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 330,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        const lensSize = 184.0;
        final lensLeft = (width - lensSize) / 2;
        const lensTop = 70.0;
        return AnimatedBuilder(
          animation: Listenable.merge([_story, _motion, _pressure, _touch]),
          builder: (context, _) {
            final progress = Curves.easeInOutCubic.transform(_story.value);
            final pressure = _pressure.value.clamp(0.0, 1.0).toDouble();
            final t = _motion.value * 2 * pi;
            final stage = min(
              (_story.value * _stages.length).floor(),
              4,
            ).toInt();
            final scale = .72 + .28 * Curves.easeOutBack.transform(progress);
            final lensScale = scale + pressure * .035;
            final verticalOffset = 15 * (1 - progress) - sin(t) * 3;
            final shader = _shader;
            if (shader != null) {
              shader
                ..setFloat(2, _touch.value.dx)
                ..setFloat(3, _touch.value.dy)
                ..setFloat(4, pressure)
                ..setFloat(5, t);
            }
            return Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: (event) => _down(
                event,
                _lensPoint(
                  event.localPosition,
                  lensLeft: lensLeft,
                  lensTop: lensTop,
                  lensSize: lensSize,
                  scale: lensScale,
                  verticalOffset: verticalOffset,
                ),
              ),
              onPointerMove: (event) => _move(
                event,
                _lensPoint(
                  event.localPosition,
                  lensLeft: lensLeft,
                  lensTop: lensTop,
                  lensSize: lensSize,
                  scale: lensScale,
                  verticalOffset: verticalOffset,
                ),
              ),
              onPointerUp: _up,
              onPointerCancel: _up,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: Center(
                      child: Text(
                        'HEALTH  ·  INSIGHT  ·  FAMILY',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: ink(context).withOpacity(.14),
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 4,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: lensLeft,
                    top: lensTop,
                    width: lensSize,
                    height: lensSize,
                    child: Transform.translate(
                      offset: Offset(0, verticalOffset),
                      child: Transform.scale(
                        scale: lensScale,
                        child: ClipPath(
                          clipper: _LensClipper(
                            progress: progress,
                            pressure: pressure,
                            touch: _touch.value,
                            time: t,
                          ),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              if (shader != null)
                                BackdropFilter(
                                  filter: ImageFilter.shader(
                                    shader,
                                    filterQuality: FilterQuality.high,
                                  ),
                                  child: const ColoredBox(
                                    color: Colors.transparent,
                                  ),
                                ),
                              CustomPaint(
                                painter: _LensFinishPainter(
                                  time: t,
                                  pressure: pressure,
                                  progress: progress,
                                ),
                              ),
                              Center(
                                child: Opacity(
                                  opacity: Curves.easeOutCubic.transform(
                                    ((progress - .30) / .32)
                                        .clamp(0.0, 1.0)
                                        .toDouble(),
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.health_and_safety_rounded,
                                        size: 62,
                                        color: Colors.white,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'DiagnoSphereX',
                                        style: TextStyle(
                                          color: Colors.white.withOpacity(.92),
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 1.1,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  for (var i = 0; i < 4; i++)
                    _OrbitToken(
                      left: width / 2 + cos(t * .55 + i * pi / 2) * 119 - 21,
                      top: 134 + sin(t * .55 + i * pi / 2) * 112 - 21,
                      icon: const [
                        Icons.monitor_heart_rounded,
                        Icons.family_restroom_rounded,
                        Icons.biotech_rounded,
                        Icons.shield_moon_rounded,
                      ][i],
                      reveal: Curves.easeOutCubic.transform(
                        ((progress - .53 - i * .035) / .24)
                            .clamp(0.0, 1.0)
                            .toDouble(),
                      ),
                      rotation: sin(t + i) * .10,
                    ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 8,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 420),
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, .18),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      ),
                      child: Text(
                        _stages[stage],
                        key: ValueKey(stage),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: muted(context),
                          fontSize: 13,
                          letterSpacing: .35,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    ),
  );
}

class _OrbitToken extends StatelessWidget {
  const _OrbitToken({
    required this.left,
    required this.top,
    required this.icon,
    required this.reveal,
    required this.rotation,
  });
  final double left, top, reveal, rotation;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Positioned(
    left: left,
    top: top,
    child: IgnorePointer(
      child: Opacity(
        opacity: reveal,
        child: Transform.rotate(
          angle: rotation,
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(isDark(context) ? .08 : .26),
              border: Border.all(color: Colors.white.withOpacity(.42)),
              boxShadow: [
                BoxShadow(
                  color: C.cyan.withOpacity(.16 * reveal),
                  blurRadius: 16,
                ),
              ],
            ),
            child: Icon(icon, size: 20, color: ink(context)),
          ),
        ),
      ),
    ),
  );
}

class _LensClipper extends CustomClipper<Path> {
  const _LensClipper({
    required this.progress,
    required this.pressure,
    required this.touch,
    required this.time,
  });
  final double progress, pressure, time;
  final Offset touch;

  @override
  Path getClip(Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius =
        min(size.width, size.height).toDouble() *
        (.43 + .045 * Curves.easeOutCubic.transform(progress));
    final touchDirection = touch - const Offset(.5, .5);
    final touchAngle = atan2(touchDirection.dy, touchDirection.dx);
    final touchDistance = touchDirection.distance.clamp(0.0, 1.0).toDouble();
    final path = Path();
    for (var i = 0; i <= 96; i++) {
      final angle = 2 * pi * i / 96;
      final angularDistance = atan2(
        sin(angle - touchAngle),
        cos(angle - touchAngle),
      ).abs();
      final contact =
          exp(-angularDistance * angularDistance * 5) *
          (.18 + .82 * touchDistance);
      final ripple = sin(angle * 5 - time * 2.4) * .012;
      final deformation = pressure * (.065 * contact - .018);
      final r = radius * (1 + ripple + deformation);
      final point = Offset(
        center.dx + cos(angle) * r,
        center.dy + sin(angle) * r,
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    return path..close();
  }

  @override
  bool shouldReclip(covariant _LensClipper oldClipper) =>
      oldClipper.progress != progress ||
      oldClipper.pressure != pressure ||
      oldClipper.touch != touch ||
      oldClipper.time != time;
}

class _LensFinishPainter extends CustomPainter {
  const _LensFinishPainter({
    required this.time,
    required this.pressure,
    required this.progress,
  });
  final double time, pressure, progress;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final center = rect.center;
    final radius =
        min(size.width, size.height).toDouble() *
        (.43 + .045 * Curves.easeOutCubic.transform(progress));
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..shader = SweepGradient(
          transform: GradientRotation(time * .08),
          colors: [
            Colors.white.withOpacity(.78),
            C.cyan.withOpacity(.48),
            Colors.white.withOpacity(.48),
            C.violet.withOpacity(.34),
            Colors.white.withOpacity(.78),
          ],
        ).createShader(rect),
    );
    canvas.drawCircle(
      center,
      radius * .92,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-.35, -.55),
          colors: [
            Colors.white.withOpacity(.12),
            C.cyan.withOpacity(.025),
            Colors.transparent,
          ],
          stops: const [0, .4, 1],
        ).createShader(rect),
    );
    final highlight = Path()
      ..moveTo(size.width * .20, size.height * .30)
      ..quadraticBezierTo(
        size.width * (.34 + .025 * sin(time)),
        size.height * .17,
        size.width * .54,
        size.height * .22,
      );
    canvas.drawPath(
      highlight,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 3.2
        ..color = Colors.white.withOpacity(.58 + .14 * pressure),
    );
    final inner = Path()
      ..moveTo(size.width * .17, size.height * .36)
      ..quadraticBezierTo(
        size.width * .26,
        size.height * .29,
        size.width * .38,
        size.height * .29,
      );
    canvas.drawPath(
      inner,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 1
        ..color = C.cyan.withOpacity(.36 * progress),
    );
  }

  @override
  bool shouldRepaint(covariant _LensFinishPainter oldDelegate) =>
      oldDelegate.time != time ||
      oldDelegate.pressure != pressure ||
      oldDelegate.progress != progress;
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
        ..shader = RadialGradient(
          center: const Alignment(-.38, -.48),
          radius: .92,
          colors: [
            Colors.white.withOpacity(.34),
            C.cyan.withOpacity(.16),
            C.violet.withOpacity(.11),
            const Color(0xFF34445A).withOpacity(.16),
          ],
          stops: const [0, .18, .58, 1],
        ).createShader(box),
    );
    c.save();
    c.clipPath(Path()..addOval(box));
    for (final k in [0, 1]) {
      final p = Path()..moveTo(0, s.height);
      for (double x = 0; x <= s.width; x += 3) {
        p.lineTo(
          x,
          s.height * .52 +
              sin(x * .045 + t * 2 * pi * (k == 0 ? 1 : -1) + k) *
                  (k == 0 ? 7 : 5),
        );
      }
      p.lineTo(s.width, s.height);
      p.close();
      c.drawPath(
        p,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: k == 0
                ? [C.cyan.withOpacity(.18), C.navy.withOpacity(.08)]
                : [C.teal.withOpacity(.10), C.violet.withOpacity(.12)],
          ).createShader(box),
      );
    }
    final glintX = s.width * (.3 + .32 * (.5 + .5 * sin(t * 2 * pi)));
    c.save();
    c.translate(glintX, s.height * .25);
    c.rotate(-.30);
    c.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: s.width * .35,
        height: s.height * .09,
      ),
      Paint()..color = Colors.white.withOpacity(.42),
    );
    c.restore();
    c.restore();
    c.drawCircle(
      Offset(r, r),
      r - 1,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..shader = SweepGradient(
          transform: GradientRotation(t * 2 * pi),
          colors: [
            Colors.white.withOpacity(.82),
            C.cyan.withOpacity(.58),
            Colors.white.withOpacity(.22),
            C.violet.withOpacity(.52),
            Colors.white.withOpacity(.82),
          ],
          stops: const [0, .26, .5, .76, 1],
        ).createShader(box),
    );
    c.drawCircle(
      Offset(r, r),
      r - 5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = .7
        ..color = Colors.white.withOpacity(.20),
    );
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
  Widget build(BuildContext context) => AnimatedSlide(
    offset: on ? Offset.zero : const Offset(0, .10),
    duration: const Duration(milliseconds: 800),
    curve: Curves.easeOutCubic,
    child: AnimatedOpacity(
      opacity: on ? 1 : 0,
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
      child: widget.child,
    ),
  );
}

/// Option pills: clear glass at rest, tinted liquid glass when selected.
class Chips extends StatelessWidget {
  const Chips(this.labels, this.index, this.onTap, {super.key});
  final List<String> labels;
  final int index;
  final void Function(int) onTap;
  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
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
              gradient: on
                  ? LinearGradient(
                      colors: [
                        C.teal.withOpacity(.12),
                        C.cyan.withOpacity(.07),
                      ],
                    )
                  : null,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Text(
                labels[k],
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                  color: on ? LG.accent(isDark(c)) : ink(c),
                ),
              ),
            );
          },
        ),
    ],
  );
}

Widget sec(BuildContext c, String s) => Padding(
  padding: const EdgeInsets.only(top: 26, bottom: 12),
  child: Text(
    s,
    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: ink(c)),
  ),
);

class PageScroll extends StatelessWidget {
  const PageScroll({
    super.key,
    required this.title,
    required this.desc,
    required this.children,
    this.action,
  });
  final String title, desc;
  final List<Widget> children;
  final Widget? action;
  @override
  Widget build(BuildContext c) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 6, 20, 140),
    physics: const BouncingScrollPhysics(),
    children: [
      Rise(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -.8,
                      color: ink(c),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    desc,
                    style: TextStyle(
                      fontSize: 14.5,
                      height: 1.5,
                      color: muted(c),
                    ),
                  ),
                ],
              ),
            ),
            if (action != null) action!,
          ],
        ),
      ),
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
    child: Column(
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: ShapeDecoration(
            shape: CircleBorder(
              side: BorderSide(color: C.teal.withOpacity(.35)),
            ),
            gradient: RadialGradient(
              center: const Alignment(-.3, -.4),
              colors: [C.teal.withOpacity(.28), C.teal.withOpacity(.08)],
            ),
          ),
          child: Icon(icon, size: 32, color: C.teal),
        ),
        const SizedBox(height: 16),
        Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 15, height: 1.5, color: muted(c)),
        ),
        const SizedBox(height: 18),
        GBtn(btn, onTap),
      ],
    ),
  );
}

void info(BuildContext c, String title, String body) => showGlassDialog(
  c,
  title: title,
  body: body,
  actions: const [GDialogAction('OK', primary: true)],
);

void toast(BuildContext c, String m) {
  final sm = ScaffoldMessenger.of(c);
  sm.hideCurrentSnackBar();
  sm.showSnackBar(
    SnackBar(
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
        child: Row(
          children: [
            const Icon(Icons.auto_awesome_rounded, size: 18, color: C.teal),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                m,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: ink(c),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

const disclaimer =
    'This analysis is for informational purposes only. DiagnoSphereX does not provide medical diagnosis. Always consult a qualified doctor for medical decisions.';
