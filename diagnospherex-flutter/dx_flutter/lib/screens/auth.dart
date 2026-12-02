import 'package:flutter/material.dart';
import '../glass.dart';
import '../state.dart';
import '../theme.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _A();
}

class _A extends State<AuthScreen> {
  bool up = false, show = false, consent = false, terms = false;
  String? err;
  final f = GlobalKey<FormState>();
  final n = TextEditingController(), e = TextEditingController(), p = TextEditingController(), c = TextEditingController();

  void submit() {
    if (!f.currentState!.validate()) {
      tap(3);
      return;
    }
    if (up && !(consent && terms)) {
      tap(3);
      setState(() => err = 'Please accept the privacy consent and terms to continue.');
      return;
    }
    hOk();
    app.set(() {
      final local = e.text.trim().split('@').first;
      app.user = up ? n.text.trim() : (local.isEmpty ? 'User' : local[0].toUpperCase() + local.substring(1));
      app.email = e.text.trim();
      app.stage = 2;
    });
  }

  Widget field(String label, TextEditingController ctl, String? Function(String?) v, {bool pw = false, TextInputType? kb}) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: ctl,
        validator: v,
        keyboardType: kb,
        obscureText: pw && !show,
        decoration: InputDecoration(
            labelText: label,
            suffixIcon: pw ? IconButton(icon: Icon(show ? Icons.visibility_off_outlined : Icons.visibility_outlined), onPressed: () => setState(() => show = !show)) : null),
      ));

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: ListView(padding: const EdgeInsets.all(22), physics: const BouncingScrollPhysics(), children: [
                Align(alignment: Alignment.centerLeft, child: IconButton(onPressed: () => app.set(() => app.stage = 0), icon: const Icon(Icons.arrow_back_ios_new_rounded))),
                const Center(child: LiquidSphere(size: 110)),
                const SizedBox(height: 18),
                Text(up ? 'Create account' : 'Welcome back', textAlign: TextAlign.center, style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700, letterSpacing: -.8, color: ink(context))),
                const SizedBox(height: 6),
                Text(up ? 'Start organizing your family\'s health records.' : 'Sign in to your DiagnoSphereX account.', textAlign: TextAlign.center, style: TextStyle(color: muted(context))),
                const SizedBox(height: 24),
                Glass(
                    padding: const EdgeInsets.all(20),
                    child: Form(
                        key: f,
                        child: Column(children: [
                          if (up) field('Full name', n, (v) => (v == null || v.trim().length < 2) ? 'Please enter your full name' : null),
                          field('Email address', e, (v) => (v == null || !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim())) ? 'Enter a valid email address' : null, kb: TextInputType.emailAddress),
                          field('Password', p, (v) => (v == null || v.length < 8) ? 'Use at least 8 characters' : null, pw: true),
                          if (up) field('Confirm password', c, (v) => v != p.text ? 'Passwords do not match' : null, pw: true),
                          if (up) ...[
                            CheckboxListTile(value: consent, onChanged: (v) => setState(() => consent = v ?? false), contentPadding: EdgeInsets.zero, controlAffinity: ListTileControlAffinity.leading, title: const Text('I consent to DiagnoSphereX storing my health data to provide this service.', style: TextStyle(fontSize: 12.5))),
                            CheckboxListTile(value: terms, onChanged: (v) => setState(() => terms = v ?? false), contentPadding: EdgeInsets.zero, controlAffinity: ListTileControlAffinity.leading, title: const Text('I accept the Terms of Use and Privacy Policy.', style: TextStyle(fontSize: 12.5))),
                            if (err != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(err!, style: const TextStyle(color: C.rd, fontSize: 12.5))),
                          ],
                          const SizedBox(height: 14),
                          GBtn(up ? 'Create Account' : 'Sign In', submit, expand: true),
                          if (!up)
                            TextButton(onPressed: () => info(context, 'Forgot password', 'Password reset will be available when the secure backend is connected (demo).'), child: const Text('Forgot Password?')),
                        ]))),
                const SizedBox(height: 14),
                Center(child: TextButton(onPressed: () => setState(() => up = !up), child: Text(up ? 'Already have an account? Sign In' : 'New here? Create Account'))),
                Text(disclaimer, textAlign: TextAlign.center, style: TextStyle(fontSize: 11, height: 1.5, color: muted(context))),
              ]),
            ),
          ),
        ),
      );
}
