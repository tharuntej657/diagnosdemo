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

  void menu(int v) {
    if (v == 0 || v == 2) go(4);
    if (v == 1) go(2);
    if (v == 3) info(context, 'Help', 'Upload a blood report in Report Analyzer, keep records in Family Health Vault, or combine documents in Instant Health Intelligence.\n\nSupport: support@diagnospherex.example (demo)');
    if (v == 4) app.set(() => app.stage = 0);
  }

  Widget brand(BuildContext c) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
            width: 36,
            height: 36,
            padding: const EdgeInsets.all(2),
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: ClipOval(child: Image.asset('assets/logo.png'))),
        const SizedBox(width: 10),
        Text('DiagnoSphereX', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17, color: ink(c))),
      ]);

  Widget top(BuildContext c, bool wide) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
        child: Row(children: [
          if (wide) IconButton(onPressed: () => setState(() => col = !col), icon: const Icon(Icons.menu_rounded)) else brand(c),
          const Spacer(),
          PopupMenuButton<int>(
            offset: const Offset(0, 48),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            onSelected: menu,
            itemBuilder: (_) => [
              PopupMenuItem(value: 0, child: Text('${app.user}\n${app.email}', style: const TextStyle(fontSize: 13))),
              const PopupMenuDivider(),
              const PopupMenuItem(value: 1, child: Text('Family Health Vault')),
              const PopupMenuItem(value: 2, child: Text('Settings')),
              const PopupMenuItem(value: 3, child: Text('Help')),
              const PopupMenuDivider(),
              const PopupMenuItem(value: 4, child: Text('Sign Out', style: TextStyle(color: C.rd))),
            ],
            child: Avatar(app.user),
          ),
        ]),
      );

  Widget side(BuildContext c) => AnimatedContainer(
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
        width: col ? 92 : 260,
        margin: const EdgeInsets.all(14),
        child: Glass(
            padding: const EdgeInsets.all(12),
            child: Column(children: [
              const SizedBox(height: 8),
              if (col) const Icon(Icons.blur_circular_rounded, color: C.teal, size: 30) else brand(c),
              const SizedBox(height: 26),
              for (var k = 0; k < 4; k++) sideItem(c, _items[k].$1, _full[k], i == k, () => go(k)),
              const Spacer(),
              sideItem(c, Icons.help_outline_rounded, 'Help', false, () => menu(3)),
              sideItem(c, Icons.settings_outlined, 'Settings', i == 4, () => go(4)),
              const SizedBox(height: 8),
              Row(mainAxisAlignment: col ? MainAxisAlignment.center : MainAxisAlignment.start, children: [
                Avatar(app.user, size: 38),
                if (!col) ...[const SizedBox(width: 10), Expanded(child: Text(app.user, overflow: TextOverflow.ellipsis))],
              ]),
            ])),
      );

  Widget sideItem(BuildContext c, IconData ic, String label, bool on, VoidCallback f) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: PressScale(
          onTap: f,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 350),
            padding: EdgeInsets.symmetric(horizontal: col ? 0 : 14, vertical: 13),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: on ? const LinearGradient(colors: [Color(0xFF16408F), C.teal]) : null),
            child: Row(mainAxisAlignment: col ? MainAxisAlignment.center : MainAxisAlignment.start, children: [
              Icon(ic, size: 21, color: on ? Colors.white : muted(c)),
              if (!col) ...[
                const SizedBox(width: 12),
                Expanded(child: Text(label, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: on ? Colors.white : ink(c)))),
              ],
            ]),
          ),
        ),
      );

  Widget bottom(BuildContext c) => Glass(
        radius: 38,
        blur: 28,
        padding: const EdgeInsets.all(7),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          for (var k = 0; k < 4; k++)
            _NavBtn(
                icon: _items[k].$1,
                label: t(_items[k].$2, _items[k].$3),
                active: i == k,
                onTap: () {
                  tap(1);
                  go(k);
                }),
        ]),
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
        final body = Column(children: [top(c, wide), Expanded(child: FadeTransition(opacity: fade, child: pages))]);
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

class _NavBtn extends StatelessWidget {
  const _NavBtn({required this.icon, required this.label, required this.active, required this.onTap});
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext c) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOutBack,
          padding: EdgeInsets.symmetric(horizontal: active ? 18 : 14, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            gradient: active ? const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF16408F), C.teal]) : null,
            boxShadow: active ? [BoxShadow(color: C.teal.withOpacity(.4), blurRadius: 18, offset: const Offset(0, 8))] : [],
          ),
          child: AnimatedSize(
            duration: const Duration(milliseconds: 450),
            curve: Curves.easeOutCubic,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, size: 22, color: active ? Colors.white : muted(c)),
              if (active) ...[
                const SizedBox(width: 8),
                Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13.5)),
              ],
            ]),
          ),
        ),
      );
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
                Container(width: 50, height: 50, decoration: BoxDecoration(borderRadius: BorderRadius.circular(17), gradient: const LinearGradient(colors: [Color(0xFF16408F), C.teal])), child: Icon(q.$1, color: Colors.white)),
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
