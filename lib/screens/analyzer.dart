import 'package:flutter/material.dart';
import '../glass.dart';
import '../state.dart';
import '../theme.dart';

class Analyzer extends StatefulWidget {
  const Analyzer({super.key});
  @override
  State<Analyzer> createState() => _AnalyzerState();
}

class _AnalyzerState extends State<Analyzer> {
  String? selected;
  bool analyzing = false;
  final notes = TextEditingController();
  @override
  void dispose() { notes.dispose(); super.dispose(); }

  Future<void> analyzeDemo() async {
    setState(() => analyzing = true);
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() => analyzing = false);
    toast(context, 'Demo analysis prepared. Connect your document-processing service for real results.');
  }

  @override
  Widget build(BuildContext c) => PageScroll(
    title: 'Report Analyzer',
    desc: 'Turn complex medical documents into clear, structured information.',
    children: [
      Glass(strong: true, radius: 28, padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Container(width: 48, height: 48, decoration: BoxDecoration(color: C.teal.withOpacity(.12), borderRadius: BorderRadius.circular(16)), child: const Icon(Icons.document_scanner_rounded, color: C.teal)), const SizedBox(width: 13), const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Upload a medical report', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)), SizedBox(height: 3), Text('PDF, JPG or PNG · Demo interface', style: TextStyle(fontSize: 12.5))]))]),
        const SizedBox(height: 18),
        InkWell(onTap: () => setState(() => selected = 'sample_blood_report.pdf'), borderRadius: BorderRadius.circular(22), child: Container(width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16), decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), color: C.cyan.withOpacity(.07), border: Border.all(color: C.teal.withOpacity(.28), style: BorderStyle.solid)), child: Column(children: [Icon(selected == null ? Icons.cloud_upload_outlined : Icons.description_rounded, size: 34, color: C.teal), const SizedBox(height: 10), Text(selected ?? 'Choose a document', style: const TextStyle(fontWeight: FontWeight.w700)), const SizedBox(height: 4), Text(selected == null ? 'Tap to select a sample document' : 'Sample selected · tap to change', style: TextStyle(color: muted(c), fontSize: 12))]))),
        const SizedBox(height: 16),
        TextField(controller: notes, minLines: 2, maxLines: 4, decoration: const InputDecoration(labelText: 'Optional context', hintText: 'Add a note about this report…', prefixIcon: Icon(Icons.notes_rounded))),
        const SizedBox(height: 16),
        SizedBox(width: double.infinity, child: GBtn(analyzing ? 'Preparing…' : 'Analyze report', analyzing ? () {} : analyzeDemo, icon: Icons.auto_awesome_rounded)),
      ])),
      sec(c, 'What the analyzer organizes'),
      _Feature(icon: Icons.fact_check_outlined, title: 'Extracted parameters', body: 'Test names, values, units and reference ranges in a structured view.'),
      _Feature(icon: Icons.compare_arrows_rounded, title: 'Reference-range context', body: 'Highlights values that may need a closer look without claiming a diagnosis.'),
      _Feature(icon: Icons.menu_book_rounded, title: 'Plain-language explanation', body: 'Understand terminology and prepare better questions for your clinician.'),
      const SizedBox(height: 12), Text(disclaimer, textAlign: TextAlign.center, style: TextStyle(color: muted(c), fontSize: 11, height: 1.5)),
    ],
  );
}

class _Feature extends StatelessWidget {
  const _Feature({required this.icon, required this.title, required this.body});
  final IconData icon; final String title, body;
  @override Widget build(BuildContext c) => Padding(padding: const EdgeInsets.only(bottom: 10), child: Glass(padding: const EdgeInsets.all(16), child: Row(children: [Icon(icon, color: C.teal, size: 24), const SizedBox(width: 13), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.w700)), const SizedBox(height: 4), Text(body, style: TextStyle(color: muted(c), height: 1.4, fontSize: 12.5))]))])));
}
