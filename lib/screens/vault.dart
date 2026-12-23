import 'package:flutter/material.dart';
import '../glass.dart';
import '../state.dart';
import '../theme.dart';

class Vault extends StatefulWidget { const Vault({super.key}); @override State<Vault> createState() => _VaultState(); }
class _VaultState extends State<Vault> {
  void addMember() {
    final name = TextEditingController(); final age = TextEditingController(); String relation = 'Family member';
    showDialog(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, refresh) => AlertDialog(
      backgroundColor: Theme.of(ctx).colorScheme.surface,
      title: const Text('Add family profile'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [TextField(controller: name, decoration: const InputDecoration(labelText: 'Full name')), const SizedBox(height: 10), TextField(controller: age, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Age')), const SizedBox(height: 10), DropdownButtonFormField<String>(value: relation, items: ['Family member','Father','Mother','Sibling','Child','Spouse'].map((x) => DropdownMenuItem(value: x, child: Text(x))).toList(), onChanged: (x) => refresh(() => relation = x ?? relation), decoration: const InputDecoration(labelText: 'Relationship'))]),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')), FilledButton(onPressed: () { final n = name.text.trim(); final a = int.tryParse(age.text.trim()); if (n.isEmpty || a == null || a < 0 || a > 120) { toast(context, 'Enter a valid name and age.'); return; } app.set(() => app.members.add(Member(n, a, 'Not specified', relation))); Navigator.pop(ctx); toast(context, 'Family profile added.'); }, child: const Text('Add'))],
    )));
  }
  @override Widget build(BuildContext c) => PageScroll(title: 'Family Health Vault', desc: 'A clear, organized home for the health records that matter to your family.', action: GCircleBtn(Icons.person_add_alt_1_rounded, addMember), children: [
    Glass(strong: true, padding: const EdgeInsets.all(18), child: Row(children: [Container(width: 54, height: 54, decoration: BoxDecoration(color: C.violet.withOpacity(.12), borderRadius: BorderRadius.circular(18)), child: const Icon(Icons.shield_moon_outlined, color: C.violet, size: 27)), const SizedBox(width: 14), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('${app.members.length} family profiles', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)), const SizedBox(height: 3), Text('Keep reports grouped by person', style: TextStyle(color: muted(c), fontSize: 12.5))]))])),
    sec(c, 'Family members'),
    if (app.members.isEmpty) Empty(Icons.groups_2_outlined, 'Add your first family profile to begin organizing records.', 'Add family member', addMember)
    else for (final m in app.members) Padding(padding: const EdgeInsets.only(bottom: 12), child: Glass(padding: const EdgeInsets.all(16), child: Column(children: [Row(children: [Avatar(m.name, size: 48), const SizedBox(width: 13), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(m.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5)), Text('${m.rel} · ${m.age} years', style: TextStyle(color: muted(c), fontSize: 12.5))])), Pill('${m.reports.length} records', C.teal)]), if (m.reports.isNotEmpty) ...[const SizedBox(height: 12), const Divider(height: 1), const SizedBox(height: 8), for (final r in m.reports) Padding(padding: const EdgeInsets.symmetric(vertical: 5), child: Row(children: [const Icon(Icons.description_outlined, size: 17, color: C.teal), const SizedBox(width: 9), Expanded(child: Text(r.name, style: const TextStyle(fontSize: 13))), Text(r.date, style: TextStyle(fontSize: 11.5, color: muted(c))) ]))] ]))),
    const SizedBox(height: 8), Text('Demo profiles are stored locally in the app state. Secure cloud storage and sharing require backend integration.', style: TextStyle(color: muted(c), fontSize: 11.5, height: 1.45)),
  ]);
}
