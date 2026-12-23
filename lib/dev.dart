// Web-only live preview: phone frame + design tuner. Does nothing on Android/iOS.
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'liquid.dart';
import 'state.dart';

class _Dev {
  const _Dev(this.name, this.w, this.h);
  final String name;
  final double w, h;
}

const _devices = [_Dev('Phone 390×844', 390, 844), _Dev('Small 360×640', 360, 640), _Dev('Tablet 820×1180', 820, 1180)];

class PhoneFrame extends StatelessWidget {
  const PhoneFrame({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) return child;
    return LayoutBuilder(builder: (c, box) {
      if (box.maxWidth < 760) return child; // already phone-sized: show the app directly
      return ListenableBuilder(
        listenable: app,
        builder: (_, __) {
          final d = _devices[app.device];
          final dark = app.theme == ThemeMode.dark;
          final mq = MediaQuery.of(c);
          final phone = MediaQuery(
            data: mq.copyWith(
              size: Size(d.w, d.h),
              padding: const EdgeInsets.only(top: 44, bottom: 22),
              viewPadding: const EdgeInsets.only(top: 44, bottom: 22),
            ),
            child: Listener(
              onPointerHover: (e) => Tilt.v.value = Offset(((e.localPosition.dx / d.w) * 2 - 1).clamp(-1.0, 1.0), ((e.localPosition.dy / d.h) * 2 - 1).clamp(-1.0, 1.0)),
              child: Stack(children: [
                SizedBox(width: d.w, height: d.h, child: child),
                IgnorePointer(child: _StatusBar(d.w, dark)),
              ]),
            ),
          );
          return Material(
            color: dark ? const Color(0xFF0A0F1C) : const Color(0xFFDDE6F5),
            child: Row(children: [
              SizedBox(width: 310, child: _Tuner()),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: Container(
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                          color: const Color(0xFF11151F),
                          borderRadius: BorderRadius.circular(d.w > 600 ? 34 : 52),
                          boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 40, offset: Offset(0, 18))]),
                      child: ClipRRect(borderRadius: BorderRadius.circular(d.w > 600 ? 26 : 42), child: SizedBox(width: d.w, height: d.h, child: phone)),
                    ),
                  ),
                ),
              ),
            ]),
          );
        },
      );
    });
  }
}

class _StatusBar extends StatelessWidget {
  const _StatusBar(this.w, this.dark);
  final double w;
  final bool dark;
  @override
  Widget build(BuildContext context) {
    final col = dark ? Colors.white : const Color(0xFF0B1F44);
    return SizedBox(
      width: w,
      height: 44,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(28, 10, 24, 0),
        child: Row(children: [
          Text('9:41', style: TextStyle(color: col, fontWeight: FontWeight.w700, fontSize: 15, decoration: TextDecoration.none)),
          const Spacer(),
          Icon(Icons.signal_cellular_alt_rounded, size: 16, color: col),
          const SizedBox(width: 5),
          Icon(Icons.wifi_rounded, size: 16, color: col),
          const SizedBox(width: 5),
          Icon(Icons.battery_full_rounded, size: 18, color: col),
        ]),
      ),
    );
  }
}

class _Tuner extends StatelessWidget {
  Widget slider(String label, double v, double lo, double hi, void Function(double) f) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(label, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600))),
            Text(v.toStringAsFixed(2), style: const TextStyle(fontSize: 12, color: Color(0xFF5B6B86))),
          ]),
          SliderTheme(
            data: const SliderThemeData(trackHeight: 3, thumbShape: RoundSliderThumbShape(enabledThumbRadius: 8), overlayShape: RoundSliderOverlayShape(overlayRadius: 14)),
            child: Slider(value: v.clamp(lo, hi), min: lo, max: hi, activeColor: const Color(0xFF0FB5AE), onChanged: (x) => app.set(() => f(x))),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final dark = app.theme == ThemeMode.dark;
    final fg = dark ? const Color(0xFFEAF2FF) : const Color(0xFF0B1F44);
    return DefaultTextStyle(
      style: TextStyle(color: fg, fontSize: 13, decoration: TextDecoration.none),
      child: ListView(padding: const EdgeInsets.all(20), children: [
        const Text('Live design tuner', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        const Text('Move the mouse over the phone to tilt the light. Changes apply instantly.', style: TextStyle(fontSize: 12, color: Color(0xFF5B6B86))),
        const SizedBox(height: 16),
        const Text('Screen size', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (var i = 0; i < _devices.length; i++)
            ChoiceChip(label: Text(_devices[i].name), selected: app.device == i, onSelected: (_) => app.set(() => app.device = i)),
        ]),
        const SizedBox(height: 14),
        const Text('Theme', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, children: [
          ChoiceChip(label: const Text('Light'), selected: app.theme == ThemeMode.light, onSelected: (_) => app.set(() => app.theme = ThemeMode.light)),
          ChoiceChip(label: const Text('Dark'), selected: app.theme == ThemeMode.dark, onSelected: (_) => app.set(() => app.theme = ThemeMode.dark)),
        ]),
        const SizedBox(height: 16),
        slider('Glass opacity', app.glass, 0, 1, (v) => app.glass = v),
        slider('Blur', app.blurK, 0, 2.5, (v) => app.blurK = v),
        slider('Corner radius', app.radiusK, .4, 1.6, (v) => app.radiusK = v),
        slider('Colour saturation', app.satK, 0, 2.5, (v) => app.satK = v),
        SwitchListTile(contentPadding: EdgeInsets.zero, dense: true, title: const Text('Liquid effects'), value: app.liquid, activeColor: const Color(0xFF0FB5AE), onChanged: (v) => app.set(() => app.liquid = v)),
        SwitchListTile(contentPadding: EdgeInsets.zero, dense: true, title: const Text('Tilt highlight'), value: app.tiltLight, activeColor: const Color(0xFF0FB5AE), onChanged: (v) => app.set(() => app.tiltLight = v)),
        const SizedBox(height: 8),
        OutlinedButton(onPressed: () => app.set(() { app.glass = .5; app.blurK = 1; app.radiusK = 1; app.satK = 1; }), child: const Text('Reset to designed look')),
        const SizedBox(height: 8),
        OutlinedButton(onPressed: () => app.set(() => app.stage = (app.stage + 1) % 3), child: const Text('Next screen: Welcome → Sign in → App')),
      ]),
    );
  }
}
