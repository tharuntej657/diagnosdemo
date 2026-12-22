import 'dart:async';
import 'package:flutter/material.dart';
import '../glass.dart';
import '../state.dart';
import '../theme.dart';

class _Doc {
  _Doc(this.name, this.type);
  final String name, type;
}

const _types = ['Blood test report', 'Diagnosis report', 'Surgery report', 'Scan report', 'Doctor notes'];
const _stages = ['Reading documents', 'Extracting medical information', 'Cross-referencing values', 'Checking available reference information', 'Preparing the health summary'];

class Intelligence extends StatefulWidget {
  Intelligence({super.key});
  @override
  State<Intelligence> createState() => _IN();
}

class _IN extends State<Intelligence> {
  final docs = <_Doc>[];
  int phase = 0, stage = 0;
  Timer? tm;
  @override
  void dispose() {
    tm?.cancel();
    super.dispose();
  }

  void add(String type) => setState(() => docs.add(_Doc('${type.split(' ').first}_${docs.length + 1}.pdf', type)));

  void analyze() {
    hOk();
    setState(() {
      phase = 1;
      stage = 0;
    });
    tm = Timer.periodic(const Duration(milliseconds: 900), (x) {
      if (!mounted) {
        x.cancel();
        return;
      }
      tap(0);
      setState(() => stage++);
      if (stage >= _stages.length) {
        x.cancel();
        hOk();
        setState(() => phase = 2);
      }
    });
  }

  Widget block(BuildContext c, String title, IconData ic, Color col, Widget body) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Glass(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Icon(ic, color: col, size: 20), const SizedBox(width: 10), Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15.5))]),
        const SizedBox(height: 10),
        body,
      ])));

  Widget bullets(BuildContext c, List<String> l) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (final s in l) Padding(padding: const EdgeInsets.only(bottom: 6), child: Text('•  $s', style: const TextStyle(height: 1.6, fontSize: 14))),
      ]);

  @override
  Widget build(BuildContext c) => PageScroll(
        title: 'Instant Health Intelligence',
        desc: t('Understand the connections between your medical documents.', 'మీ వైద్య పత్రాల మధ్య సంబంధాలను అర్థం చేసుకోండి.'),
        children: [
          if (phase == 0) ...[
            if (docs.isEmpty) Empty(Icons.hub_outlined, 'Upload medical documents to discover meaningful connections.', 'Upload Documents', () => _pick(c)),
            for (final d in docs)
              Rise(
                  child: Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Glass(
                          padding: const EdgeInsets.all(14),
                          child: Row(children: [
                            const Icon(Icons.description_outlined, color: C.violet),
                            const SizedBox(width: 12),
                            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(d.name, style: const TextStyle(fontWeight: FontWeight.w600)), Text('${d.type} · Today', style: TextStyle(fontSize: 12.5, color: muted(c)))])),
                            const Pill('Ready', C.ok),
                          ])))),
            if (docs.isNotEmpty) ...[
              const SizedBox(height: 6),
              Row(children: [Expanded(child: GBtn('Add document', () => _pick(c), ghost: true, expand: true, icon: Icons.add_rounded))]),
              const SizedBox(height: 12),
              GBtn('Analyze My Health Documents', analyze, expand: true, icon: Icons.hub_outlined),
            ] else ...[
              const SizedBox(height: 14),
              Center(child: GBtn('Use sample documents', () {
                add('Blood test report');
                add('Diagnosis report');
              }, ghost: true, icon: Icons.auto_awesome_outlined)),
            ],
          ],
          if (phase == 1)
            Glass(
                child: Column(children: [
              for (var k = 0; k < _stages.length; k++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                  margin: const EdgeInsets.only(bottom: 4),
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), color: k == stage ? C.teal.withOpacity(.12) : Colors.transparent),
                  child: Row(children: [
                    k < stage
                        ? const Icon(Icons.check_circle_rounded, color: C.ok, size: 22)
                        : (k == stage ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: C.teal)) : Icon(Icons.circle_outlined, size: 22, color: muted(c))),
                    const SizedBox(width: 14),
                    Expanded(child: Text(_stages[k], style: TextStyle(fontWeight: k == stage ? FontWeight.w600 : FontWeight.w400, color: k > stage ? muted(c) : ink(c)))),
                  ]),
                ),
            ])),
          if (phase == 2) ...[
            Wrap(spacing: 8, runSpacing: 8, children: [for (final d in docs) Pill(d.type, C.violet)]),
            const SizedBox(height: 4),
            Text('Sample analysis shown with demo data.', style: TextStyle(fontSize: 11.5, color: muted(c))),
            const SizedBox(height: 14),
            for (final x in [
              ('Unified summary', Icons.summarize_outlined, C.teal, bullets(c, ['Two documents were read together: a blood report and a diagnosis report.', 'The diagnosis report mentions appendicitis and a planned surgery.', 'The blood report lists hemoglobin 10.2 g/dL and potassium 3.2 mEq/L.'])),
              ('Important findings', Icons.flag_outlined, C.am, bullets(c, ['Hemoglobin 10.2 g/dL is below the reference range shown.', 'Potassium 3.2 mEq/L is below the reference range shown.'])),
              ('Cross-document connections', Icons.link_rounded, C.violet, bullets(c, ['Both lower values come from the blood report, while the diagnosis report mentions planned surgery. Teams often review such values before a procedure.'])),
              ('Missing information', Icons.help_outline_rounded, C.cyan, bullets(c, ['No clotting test (for example PT/INR) was found in the uploaded documents.', 'Ask whether any additional tests are needed.'])),
              ('Questions for your doctor', Icons.chat_bubble_outline_rounded, C.teal, bullets(c, ['Are my hemoglobin and potassium values acceptable for the planned procedure?', 'Do I need any additional tests before surgery?'])),
              ('Next 24–48 hours', Icons.schedule_rounded, C.violet, Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                bullets(c, ['Bring all reports to your next appointment.', 'Note symptoms such as dizziness, weakness or palpitations and tell your care team.']),
                const Text('ఈ రెండు విలువల గురించి సర్జన్‌ను అడగండి.', style: TextStyle(height: 1.8)),
              ])),
            ])
              Rise(child: block(c, x.$1, x.$2, x.$3, x.$4)),
            const SizedBox(height: 6),
            GBtn('Analyze again', () => setState(() => phase = 0), ghost: true, expand: true),
          ],
          const SizedBox(height: 22),
          Text(disclaimer, textAlign: TextAlign.center, style: TextStyle(fontSize: 11, height: 1.5, color: muted(c))),
        ],
      );

  void _pick(BuildContext c) => showGlassSheet(
      c,
      builder: (ctx) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Document type', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18, color: ink(ctx))),
        const SizedBox(height: 12),
        for (final t0 in _types)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Glass(
              radius: 20,
              blur: 0,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              onTap: () {
                tap(1);
                add(t0);
                Navigator.pop(ctx);
              },
              child: Row(children: [
                Expanded(child: Text(t0, style: TextStyle(fontSize: 15, color: ink(ctx)))),
                const Icon(Icons.add_circle_outline_rounded, color: C.teal),
              ]),
            ),
          ),
      ]));
}
