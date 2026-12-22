import 'package:flutter/material.dart';
import '../glass.dart';
import '../state.dart';
import '../theme.dart';
import 'analyzer.dart';
import 'intelligence.dart';
import 'settings.dart';
import 'vault.dart';

const _items = [
  (Icons.grid_view_rounded, 'Overview', 'అవలోకనం'),
  (Icons.description_outlined, 'Reports', 'నివేదికలు'),
  (Icons.groups_2_outlined, 'Vault', 'వాల్ట్'),
  (Icons.hub_outlined, 'Insight', 'ఇన్‌సైట్'),
];
const _full = ['Overview', 'Report Analyzer', 'Family Health Vault', 'Instant Health Intelligence'];

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _S();
}

class _S extends State<Shell> with SingleTickerProviderStateMixin {
  int i = 0;
  bool col = false;
  late final AnimationController fade = AnimationController(vsync: this, duration: const Duration(milliseconds: 450))..value = 1;
  @override
  void dispose() {
    fade.dispose();
    super.dispose();
  }

  void go(int k) {
    if (k == i) return;
    setState(() => i = k);
    fade.forward(from: 0);
  }

  void help() => info(context, 'Help',
      'Upload a blood report in Report Analyzer, keep records in Family Health Vault, or combine documents in Instant Health Intelligence.\n\nSupport: support@diagnospherex.example (demo)');

  void signOut() => app.set(() => app.stage = 0);

  void openMenu(BuildContext c) => showGlassMenu(
        c,
        header: Row(children: [
          Avatar(app.user, size: 42),
          const SizedBox(width: 12),
          Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(app.user, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5, color: ink(c))),
            Text(app.email, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5, color: muted(c))),
          ])),
        ]),
        items: [
          const GMenuItem.divider(),
          GMenuItem(Icons.groups_2_outlined, 'Family Health Vault', () => go(2)),
          GMenuItem(Icons.settings_outlined, 'Settings', () => go(4)),
          GMenuItem(Icons.help_outline_rounded, 'Help', help),
          const GMenuItem.divider(),
          GMenuItem(Icons.logout_rounded, 'Sign Out', signOut, danger: true),
        ],
      );

  Widget logo({double size = 34}) => Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(2),
      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
      child: ClipOval(child: Image.asset('assets/logo.png')));

  Widget brand(BuildContext c) => LiquidPane(
        radius: 22,
        blur: 18,
        padding: const EdgeInsets.fromLTRB(5, 5, 16, 5),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          logo(),
          const SizedBox(width: 10),
          Text('DiagnoSphereX', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16.5, color: ink(c))),
        ]),
      );

  Widget top(BuildContext c, bool wide) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
        child: Row(children: [
          if (wide) GCircleBtn(Icons.menu_rounded, () => setState(() => col = !col)) else brand(c),
          const Spacer(),
          GCircleBtn(Icons.person_rounded, () => openMenu(c), child: Avatar(app.user, size: 34)),
        ]),
      );

  Widget side(BuildContext c) => AnimatedContainer(
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
        width: col ? 92 : 260,
        margin: const EdgeInsets.all(14),
        child: Glass(
            radius: 32,
            padding: const EdgeInsets.all(12),
            child: Column(children: [
              const SizedBox(height: 8),
              if (col) const Icon(Icons.blur_circular_rounded, color: C.teal, size: 30) else Row(mainAxisSize: MainAxisSize.min, children: [
                logo(),
                const SizedBox(width: 10),
                Flexible(child: Text('DiagnoSphereX', overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17, color: ink(c)))),
              ]),
              const SizedBox(height: 26),
              for (var k = 0; k < 4; k++) sideItem(c, _items[k].$1, _full[k], i == k, () => go(k)),
              const Spacer(),
              sideItem(c, Icons.help_outline_rounded, 'Help', false, help),
              sideItem(c, Icons.settings_outlined, 'Settings', i == 4, () => go(4)),
              const SizedBox(height: 8),
              Row(mainAxisAlignment: col ? MainAxisAlignment.center : MainAxisAlignment.start, children: [
                Avatar(app.user, size: 38),
                if (!col) ...[const SizedBox(width: 10), Expanded(child: Text(app.user, overflow: TextOverflow.ellipsis, style: TextStyle(color: ink(c))))],
              ]),
            ])),
      );

  Widget sideItem(BuildContext c, IconData ic, String label, bool on, VoidCallback f) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Squish(
          onTap: f,
          grow: .02,
          builder: (cx, ctl) => LiquidPane(
            radius: 22,
            blur: 0,
            shadow: false,
            press: ctl,
            rim: on ? 1 : 0,
            fill: on ? null : Colors.transparent,
            gradient: on ? LinearGradient(colors: [C.teal.withOpacity(.40), C.cyan.withOpacity(.22)]) : null,
            padding: EdgeInsets.symmetric(horizontal: col ? 0 : 14, vertical: 13),
            child: Row(mainAxisAlignment: col ? MainAxisAlignment.center : MainAxisAlignment.start, children: [
              Icon(ic, size: 21, color: on ? LG.accent(isDark(c)) : muted(c)),
              if (!col) ...[
                const SizedBox(width: 12),
                Expanded(child: Text(label, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: on ? LG.accent(isDark(c)) : ink(c)))),
              ],
            ]),
          ),
        ),
      );

  Widget bottom(BuildContext c) => LiquidTabBar(
        icons: [for (final x in _items) x.$1],
        labels: [for (final x in _items) t(x.$2, x.$3)],
        index: i < 4 ? i : -1,
        onChanged: go,
      );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
      listenable: app,
      builder: (c, _) {
        final wide = MediaQuery.of(c).size.width >= 900;
        final pages = IndexedStack(index: i, children: [
          Overview(go: go),
          Analyzer(),
          Vault(),
          Intelligence(),
          SettingsPage(),
        ]);
        // Slide (not fade) on tab change: an opacity layer would sandbox the glass and blank its backdrop blur.
        final animated = AnimatedBuilder(
          animation: fade,
          child: pages,
          builder: (_, ch) => Transform.translate(offset: Offset(0, 16 * (1 - Curves.easeOutCubic.transform(fade.value))), child: ch),
        );
        final body = Column(children: [top(c, wide), Expanded(child: animated)]);
        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: wide
                ? Row(children: [side(c), Expanded(child: body)])
                : Stack(children: [
                    body,
                    Positioned(left: 16, right: 16, bottom: MediaQuery.of(c).padding.bottom + 12, child: bottom(c)),
                  ]),
          ),
        );
      });
}

class Overview extends StatelessWidget {
  const Overview({super.key, required this.go});
  final void Function(int) go;
  @override
  Widget build(BuildContext c) {
    final recent = <(Member, Report)>[];
    for (final m in app.members) {
      for (final r in m.reports) {
        recent.add((m, r));
      }
    }
    const quick = [
      (Icons.description_outlined, 'Report Analyzer', 'Understand a blood report in simple Telugu.', 1),
      (Icons.groups_2_outlined, 'Family Health Vault', 'Records for up to six family members.', 2),
      (Icons.hub_outlined, 'Instant Health Intelligence', 'Connect information across documents.', 3),
    ];
    return PageScroll(
      title: '${t('Good morning', 'శుభోదయం')}, ${app.user}',
      desc: t('Your family\'s health information, organized in one place.', 'మీ కుటుంబ ఆరోగ్య సమాచారం, ఒకే చోట.'),
      children: [
        Wrap(spacing: 10, runSpacing: 10, children: [
          GBtn(t('Analyze a Report', 'నివేదిక విశ్లేషించండి'), () => go(1), icon: Icons.document_scanner_outlined),
          GBtn('Add Family Member', () => go(2), ghost: true, icon: Icons.person_add_alt_1_outlined),
          GBtn('Explore Intelligence', () => go(3), ghost: true, icon: Icons.hub_outlined),
        ]),
        sec(c, 'Family'),
        SizedBox(
          height: 168,
          child: ListView(scrollDirection: Axis.horizontal, physics: const BouncingScrollPhysics(), children: [
            for (final m in app.members)
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: SizedBox(
                  width: 170,
                  child: Glass(
                    onTap: () => go(2),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Avatar(m.name),
                      const Spacer(),
                      Text(m.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                      Text('${m.age} · ${m.rel}', style: TextStyle(fontSize: 12.5, color: muted(c))),
                      const SizedBox(height: 4),
                      Text('${m.reports.length} reports · ${m.reports.isEmpty ? 'none yet' : m.reports.first.date}', style: TextStyle(fontSize: 11.5, color: muted(c))),
                    ]),
                  ),
                ),
              ),
          ]),
        ),
        sec(c, 'Recent reports'),
        if (recent.isEmpty)
          Empty(Icons.description_outlined, 'No report uploaded yet.', 'Upload Your First Report', () => go(1))
        else
          for (final x in recent.take(5))
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Glass(
                onTap: () => toast(c, 'Opening ${x.$2.name} (demo)'),
                padding: const EdgeInsets.all(14),
                child: Row(children: [
                  const Icon(Icons.description_outlined, color: C.teal),
                  const SizedBox(width: 12),
                  Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(x.$2.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                    Text('${x.$1.name} · ${x.$2.date}', style: TextStyle(fontSize: 12.5, color: muted(c))),
                  ])),
                  Pill(stLabel(x.$2.st), stColor(x.$2.st)),
                ]),
              ),
            ),
        sec(c, 'Quick access'),
        for (final q in quick)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Glass(
              onTap: () => go(q.$4),
              child: Row(children: [
                LiquidPane(radius: 17, blur: 0, shadow: false, gradient: LinearGradient(colors: [const Color(0xFF16408F).withOpacity(.92), C.teal.withOpacity(.92)]), child: SizedBox(width: 50, height: 50, child: Icon(q.$1, color: Colors.white))),
                const SizedBox(width: 14),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(q.$2, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15.5)), Text(q.$3, style: TextStyle(fontSize: 12.5, color: muted(c)))])),
                Icon(Icons.chevron_right_rounded, color: muted(c)),
              ]),
            ),
          ),
        const SizedBox(height: 18),
        Text(disclaimer, textAlign: TextAlign.center, style: TextStyle(fontSize: 11, height: 1.5, color: muted(c))),
      ],
    );
  }
}
