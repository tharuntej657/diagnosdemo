import 'package:flutter/material.dart';
import '../glass.dart';
import '../state.dart';
import '../theme.dart';

St? worst(Member m) {
  if (m.reports.isEmpty) return null;
  var w = St.normal;
  for (final r in m.reports) {
    if (r.st.index > w.index) w = r.st;
  }
  return w;
}

class Vault extends StatelessWidget {
  Vault({super.key});
  @override
  Widget build(BuildContext c) {
    final m = app.members;
    final cols = MediaQuery.of(c).size.width >= 700 ? 3 : 2;
    return PageScroll(
      title: 'Family Health Vault',
      desc: t('Your family\'s medical history, securely organized.', 'మీ కుటుంబ వైద్య చరిత్ర, క్రమబద్ధంగా.'),
      action: m.length < 6
          ? IconButton.filledTonal(
              onPressed: () {
                tap(1);
                showModalBottomSheet(context: c, isScrollControlled: true, backgroundColor: Colors.transparent, builder: (_) => const _AddSheet());
              },
              icon: const Icon(Icons.person_add_alt_1_rounded))
          : null,
      children: [
        if (m.isEmpty)
          Empty(Icons.groups_2_outlined, 'Start organizing your family\'s health records.', 'Add Family Member', () => showModalBottomSheet(context: c, isScrollControlled: true, backgroundColor: Colors.transparent, builder: (_) => const _AddSheet()))
        else
          GridView.count(
            crossAxisCount: cols,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: .86,
            children: [
              for (final x in m)
                Glass(
                  onTap: () => Navigator.push(c, PageRouteBuilder(pageBuilder: (_, a, __) => FadeTransition(opacity: a, child: MemberPage(x)), transitionDuration: const Duration(milliseconds: 400))),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Avatar(x.name, size: 46),
                    const Spacer(),
                    Text(x.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                    Text('${x.age} · ${x.gender} · ${x.rel}', style: TextStyle(fontSize: 12, color: muted(c))),
                    const SizedBox(height: 6),
                    Text('${x.reports.length} reports', style: TextStyle(fontSize: 12, color: muted(c))),
                    const SizedBox(height: 8),
                    worst(x) == null ? Pill('No reports', Colors.blueGrey) : Pill(stLabel(worst(x)!), stColor(worst(x)!)),
                  ]),
                ),
            ],
          ),
        const SizedBox(height: 12),
        Text('Up to six family profiles. Status indicators reflect uploaded reports only and are not a diagnosis.', style: TextStyle(fontSize: 12, color: muted(c))),
      ],
    );
  }
}

class MemberPage extends StatefulWidget {
  const MemberPage(this.m, {super.key});
  final Member m;
  @override
  State<MemberPage> createState() => _MP();
}

class _MP extends State<MemberPage> {
  @override
  Widget build(BuildContext c) {
    final m = widget.m;
    return Scaffold(
      appBar: AppBar(title: Text(m.name)),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 40), children: [
        Glass(
            child: Row(children: [
          Avatar(m.name, size: 60),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(m.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
            Text('${m.rel} · ${m.age} years · ${m.gender}', style: TextStyle(color: muted(c))),
          ])),
        ])),
        sec(c, 'Report timeline'),
        if (m.reports.isEmpty) Empty(Icons.description_outlined, 'No reports yet for ${m.name}.', 'Upload Another Report', _add),
        for (var k = 0; k < m.reports.length; k++)
          IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Column(children: [
              Container(width: 14, height: 14, margin: const EdgeInsets.only(top: 22), decoration: BoxDecoration(shape: BoxShape.circle, color: stColor(m.reports[k].st), border: Border.all(color: Colors.white, width: 2.5))),
              if (k < m.reports.length - 1) Expanded(child: Container(width: 2, color: C.teal.withOpacity(.3))),
            ]),
            const SizedBox(width: 14),
            Expanded(
                child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Glass(
                  padding: const EdgeInsets.all(14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [Expanded(child: Text(m.reports[k].name, style: const TextStyle(fontWeight: FontWeight.w600))), Pill(stLabel(m.reports[k].st), stColor(m.reports[k].st))]),
                    Text('${m.reports[k].type} · ${m.reports[k].date}', style: TextStyle(fontSize: 12.5, color: muted(c))),
                    const SizedBox(height: 8),
                    Row(children: [
                      TextButton(onPressed: () => toast(c, 'Opening report (demo)'), child: const Text('Open')),
                      TextButton(onPressed: () => toast(c, 'Summary view (demo)'), child: const Text('Summary')),
                      TextButton(onPressed: () => toast(c, 'Download needs the backend (demo)'), child: const Text('Download')),
                    ]),
                  ])),
            )),
          ])),
        const SizedBox(height: 10),
        if (m.reports.isNotEmpty) GBtn('Upload another report', _add, expand: true, icon: Icons.upload_file_rounded),
        const SizedBox(height: 10),
        TextButton(
            onPressed: () => app.set(() {
                  app.members.remove(m);
                  Navigator.pop(c);
                }),
            child: const Text('Remove this profile', style: TextStyle(color: C.rd))),
      ]),
    );
  }

  void _add() {
    hOk();
    app.set(() => widget.m.reports.insert(0, Report('Blood test (demo)', 'Blood test', 'Today', St.normal)));
    setState(() {});
  }
}

class _AddSheet extends StatefulWidget {
  const _AddSheet();
  @override
  State<_AddSheet> createState() => _AS();
}

class _AS extends State<_AddSheet> {
  final n = TextEditingController(), a = TextEditingController();
  int g = 0, r = 0;
  static const rels = ['Father', 'Mother', 'Spouse', 'Son', 'Daughter', 'Grandparent', 'Sibling'];
  @override
  Widget build(BuildContext c) => Padding(
        padding: EdgeInsets.fromLTRB(14, 0, 14, MediaQuery.of(c).viewInsets.bottom + 14),
        child: Glass(
            padding: const EdgeInsets.all(20),
            child: SingleChildScrollView(
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Add family member', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              TextField(controller: n, decoration: const InputDecoration(labelText: 'Name')),
              const SizedBox(height: 12),
              TextField(controller: a, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Age')),
              const SizedBox(height: 14),
              Chips(const ['Male', 'Female', 'Other'], g, (k) => setState(() => g = k)),
              const SizedBox(height: 12),
              Chips(rels, r, (k) => setState(() => r = k)),
              const SizedBox(height: 18),
              GBtn('Add member', () {
                final name = n.text.trim();
                if (name.isEmpty) {
                  tap(3);
                  return;
                }
                hOk();
                app.set(() => app.members.add(Member(name, int.tryParse(a.text) ?? 0, const ['Male', 'Female', 'Other'][g], rels[r])));
                Navigator.pop(c);
              }, expand: true),
            ]))),
      );
}
