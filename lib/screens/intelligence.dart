import 'package:flutter/material.dart';
import '../glass.dart';
import '../state.dart';
import '../theme.dart';

class Intelligence extends StatelessWidget {
  Intelligence({super.key});
  @override Widget build(BuildContext c) {
    final total = app.members.fold<int>(0, (n, m) => n + m.reports.length);
    final watch = app.members.expand((m) => m.reports).where((r) => r.st != St.normal).length;
    return PageScroll(title: 'Instant Health Intelligence', desc: 'Bring information together to make medical records easier to understand.', children: [
      Glass(strong: true, radius: 28, padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Row(children: [Icon(Icons.auto_awesome_rounded, color: C.violet), SizedBox(width: 9), Text('Your information snapshot', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16))]), const SizedBox(height: 18), Row(children: [Expanded(child: _Metric(value: '${app.members.length}', label: 'Family profiles', color: C.teal)), const SizedBox(width: 10), Expanded(child: _Metric(value: '$total', label: 'Saved reports', color: C.violet)), const SizedBox(width: 10), Expanded(child: _Metric(value: '$watch', label: 'Needs review', color: C.am))]), const SizedBox(height: 14), Text('These counts summarize the sample records currently stored in this demo.', style: TextStyle(color: muted(c), fontSize: 11.5))])),
      sec(c, 'Ways to connect your health information'),
      _Insight(icon: Icons.timeline_rounded, title: 'Track changes over time', body: 'Compare results from different dates to prepare a timeline for your healthcare professional.'),
      _Insight(icon: Icons.link_rounded, title: 'See related information', body: 'Bring relevant reports and notes into one view so context is easier to find.'),
      _Insight(icon: Icons.question_answer_outlined, title: 'Prepare for your next visit', body: 'Create a concise list of questions based on values or terms you want your clinician to explain.'),
      sec(c, 'Important'),
      Glass(padding: const EdgeInsets.all(16), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const Icon(Icons.health_and_safety_outlined, color: C.teal), const SizedBox(width: 12), Expanded(child: Text('Insights are organizational aids, not medical conclusions. The demo does not infer disease, predict outcomes or replace professional review.', style: TextStyle(color: muted(c), height: 1.5, fontSize: 12.5)))])),
    ]);
  }
}
class _Metric extends StatelessWidget { const _Metric({required this.value, required this.label, required this.color}); final String value,label; final Color color; @override Widget build(BuildContext c) => Container(padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 8), decoration: BoxDecoration(color: color.withOpacity(.09), borderRadius: BorderRadius.circular(18), border: Border.all(color: color.withOpacity(.18))), child: Column(children: [Text(value, style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800, color: color)), const SizedBox(height: 4), Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 10.5, color: muted(c))) ])); }
class _Insight extends StatelessWidget { const _Insight({required this.icon, required this.title, required this.body}); final IconData icon; final String title,body; @override Widget build(BuildContext c) => Padding(padding: const EdgeInsets.only(bottom: 10), child: Glass(padding: const EdgeInsets.all(16), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Container(width: 42, height: 42, decoration: BoxDecoration(color: C.violet.withOpacity(.1), borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: C.violet)), const SizedBox(width: 13), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.w700)), const SizedBox(height: 5), Text(body, style: TextStyle(color: muted(c), height: 1.45, fontSize: 12.5))]))]))); }
