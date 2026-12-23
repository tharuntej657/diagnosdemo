// Liquid Glass engine for DiagnoSphereX.
//
// A Flutter port of the visual recipe used by the Convx app (Compose):
//  * zero-blur backdrop refraction and subtle RGB separation (Impeller shader)
//  * mostly transparent surfaces that preserve the scene beneath them
//  * continuous (superellipse) corners, like Convx's ContinuousRoundedRectangle
//  * specular edge highlight lit from ~45deg, plus a dark hairline rim
//  * soft inner lens glow along the edge
//  * springy press / drag physics ("puck" that grows under the finger)
//  * pointer-following interactive highlight
//
// The hardware tilt sensor still moves the light angle, as in the original app.

import 'dart:async';
import 'dart:math';
import 'dart:ui' show FragmentProgram, FragmentShader, ImageFilter, ColorFilter, MaskFilter, BlurStyle, PathOperation;
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:sensors_plus/sensors_plus.dart';

import 'state.dart';
import 'theme.dart';

// ───────────────────────── haptics ─────────────────────────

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

// ───────────────────────── tilt (light angle) ─────────────────────────

/// Device tilt drives the moving specular reflection on every glass surface.
class Tilt {
  static final v = ValueNotifier<Offset>(Offset.zero);
  static StreamSubscription? _s;
  static void start() {
    if (_s != null) return;
    try {
      _s = accelerometerEventStream().listen((e) {
        final t = Offset(
          (-e.x / 9.8).clamp(-1.0, 1.0).toDouble(),
          (e.y / 9.8).clamp(-1.0, 1.0).toDouble(),
        );
        final n = Offset.lerp(v.value, t, .12)!;
        // Quantise: avoids repainting every glass surface for imperceptible changes.
        if ((n - v.value).distance > .015) v.value = n;
      }, onError: (_) {});
    } catch (_) {}
  }
}

// ───────────────────────── design tokens (port of GlassTintTokens) ─────────────────────────

class LG {
  /// A neutral white tint whose opacity is adjusted for each theme.
  static Color base() => Colors.white;
  static double baseOpacity(bool d) => d ? .10 : .38;
  static Color puck(bool d) => d ? const Color(0xFF2E2E2E) : const Color(0xFFD1D1D1);
  static Color shadow(bool d) => d ? const Color(0x59000000) : const Color(0x1F000000);
  static double saturation(bool d) => d ? 1.08 : 1.04;
  static Color accent(bool d) => d ? const Color(0xFF65D5C4) : const Color(0xFF0B7770);
  static Color trackOff(bool d) => d ? const Color(0xFF787880).withOpacity(.36) : const Color(0xFF787878).withOpacity(.20);

  /// Glass intensity (0..1 slider) -> opacity multiplier 0.6 .. 1.4
  static double k() => .6 + .8 * app.glass;
}

Future<FragmentShader>? _clearLensShader;

Future<FragmentShader> _loadClearLensShader() {
  return _clearLensShader ??= _createClearLensShader();
}

Future<FragmentShader> _createClearLensShader() async {
  try {
    final program = await FragmentProgram.fromAsset('shaders/clear_lens.frag');
    final shader = program.fragmentShader();
    return shader;
  } on Object catch (error, stackTrace) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        library: 'liquid glass',
        context: ErrorDescription(
          'while loading the clear lens refraction shader',
        ),
      ),
    );
    rethrow;
  }
}

Future<FragmentProgram>? _clearLensProgram;

Future<FragmentProgram> _loadClearLensProgram() =>
    _clearLensProgram ??= _createClearLensProgram();

Future<FragmentProgram> _createClearLensProgram() async {
  try {
    return await FragmentProgram.fromAsset('shaders/clear_lens.frag');
  } on Object catch (error, stackTrace) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        library: 'liquid glass',
        context: ErrorDescription('while loading the clear-lens refraction shader'),
      ),
    );
    rethrow;
  }
}

// ───────────────────────── press physics ─────────────────────────

const _spring = SpringDescription(mass: 1, stiffness: 420, damping: 22);
const _springSlow = SpringDescription(mass: 1, stiffness: 300, damping: 24);

/// A spring-driven 0..1 press progress plus the pointer position (for the
/// interactive highlight). Overshoots slightly on release, like Convx's DampedDragAnimation.
class PressCtl {
  PressCtl(TickerProvider vsync)
    : c = AnimationController.unbounded(vsync: vsync, value: 0);
  final AnimationController c;
  final ValueNotifier<Offset> pos = ValueNotifier(Offset.zero);
  bool isDown = false;
  Offset _start = Offset.zero;

  double get p => c.value;
  void _go(double to) =>
      c.animateWith(SpringSimulation(_spring, c.value, to, c.velocity));

  void down(Offset at) {
    isDown = true;
    _start = at;
    pos.value = at;
    _go(1);
  }

  void move(Offset at) {
    pos.value = at;
    if (isDown && (at - _start).distance > 24) up();
  }

  void up() {
    if (!isDown) return;
    isDown = false;
    _go(0);
  }

  void dispose() {
    c.dispose();
    pos.dispose();
  }
}

/// Wraps a surface with spring "inflate on press" feedback and tap handling.
class Squish extends StatefulWidget {
  const Squish({
    super.key,
    required this.builder,
    this.onTap,
    this.grow = .05,
    this.haptic = true,
  });
  final Widget Function(BuildContext, PressCtl) builder;
  final VoidCallback? onTap;
  final double grow;
  final bool haptic;
  @override
  State<Squish> createState() => _SquishState();
}

class _SquishState extends State<Squish> with SingleTickerProviderStateMixin {
  late final PressCtl ctl = PressCtl(this);
  @override
  void dispose() {
    ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pane = widget.builder(context, ctl);
    if (widget.onTap == null) return pane;
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (e) {
        ctl.down(e.localPosition);
        if (widget.haptic) tap(0);
      },
      onPointerMove: (e) => ctl.move(e.localPosition),
      onPointerUp: (_) => ctl.up(),
      onPointerCancel: (_) => ctl.up(),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedBuilder(
          animation: ctl.c,
          child: pane,
          builder: (_, ch) =>
              Transform.scale(scale: 1 + widget.grow * ctl.c.value, child: ch),
        ),
      ),
    );
  }
}

// ───────────────────────── painters ─────────────────────────

/// Specular rim: dark hairline + edge highlight lit at an angle that follows device tilt,
/// with a crisp spectral bevel instead of a blurred highlight.
class _RimPainter extends CustomPainter {
  _RimPainter(this.shape, this.dark, this.strength, this.fancy, this.tilt)
    : super(repaint: Tilt.v);
  final ShapeBorder shape;
  final bool dark, fancy, tilt;
  final double strength;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final s = (strength * LG.k()).clamp(0.0, 1.0);
    // Fine dark bevel provides a crisp boundary without obscuring the backdrop.
    canvas.drawPath(
      shape.getOuterPath(rect.deflate(.6)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = Colors.black.withOpacity((dark ? .30 : .09) * s),
    );
    if (!fancy) return;
    final t = tilt ? Tilt.v.value : Offset.zero;
    final ang = pi / 4 + (t.dx - t.dy).clamp(-1.0, 1.0) * .35;
    // Cool and warm edge highlights mimic subtle chromatic dispersion.
    canvas.drawPath(
      shape.getOuterPath(rect.deflate(2.2)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..shader = SweepGradient(
          transform: GradientRotation(ang),
          colors: [
            C.cyan.withOpacity((dark ? .54 : .30) * s),
            Colors.white.withOpacity((dark ? .78 : .90) * s),
            C.violet.withOpacity((dark ? .44 : .22) * s),
            Colors.white.withOpacity((dark ? .16 : .32) * s),
            C.cyan.withOpacity((dark ? .54 : .30) * s),
          ],
          stops: const [0, .28, .52, .78, 1],
        ).createShader(rect),
    );
    canvas.drawPath(
      shape.getOuterPath(rect.deflate(1.4)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = .8
        ..color = Colors.white.withOpacity((dark ? .52 : .66) * s),
    );
  }

  @override
  bool shouldRepaint(covariant _RimPainter o) =>
      o.dark != dark ||
      o.strength != strength ||
      o.fancy != fancy ||
      o.tilt != tilt ||
      o.shape != shape;
}

/// A clear directional highlight adds a polished surface catchlight.
class _SheenPainter extends CustomPainter {
  const _SheenPainter(this.shape, this.dark, this.intensity);
  final ShapeBorder shape;
  final bool dark;
  final double intensity;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    canvas.drawPath(
      shape.getOuterPath(rect),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity((dark ? .09 : .18) * intensity),
            Colors.white.withOpacity((dark ? .025 : .05) * intensity),
            Colors.white.withOpacity(0),
          ],
          stops: const [0, .28, 1],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant _SheenPainter old) =>
      old.shape != shape || old.dark != dark || old.intensity != intensity;
}

/// A broad, soft reflection makes the frosted surface read as curved glass.
class _SheenPainter extends CustomPainter {
  const _SheenPainter(this.shape, this.dark);
  final ShapeBorder shape;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    canvas.drawPath(
      shape.getOuterPath(rect),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(dark ? .13 : .24),
            Colors.white.withOpacity(dark ? .045 : .09),
            Colors.white.withOpacity(0),
          ],
          stops: const [0, .28, 1],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant _SheenPainter old) => old.shape != shape || old.dark != dark;
}

/// Pointer-following highlight (Convx InteractiveHighlight).
class _GlowPainter extends CustomPainter {
  _GlowPainter(this.ctl, this.shape, this.dark)
    : super(repaint: Listenable.merge([ctl.c, ctl.pos]));
  final PressCtl ctl;
  final ShapeBorder shape;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final p = ctl.c.value.clamp(0.0, 1.0);
    if (p < .01 || size.isEmpty) return;
    final r = max(size.width, size.height) * .75 + 30;
    final at = ctl.pos.value;
    canvas.save();
    canvas.clipPath(shape.getOuterPath(Offset.zero & size));
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withOpacity((dark ? .22 : .55) * p),
            Colors.white.withOpacity(0),
          ],
        ).createShader(Rect.fromCircle(center: at, radius: r)),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _GlowPainter o) =>
      o.ctl != ctl || o.dark != dark || o.shape != shape;
}

/// Shadow drawn only *outside* the glass, so it never dirties the translucent interior.
class _ShadowPainter extends CustomPainter {
  _ShadowPainter(this.shape, this.color, this.dy);
  final ShapeBorder shape;
  final Color color;
  final double dy;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final path = shape.getOuterPath(Offset.zero & size);
    final big = Path()..addRect((Offset.zero & size).inflate(dy.abs() + 8));
    canvas.save();
    canvas.clipPath(Path.combine(PathOperation.difference, big, path));
    canvas.drawPath(path.shift(Offset(0, dy)), Paint()..color = color);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ShadowPainter o) =>
      o.color != color || o.dy != dy || o.shape != shape;
}

// ───────────────────────── the glass pane ─────────────────────────

/// Clear refractive glass. [blur] is retained for call-site compatibility; glass is unblurred.
class LiquidPane extends StatelessWidget {
  const LiquidPane({
    super.key,
    required this.child,
    this.radius = 26,
    this.padding = EdgeInsets.zero,
    this.blur = 20,
    this.gradient,
    this.fill,
    this.strong = false,
    this.press,
    this.rim = 1,
    this.shadow = true,
    this.shadowColor,
  });
  final Widget child;
  final double radius, blur, rim;
  final EdgeInsets padding;
  final Gradient? gradient;
  final Color? fill;
  final bool strong, shadow;
  final PressCtl? press;
  final Color? shadowColor;

  @override
  Widget build(BuildContext context) {
    final d = isDark(context);
    final liquid = app.liquid;
    final shape = RoundedSuperellipseBorder(
      borderRadius: BorderRadius.circular(radius),
    );
    final k = LG.k();
    final base = LG.base();
    final a = ((strong ? (d ? .30 : .62) : LG.baseOpacity(d)) * k).clamp(0.0, 1.0);

    Decoration deco;
    if (!liquid) {
      // Unsupported engines retain the clear treatment and crisp glass rim.
      deco = ShapeDecoration(
        shape: shape,
        gradient: gradient,
        color: gradient == null
            ? (surfaceFill == null
                  ? fallbackFill
                  : surfaceFill.withOpacity(
                      surfaceFill.opacity.clamp(0.0, .15).toDouble(),
                    ))
            : null,
      );
    } else if (gradient != null) {
      deco = ShapeDecoration(shape: shape, gradient: gradient);
    } else if (surfaceFill != null) {
      deco = ShapeDecoration(
        shape: shape,
        color: surfaceFill.withOpacity(
          surfaceFill.opacity.clamp(0.0, .14).toDouble(),
        ),
      );
    } else {
      deco = ShapeDecoration(
        shape: shape,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [base.withOpacity(a), base.withOpacity(a * .55)],
        ),
      );
    }

    final surface = DecoratedBox(
      decoration: deco,
      child: const SizedBox.expand(),
    );
    final core = ClipPath(
      clipper: ShapeBorderClipper(shape: shape),
      child: Stack(fit: StackFit.passthrough, children: [
        Positioned.fill(
            child: (liquid && blur > 0)
                ? _ClearLensBackdrop(
                    fallback: LG.filter(d, blur * (.7 + .3 * k)),
                    child: surface,
                  )
                : surface),
        if (liquid)
          Positioned.fill(
              child: IgnorePointer(
                  child: CustomPaint(painter: _SheenPainter(shape, d)))),
        if (press != null) Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _GlowPainter(press!, shape, d)))),
        Padding(padding: padding, child: child),
        Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _RimPainter(
                    shape,
                    d,
                    rim * k,
                    liquid,
                    app.tiltLight,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    if (!shadow) return core;
    return CustomPaint(
      painter: _ShadowPainter(shape, shadowColor ?? LG.shadow(d), d ? 3 : 2),
      child: core,
    );
  }
}

class _ClearLensBackdrop extends StatelessWidget {
  const _ClearLensBackdrop({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<FragmentShader>(
      future: _loadClearLensShader(),
      builder: (context, snapshot) {
        final shader = snapshot.data;
        if (shader == null) return child;
        return BackdropFilter(
          filter: ImageFilter.shader(
            shader,
            filterQuality: FilterQuality.medium,
          ),
          child: child,
        );
      },
    );
  }
}

class _ClearLensBackdrop extends StatefulWidget {
  const _ClearLensBackdrop({required this.child, required this.fallback});
  final Widget child;
  final ImageFilter fallback;

  @override
  State<_ClearLensBackdrop> createState() => _ClearLensBackdropState();
}

class _ClearLensBackdropState extends State<_ClearLensBackdrop> {
  FragmentShader? _shader;
  late final Future<FragmentShader> _shaderFuture = _loadShader();

  Future<FragmentShader> _loadShader() async {
    final program = await _loadClearLensProgram();
    late final FragmentShader shader;
    try {
      shader = program.fragmentShader();
    } on Object catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'liquid glass',
          context: ErrorDescription('while creating the clear-lens fragment shader'),
        ),
      );
      rethrow;
    }
    if (mounted) {
      _shader = shader;
    } else {
      shader.dispose();
    }
    return shader;
  }

  @override
  void dispose() {
    _shader?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!ImageFilter.isShaderFilterSupported) {
      return BackdropFilter(filter: widget.fallback, child: widget.child);
    }
    return FutureBuilder<FragmentShader>(
      future: _shaderFuture,
      builder: (context, snapshot) {
        final shader = snapshot.data;
        if (shader == null) {
          return BackdropFilter(filter: widget.fallback, child: widget.child);
        }
        return BackdropFilter(
          filter: ImageFilter.shader(shader, filterQuality: FilterQuality.medium),
          child: widget.child,
        );
      },
    );
  }
}

/// Standard card surface.
class Glass extends StatelessWidget {
  const Glass({
    super.key,
    required this.child,
    this.radius = 26,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.blur = 20,
    this.strong = false,
    this.gradient,
  });
  final Widget child;
  final double radius, blur;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final bool strong;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    if (onTap == null) {
      return LiquidPane(
        radius: radius,
        blur: blur,
        padding: padding,
        strong: strong,
        gradient: gradient,
        child: child,
      );
    }
    return Squish(
      onTap: onTap,
      grow: .012,
      builder: (c, ctl) => LiquidPane(
        radius: radius,
        blur: blur,
        padding: padding,
        strong: strong,
        gradient: gradient,
        press: ctl,
        child: child,
      ),
    );
  }
}

// ───────────────────────── buttons ─────────────────────────

/// Glass button. Primary = tinted liquid glass, [ghost] = clear glass.
class GBtn extends StatelessWidget {
  const GBtn(
    this.label,
    this.onTap, {
    super.key,
    this.icon,
    this.ghost = false,
    this.expand = false,
    this.small = false,
    this.danger = false,
  });
  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final bool ghost, expand, small, danger;

  @override
  Widget build(BuildContext context) {
    final h = small ? 38.0 : 50.0;
    final dark = isDark(context);
    final grad = ghost
        ? null
        : LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white.withOpacity(dark ? .13 : .18),
              C.cyan.withOpacity(dark ? .07 : .10),
            ],
          );
    final fg = ghost || !dark
        ? (danger ? C.rd : ink(context))
        : const Color(0xFFF3F8FC);
    return Squish(
      onTap: onTap,
      grow: small ? .06 : .045,
      builder: (c, ctl) => LiquidPane(
        radius: h / 2 - 1,
        blur: 14,
        gradient: grad,
        press: ctl,
        rim: ghost ? 1 : .85,
        shadow: !small,
        shadowColor: ghost
            ? null
            : (dark ? Colors.white.withOpacity(.06) : C.teal.withOpacity(.12)),
        padding: EdgeInsets.symmetric(horizontal: small ? 16 : 22),
        child: SizedBox(
          height: h,
          width: expand ? double.infinity : null,
          child: Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: small ? 16 : 18, color: fg),
                SizedBox(width: small ? 6 : 8),
              ],
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: small ? 13 : 14.5,
                    color: fg,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Round glass icon button (back buttons, header actions).
class GCircleBtn extends StatelessWidget {
  const GCircleBtn(
    this.icon,
    this.onTap, {
    super.key,
    this.size = 44,
    this.child,
  });
  final IconData icon;
  final VoidCallback onTap;
  final double size;
  final Widget? child;
  @override
  Widget build(BuildContext context) => Squish(
    onTap: onTap,
    grow: .08,
    builder: (c, ctl) => LiquidPane(
      radius: size / 2 - 1,
      blur: 14,
      press: ctl,
      child: SizedBox(
        width: size,
        height: size,
        child: Center(
          child: child ?? Icon(icon, size: size * .46, color: ink(context)),
        ),
      ),
    ),
  );
}

// ───────────────────────── glass thumb (toggle / slider / range marker) ─────────────────────────

/// Capsule thumb stays clear at rest and brightens slightly while pressed.
class GlassThumb extends StatelessWidget {
  const GlassThumb({
    super.key,
    required this.w,
    required this.h,
    required this.p,
    this.dot,
  });
  final double w, h, p;
  final Color? dot;
  @override
  Widget build(BuildContext context) {
    final q = p.clamp(0.0, 1.0);
    final d = isDark(context);
    return Container(
      width: w,
      height: h,
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        shape: StadiumBorder(
          side: BorderSide(
            color: Colors.white.withOpacity(.35 + .5 * q),
            width: 1,
          ),
        ),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withOpacity(.20 - .07 * q),
            (d ? const Color(0xFFDCE6F5) : Colors.white).withOpacity(
              .14 - .06 * q,
            ),
          ],
        ),
        shadows: [
          BoxShadow(
            color: Colors.black.withOpacity(.12),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: dot == null
          ? null
          : Container(
              width: h * .34,
              height: h * .34,
              decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
            ),
    );
  }
}

// ───────────────────────── toggle ─────────────────────────

class LiquidToggle extends StatefulWidget {
  const LiquidToggle({super.key, required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool> onChanged;
  @override
  State<LiquidToggle> createState() => _LiquidToggleState();
}

class _LiquidToggleState extends State<LiquidToggle>
    with TickerProviderStateMixin {
  late final PressCtl ctl = PressCtl(this);
  late final AnimationController pos = AnimationController.unbounded(
    vsync: this,
    value: widget.value ? 1 : 0,
  );
  static const _travel = 20.0;

  void _to(double v) => pos.animateWith(
    SpringSimulation(_springSlow, pos.value, v, pos.velocity),
  );

  @override
  void didUpdateWidget(covariant LiquidToggle old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value && !ctl.isDown) _to(widget.value ? 1 : 0);
  }

  @override
  void dispose() {
    ctl.dispose();
    pos.dispose();
    super.dispose();
  }

  void _commit(bool v) {
    _to(v ? 1 : 0);
    if (v != widget.value) {
      tap(1);
      widget.onChanged(v);
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = isDark(context);
    final off = LG.trackOff(d);
    final on = C.teal;
    return Semantics(
      toggled: widget.value,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (e) => ctl.down(e.localPosition),
        onTapCancel: () => ctl.up(),
        onTapUp: (_) {
          ctl.up();
          _commit(!widget.value);
        },
        onHorizontalDragStart: (e) => ctl.down(e.localPosition),
        onHorizontalDragUpdate: (e) =>
            pos.value = (pos.value + e.delta.dx / _travel).clamp(-.1, 1.1),
        onHorizontalDragEnd: (_) {
          ctl.up();
          _commit(pos.value >= .5);
        },
        onHorizontalDragCancel: () {
          ctl.up();
          _to(widget.value ? 1 : 0);
        },
        child: AnimatedBuilder(
          animation: Listenable.merge([pos, ctl.c]),
          builder: (c, _) {
            final f = pos.value;
            final p = ctl.c.value;
            final track = Color.lerp(off, on, f.clamp(0.0, 1.0))!;
            return SizedBox(
              width: 64,
              height: 34,
              child: Stack(
                alignment: Alignment.centerLeft,
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 64,
                    height: 28,
                    decoration: ShapeDecoration(
                      color: track,
                      shape: StadiumBorder(
                        side: BorderSide(
                          color: Colors.black.withOpacity(d ? .25 : .06),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 2 + _travel * f,
                    child: Transform.scale(
                      scale: 1 + .38 * p.clamp(0.0, 1.2),
                      child: GlassThumb(w: 40, h: 24, p: p),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

// ───────────────────────── slider ─────────────────────────

class LiquidSlider extends StatefulWidget {
  const LiquidSlider({super.key, required this.value, required this.onChanged});
  final double value;
  final ValueChanged<double> onChanged;
  @override
  State<LiquidSlider> createState() => _LiquidSliderState();
}

class _LiquidSliderState extends State<LiquidSlider>
    with SingleTickerProviderStateMixin {
  late final PressCtl ctl = PressCtl(this);
  @override
  void dispose() {
    ctl.dispose();
    super.dispose();
  }

  void _set(double dx, double w) {
    const tw = 40.0;
    final v = ((dx - tw / 2) / (w - tw)).clamp(0.0, 1.0);
    if ((v - widget.value).abs() > .001) widget.onChanged(v);
  }

  @override
  Widget build(BuildContext context) {
    final d = isDark(context);
    return LayoutBuilder(
      builder: (c, box) {
        final w = box.maxWidth;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (e) {
            ctl.down(e.localPosition);
            _set(e.localPosition.dx, w);
          },
          onTapUp: (_) => ctl.up(),
          onTapCancel: () => ctl.up(),
          onHorizontalDragStart: (e) => ctl.down(e.localPosition),
          onHorizontalDragUpdate: (e) => _set(e.localPosition.dx, w),
          onHorizontalDragEnd: (_) => ctl.up(),
          onHorizontalDragCancel: () => ctl.up(),
          child: AnimatedBuilder(
            animation: ctl.c,
            builder: (c, _) {
              final p = ctl.c.value;
              final x = 20 + (w - 40) * widget.value;
              return SizedBox(
                height: 44,
                child: Stack(
                  alignment: Alignment.centerLeft,
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      height: 6,
                      decoration: ShapeDecoration(
                        color: LG.trackOff(d),
                        shape: const StadiumBorder(),
                      ),
                    ),
                    Container(
                      width: x,
                      height: 6,
                      decoration: const ShapeDecoration(
                        shape: StadiumBorder(),
                        gradient: LinearGradient(colors: [C.cyan, C.teal]),
                      ),
                    ),
                    Positioned(
                      left: x - 20,
                      child: Transform.scale(
                        scale: 1 + .32 * p.clamp(0.0, 1.2),
                        child: GlassThumb(w: 40, h: 24, p: p),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}

// ───────────────────────── segmented control (sliding puck) ─────────────────────────

class LiquidSegmented extends StatefulWidget {
  const LiquidSegmented(this.labels, this.index, this.onTap, {super.key});
  final List<String> labels;
  final int index;
  final void Function(int) onTap;
  @override
  State<LiquidSegmented> createState() => _LiquidSegmentedState();
}

class _LiquidSegmentedState extends State<LiquidSegmented>
    with TickerProviderStateMixin {
  late final PressCtl ctl = PressCtl(this);
  late final AnimationController pos = AnimationController.unbounded(
    vsync: this,
    value: widget.index.toDouble(),
  );

  void _to(double v) => pos.animateWith(
    SpringSimulation(_springSlow, pos.value, v, pos.velocity),
  );

  @override
  void didUpdateWidget(covariant LiquidSegmented old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index && !ctl.isDown) _to(widget.index.toDouble());
  }

  @override
  void dispose() {
    ctl.dispose();
    pos.dispose();
    super.dispose();
  }

  void _select(int i) {
    final n = widget.labels.length;
    i = i.clamp(0, n - 1);
    _to(i.toDouble());
    if (i != widget.index) {
      tap(1);
      widget.onTap(i);
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = isDark(context);
    final n = widget.labels.length;
    const h = 46.0, pad = 3.0;
    return LayoutBuilder(
      builder: (c, box) {
        final segW = (box.maxWidth - pad * 2) / n;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (e) => ctl.down(e.localPosition),
          onTapCancel: () => ctl.up(),
          onTapUp: (e) {
            ctl.up();
            _select(((e.localPosition.dx - pad) / segW).floor());
          },
          onHorizontalDragStart: (e) => ctl.down(e.localPosition),
          onHorizontalDragUpdate: (e) => pos.value =
              (pos.value + e.delta.dx / segW).clamp(0.0, (n - 1).toDouble()),
          onHorizontalDragEnd: (_) {
            ctl.up();
            _select(pos.value.round());
          },
          onHorizontalDragCancel: () {
            ctl.up();
            _to(widget.index.toDouble());
          },
          child: LiquidPane(
            radius: h / 2 - 1,
            blur: 16,
            padding: const EdgeInsets.all(pad),
            child: SizedBox(
              height: h - pad * 2,
              child: AnimatedBuilder(
                animation: Listenable.merge([pos, ctl.c]),
                builder: (c, _) {
                  final p = ctl.c.value.clamp(0.0, 1.2);
                  return Stack(
                    children: [
                      Positioned(
                        left: pos.value * segW,
                        width: segW,
                        top: 0,
                        bottom: 0,
                        child: Transform.scale(
                          scale: 1 + .10 * p,
                          child: LiquidPane(
                            radius: (h - pad * 2) / 2 - 1,
                            blur: 0,
                            fill: LG
                                .puck(d)
                                .withOpacity(.10 + .06 * p.clamp(0.0, 1.0)),
                            rim: .7 + .3 * p.clamp(0.0, 1.0),
                            shadow: p > .05,
                            child: const SizedBox.expand(),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          for (var i = 0; i < n; i++)
                            Expanded(
                              child: Center(
                                child: Text(
                                  widget.labels[i],
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: Color.lerp(
                                      muted(context),
                                      LG.accent(d),
                                      (1 - (pos.value - i).abs()).clamp(
                                        0.0,
                                        1.0,
                                      ),
                                    )!,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

// ───────────────────────── bottom tab bar (Convx LiquidBottomTabs) ─────────────────────────

class LiquidTabBar extends StatefulWidget {
  const LiquidTabBar({
    super.key,
    required this.icons,
    required this.labels,
    required this.index,
    required this.onChanged,
  });
  final List<IconData> icons;
  final List<String> labels;
  final int index;
  final void Function(int) onChanged;
  @override
  State<LiquidTabBar> createState() => _LiquidTabBarState();
}

class _LiquidTabBarState extends State<LiquidTabBar>
    with TickerProviderStateMixin {
  late final PressCtl ctl = PressCtl(this);
  late final AnimationController pos = AnimationController.unbounded(
    vsync: this,
    value: (widget.index < 0 ? 0 : widget.index).toDouble(),
  );

  void _to(double v) => pos.animateWith(
    SpringSimulation(_springSlow, pos.value, v, pos.velocity),
  );

  bool _has(int i) => i >= 0 && i < widget.icons.length;

  @override
  void didUpdateWidget(covariant LiquidTabBar old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index && !ctl.isDown && _has(widget.index)) {
      // coming back from "no selection": appear in place instead of flying across the bar
      if (old.index < 0 || old.index >= old.icons.length) {
        pos.value = widget.index.toDouble();
      } else {
        _to(widget.index.toDouble());
      }
    }
  }

  @override
  void dispose() {
    ctl.dispose();
    pos.dispose();
    super.dispose();
  }

  void _select(int i) {
    final n = widget.icons.length;
    i = i.clamp(0, n - 1);
    _to(i.toDouble());
    if (i != widget.index) {
      tap(1);
      widget.onChanged(i);
    }
  }

  Widget _row(Color Function(int) color) => Padding(
    padding: const EdgeInsets.all(_pad),
    child: Row(
      children: [
        for (var i = 0; i < widget.icons.length; i++)
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(widget.icons[i], size: 23, color: color(i)),
                const SizedBox(height: 3),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    widget.labels[i],
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: color(i),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );

  static const _h = 64.0, _pad = 4.0;

  @override
  Widget build(BuildContext context) {
    final d = isDark(context);
    final n = widget.icons.length;
    return LayoutBuilder(
      builder: (c, box) {
        final w = box.maxWidth;
        final segW = (w - _pad * 2) / n;
        final muted0 = muted(context);
        final acc = LG.accent(d);
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (e) => ctl.down(e.localPosition),
          onTapCancel: () => ctl.up(),
          onTapUp: (e) {
            ctl.up();
            _select(((e.localPosition.dx - _pad) / segW).floor());
          },
          onHorizontalDragStart: (e) => ctl.down(e.localPosition),
          onHorizontalDragUpdate: (e) => pos.value =
              (pos.value + e.delta.dx / segW).clamp(0.0, (n - 1).toDouble()),
          onHorizontalDragEnd: (_) {
            ctl.up();
            _select(pos.value.round());
          },
          onHorizontalDragCancel: () {
            ctl.up();
            if (_has(widget.index)) _to(widget.index.toDouble());
          },
          child: AnimatedBuilder(
            animation: Listenable.merge([pos, ctl.c]),
            builder: (c, _) {
              final p = ctl.c.value.clamp(0.0, 1.2);
              final pq = p.clamp(0.0, 1.0);
              final showPuck = _has(widget.index) || ctl.isDown;
              // the puck rectangle (before scaling)
              final cx = _pad + (pos.value + .5) * segW;
              final puckW = segW, puckH = _h - _pad * 2;
              final ps = 1 + .30 * p;
              return Transform.scale(
                scale: 1 + (16 / w) * p,
                child: SizedBox(
                  height: _h,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // 1. the glass capsule with the resting (muted) icons
                      Positioned.fill(
                        child: LiquidPane(
                          radius: _h / 2 - 1,
                          blur: 20,
                          strong: true,
                          child: _row((i) => muted0),
                        ),
                      ),
                      // 2. the selection puck: neutral fill at rest, brighter lens-like glass while pressed
                      if (showPuck)
                        Positioned(
                          left: cx - puckW / 2,
                          top: _pad,
                          width: puckW,
                          height: puckH,
                          child: Transform.scale(
                            scale: ps,
                            child: LiquidPane(
                              radius: puckH / 2 - 1,
                              blur: 0,
                              fill: LG.puck(d).withOpacity(.10 + .06 * pq),
                              rim: .75 + .25 * pq,
                              shadow: pq > .05,
                              shadowColor: Colors.black.withOpacity(.22 * pq),
                              child: const SizedBox.expand(),
                            ),
                          ),
                        ),
                      // 3. the same icons in the accent colour, revealed only inside the puck
                      if (showPuck)
                        Positioned.fill(
                          child: IgnorePointer(
                            child: ClipPath(
                              clipper: _PuckClipper(
                                cx,
                                puckW * ps,
                                puckH * ps,
                                _h / 2,
                                puckH / 2 * ps,
                              ),
                              child: _row((i) => acc),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _PuckClipper extends CustomClipper<Path> {
  const _PuckClipper(this.cx, this.w, this.h, this.cy, this.r);
  final double cx, w, h, cy, r;
  @override
  Path getClip(Size size) => Path()
    ..addRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy), width: w, height: h),
        Radius.circular(r),
      ),
    );
  @override
  bool shouldReclip(covariant _PuckClipper o) =>
      o.cx != cx || o.w != w || o.h != h || o.cy != cy || o.r != r;
}

// ───────────────────────── progress ─────────────────────────

class LiquidProgress extends StatelessWidget {
  const LiquidProgress(this.value, {super.key, this.color = C.teal});
  final double value;
  final Color color;
  @override
  Widget build(BuildContext context) {
    final d = isDark(context);
    final v = value.clamp(0.0, 1.0);
    return SizedBox(
      height: 12,
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: ShapeDecoration(
                shape: StadiumBorder(
                  side: BorderSide(
                    color: Colors.black.withOpacity(d ? .25 : .06),
                  ),
                ),
                color: d
                    ? Colors.white.withOpacity(.10)
                    : Colors.black.withOpacity(.07),
              ),
            ),
          ),
          FractionallySizedBox(
            widthFactor: v < .04 ? .04 : v,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                shape: StadiumBorder(
                  side: BorderSide(color: Colors.white.withOpacity(.55)),
                ),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [color.withOpacity(.85), color],
                ),
                shadows: [
                  BoxShadow(color: color.withOpacity(.45), blurRadius: 10),
                ],
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── dialogs, menu, sheet ─────────────────────────

class GDialogAction {
  const GDialogAction(
    this.label, {
    this.onTap,
    this.primary = false,
    this.danger = false,
  });
  final String label;
  final VoidCallback? onTap;
  final bool primary, danger;
}

Widget _scaleFade(
  Animation<double> a,
  Widget child, {
  Alignment alignment = Alignment.center,
  double from = .9,
}) {
  final curved = CurvedAnimation(
    parent: a,
    curve: Curves.easeOutBack,
    reverseCurve: Curves.easeIn,
  );
  return FadeTransition(
    opacity: CurvedAnimation(parent: a, curve: Curves.easeOut),
    child: ScaleTransition(
      scale: Tween<double>(begin: from, end: 1).animate(curved),
      alignment: alignment,
      child: child,
    ),
  );
}

Future<void> showGlassDialog(
  BuildContext c, {
  required String title,
  String? body,
  Widget? content,
  required List<GDialogAction> actions,
}) => showGeneralDialog<void>(
  context: c,
  barrierDismissible: true,
  barrierLabel: 'Dismiss',
  barrierColor: Colors.black.withOpacity(.30),
  transitionDuration: const Duration(milliseconds: 320),
  pageBuilder: (ctx, a, b) => SafeArea(
    child: Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 280, maxWidth: 380),
          child: Material(
            type: MaterialType.transparency,
            child: Glass(
              strong: true,
              radius: 30,
              blur: 26,
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -.3,
                      color: ink(ctx),
                    ),
                  ),
                  if (body != null) ...[
                    const SizedBox(height: 10),
                    Flexible(
                      child: SingleChildScrollView(
                        child: Text(
                          body,
                          style: TextStyle(
                            fontSize: 14.5,
                            height: 1.5,
                            color: muted(ctx),
                          ),
                        ),
                      ),
                    ),
                  ],
                  if (content != null) ...[const SizedBox(height: 10), content],
                  const SizedBox(height: 18),
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final x in actions)
                        GBtn(
                          x.label,
                          () {
                            Navigator.of(ctx).pop();
                            x.onTap?.call();
                          },
                          small: true,
                          ghost: !x.primary,
                          danger: x.danger,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  ),
  transitionBuilder: (ctx, a, b, child) => _scaleFade(a, child),
);

class GMenuItem {
  const GMenuItem(this.icon, this.label, this.onTap, {this.danger = false})
    : divider = false;
  const GMenuItem.divider()
    : icon = null,
      label = '',
      onTap = null,
      danger = false,
      divider = true;
  final IconData? icon;
  final String label;
  final VoidCallback? onTap;
  final bool danger, divider;
}

Future<void> showGlassMenu(
  BuildContext c, {
  Widget? header,
  required List<GMenuItem> items,
}) {
  final top = MediaQuery.of(c).padding.top + 62;
  return showGeneralDialog<void>(
    context: c,
    barrierDismissible: true,
    barrierLabel: 'Dismiss',
    barrierColor: Colors.black.withOpacity(.08),
    transitionDuration: const Duration(milliseconds: 280),
    pageBuilder: (ctx, a, b) => Align(
      alignment: Alignment.topRight,
      child: Padding(
        padding: EdgeInsets.only(top: top, right: 14, left: 60),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 230, maxWidth: 270),
          child: Material(
            type: MaterialType.transparency,
            child: Glass(
              strong: true,
              radius: 26,
              blur: 26,
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (header != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                      child: header,
                    ),
                  for (final it in items)
                    if (it.divider)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 14,
                        ),
                        child: Divider(
                          height: 1,
                          color: muted(ctx).withOpacity(.2),
                        ),
                      )
                    else
                      _MenuRow(it, ctx),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
    transitionBuilder: (ctx, a, b, child) =>
        _scaleFade(a, child, alignment: Alignment.topRight, from: .82),
  );
}

class _MenuRow extends StatelessWidget {
  const _MenuRow(this.it, this.ctx);
  final GMenuItem it;
  final BuildContext ctx;
  @override
  Widget build(BuildContext context) {
    final col = it.danger ? C.rd : ink(context);
    return Squish(
      grow: .0,
      onTap: () {
        Navigator.of(ctx).pop();
        it.onTap?.call();
      },
      builder: (c, ctl) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: LiquidPane(
          radius: 18,
          blur: 0,
          shadow: false,
          rim: 0,
          fill: Colors.transparent,
          press: ctl,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              Icon(it.icon, size: 20, color: col),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  it.label,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: col,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bottom sheet in liquid glass, with Convx's 30% drag handle.
Future<T?> showGlassSheet<T>(
  BuildContext c, {
  required WidgetBuilder builder,
}) => showModalBottomSheet<T>(
  context: c,
  isScrollControlled: true,
  backgroundColor: Colors.transparent,
  elevation: 0,
  barrierColor: Colors.black.withOpacity(.28),
  builder: (ctx) => Padding(
    padding: EdgeInsets.fromLTRB(
      12,
      0,
      12,
      MediaQuery.of(ctx).viewInsets.bottom +
          MediaQuery.of(ctx).padding.bottom +
          12,
    ),
    child: Glass(
      strong: true,
      radius: 34,
      blur: 28,
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 38,
              height: 5,
              margin: const EdgeInsets.only(bottom: 14),
              decoration: ShapeDecoration(
                shape: const StadiumBorder(),
                color: ink(ctx).withOpacity(.30),
              ),
            ),
          ),
          Flexible(child: SingleChildScrollView(child: builder(ctx))),
        ],
      ),
    ),
  ),
);
