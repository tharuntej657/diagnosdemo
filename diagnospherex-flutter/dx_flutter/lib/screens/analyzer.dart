import 'dart:async';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../glass.dart';
import '../state.dart';
import '../theme.dart';

class _P {
  const _P(this.n, this.v, this.u, this.r, this.s, this.te, this.pos);
  final String n, v, u, r, te;
  final St s;
  final double pos;
}

const _params = [
  _P('Hemoglobin', '10.2', 'g/dL', '13.0 – 17.0', St.concern, 'హిమోగ్లోబిన్ తక్కువగా ఉంది. దీనివల్ల అలసట రావచ్చు. దయచేసి డాక్టర్‌తో మాట్లాడండి.', .12),
  _P('WBC count', '7.4', '×10³/µL', '4.0 – 11.0', St.normal, 'తెల్ల రక్తకణాలు సాధారణ స్థాయిలో ఉన్నాయి.', .5),
  _P('Fasting glucose', '108', 'mg/dL', '70 – 99', St.watch, 'ఉపవాస షుగర్ కొంచెం ఎక్కువగా ఉంది. దీని గురించి డాక్టర్‌ను అడగండి.', .78),
  _P('Platelets', '2.4', 'lakh/µL', '1.5 – 4.5', St.normal, 'ప్లేట్‌లెట్లు సాధారణ స్థాయిలో ఉన్నాయి.', .5),
];

class Analyzer extends StatefulWidget {
  Analyzer({super.key});
  @override
  State<Analyzer> createState() => _AN();
}

class _AN extends State<Analyzer> {
  int phase = 0, mem = 0;
  double prog = 0;
  String? file;
  Timer? tm;
  @override
  void dispose() {
    tm?.cancel();
    super.dispose();
  }

  Future<void> pick() async {
    try {
      final r = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf']);
      if (r == null) return;
      file = r.files.single.name;
      run();
    } catch (_) {
      if (mounted) toast(context, 'Could not open the file picker. Try the sample report.');
    }
  }

  void run() {
    tm?.cancel();
    setState(() {
      phase = 1;
      prog = 0;
    });
    tm = Timer.periodic(const Duration(milliseconds: 70), (x) {
      if (!mounted) {
        x.cancel();
        return;
      }
      setState(() => prog += .03);
      if (prog >= 1) {
        x.cancel();
        hOk();
        setState(() => phase = 2);
      }
    });
  }

  @override
  Widget build(BuildContext c) {
    final members = app.members;
    if (mem >= members.length) mem = 0;
    return PageScroll(
      title: 'Report Analyzer',
      desc: t('Understand your blood test results in simple Telugu.', 'మీ రక్త పరీక్ష ఫలితాలను సులభమైన తెలుగులో తెలుసుకోండి.'),
      children: [
        if (members.isEmpty)
          Empty(Icons.groups_2_outlined, 'Add a family member first to attach reports.', 'Okay', () {})
        else ...[
          Text('Report belongs to', style: TextStyle(fontSize: 13, color: muted(c))),
          const SizedBox(height: 8),
          Chips([for (final m in members) m.name], mem, (k) => setState(() => mem = k)),
          const SizedBox(height: 18),
        ],
        if (phase == 0) ...[
          Glass(
            onTap: pick,
            padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
            child: Column(children: [
              Container(width: 76, height: 76, decoration: BoxDecoration(shape: BoxShape.circle, color: C.teal.withOpacity(.13)), child: const Icon(Icons.upload_file_rounded, size: 34, color: C.teal)),
              const SizedBox(height: 16),
              const Text('Upload your blood test report to begin.', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
              const SizedBox(height: 6),
              Text('PDF only · tap to browse files', style: TextStyle(fontSize: 12.5, color: muted(c))),
            ]),
          ),
          const SizedBox(height: 14),
          Center(child: GBtn('Try a sample report', () {
            file = 'Sample_CBC_Report.pdf';
            run();
          }, ghost: true, icon: Icons.auto_awesome_outlined)),
        ],
        if (phase == 1)
          Glass(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [const Icon(Icons.description_outlined, color: C.teal), const SizedBox(width: 10), Expanded(child: Text(file ?? 'report.pdf', overflow: TextOverflow.ellipsis))]),
            const SizedBox(height: 18),
            ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: prog.clamp(0, 1).toDouble(), minHeight: 8, color: C.teal, backgroundColor: C.teal.withOpacity(.15))),
            const SizedBox(height: 10),
            Text(prog < .4 ? 'Reading the PDF…' : (prog < .8 ? 'Extracting values…' : 'Preparing simple explanations…'), style: TextStyle(fontSize: 13, color: muted(c))),
            const SizedBox(height: 14),
            GBtn('Cancel upload', () {
              tm?.cancel();
              setState(() => phase = 0);
            }, ghost: true),
          ])),
        if (phase == 2) ...[
          Glass(
              child: Row(children: [
            const Icon(Icons.check_circle_rounded, color: C.ok, size: 28),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Report analyzed', style: TextStyle(fontWeight: FontWeight.w600)), Text(file ?? '', style: TextStyle(fontSize: 12.5, color: muted(c)))])),
          ])),
          sec(c, 'Parameters'),
          for (var k = 0; k < _params.length; k++) Rise(delay: k * 120, child: Padding(padding: const EdgeInsets.only(bottom: 12), child: _card(c, _params[k]))),
          Text('Sample reference ranges for the demo. Verified ICMR ranges by age and gender will be loaded from the knowledge base.', style: TextStyle(fontSize: 11.5, color: muted(c))),
          sec(c, 'Summary'),
          Glass(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Overall summary', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            const Text('రవి గారూ, మీ హిమోగ్లోబిన్ తక్కువగా ఉంది, షుగర్ కొంచెం ఎక్కువగా ఉంది. మిగిలిన విలువలు సాధారణంగా ఉన్నాయి. దయచేసి డాక్టర్‌ను సంప్రదించండి.', style: TextStyle(height: 1.8)),
            const SizedBox(height: 14),
            const Text('Parameters requiring attention', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Wrap(spacing: 8, runSpacing: 8, children: [Pill('Hemoglobin', stColor(St.concern)), Pill('Fasting glucose', stColor(St.watch))]),
            const SizedBox(height: 14),
            const Text('Questions to discuss with a doctor', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text('• Could my low hemoglobin be explained by diet or another cause?\n• Do I need a repeat fasting glucose test?', style: TextStyle(height: 1.7, color: muted(c))),
          ])),
          const SizedBox(height: 14),
          Wrap(spacing: 10, runSpacing: 10, children: [
            GBtn('Save to Family Health Vault', () {
              if (app.members.isEmpty) return;
              app.set(() => app.members[mem].reports.insert(0, Report('CBC Blood Test', 'Blood test', 'Today', St.concern)));
              hOk();
              toast(c, 'Saved to ${app.members[mem].name}\'s vault');
            }, icon: Icons.save_alt_rounded),
            GBtn('Download summary', () => toast(c, 'Export will work once the backend is connected (demo).'), ghost: true, icon: Icons.download_rounded),
            GBtn('Analyze another', () => setState(() => phase = 0), ghost: true),
          ]),
        ],
        const SizedBox(height: 22),
        Text(disclaimer, textAlign: TextAlign.center, style: TextStyle(fontSize: 11, height: 1.5, color: muted(c))),
      ],
    );
  }

  Widget _card(BuildContext c, _P p) {
    final col = stColor(p.s);
    return Glass(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Expanded(child: Text(p.n, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16))), Pill(stLabel(p.s), col)]),
      const SizedBox(height: 8),
      Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Text(p.v, style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w300, letterSpacing: -1)),
        const SizedBox(width: 6),
        Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(p.u, style: TextStyle(color: muted(c)))),
      ]),
      Text('Reference range: ${p.r} ${p.u}', style: TextStyle(fontSize: 12.5, color: muted(c))),
      const SizedBox(height: 14),
      TweenAnimationBuilder<double>(
        tween: Tween(begin: .5, end: p.pos),
        duration: const Duration(milliseconds: 1200),
        curve: Curves.easeOutBack,
        builder: (_, v, __) => SizedBox(
          height: 14,
          child: Stack(alignment: Alignment.center, children: [
            Container(height: 5, decoration: BoxDecoration(color: C.teal.withOpacity(.14), borderRadius: BorderRadius.circular(5))),
            FractionallySizedBox(widthFactor: .4, child: Container(height: 5, decoration: BoxDecoration(color: C.ok.withOpacity(.4), borderRadius: BorderRadius.circular(5)))),
            Align(alignment: Alignment(-1 + 2 * v, 0), child: Container(width: 14, height: 14, decoration: BoxDecoration(color: col, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2.5), boxShadow: [BoxShadow(color: col.withOpacity(.5), blurRadius: 8)]))),
          ]),
        ),
      ),
      const SizedBox(height: 14),
      Text(p.te, style: const TextStyle(fontSize: 14.5, height: 1.8)),
    ]));
  }
}
