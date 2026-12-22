import 'package:flutter/material.dart';

import '../glass.dart';
import '../state.dart';
import '../theme.dart';

class SettingsPage extends StatelessWidget {
  SettingsPage({super.key});

  Widget row(
    BuildContext c,
    String title, {
    String? sub,
    Widget? trail,
    Widget? below,
    VoidCallback? onTap,
  }) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap == null
        ? null
        : () {
            tap(0);
            onTap();
          },
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 15)),
                if (sub != null)
                  Text(sub, style: TextStyle(fontSize: 12.5, color: muted(c))),
                if (below != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: below,
                  ),
              ],
            ),
          ),
          if (trail != null)
            trail
          else if (onTap != null)
            Icon(Icons.chevron_right_rounded, color: muted(c)),
        ],
      ),
    ),
  );

  Widget sw(bool v, void Function(bool) f) =>
      LiquidToggle(value: v, onChanged: (x) => app.set(() => f(x)));

  Widget grp(BuildContext c, String title, List<Widget> rows) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      sec(c, title),
      Glass(
        padding: EdgeInsets.zero,
        radius: 24,
        child: Column(
          children: [
            for (var k = 0; k < rows.length; k++) ...[
              if (k > 0) Divider(height: 1, color: muted(c).withOpacity(.15)),
              rows[k],
            ],
          ],
        ),
      ),
    ],
  );

  void confirm(BuildContext c, String title, String body, VoidCallback ok) =>
      showGlassDialog(
        c,
        title: title,
        body: body,
        actions: [
          const GDialogAction('Cancel'),
          GDialogAction(
            'Delete',
            danger: true,
            onTap: () {
              tap(3);
              ok();
            },
          ),
        ],
      );

  @override
  Widget build(BuildContext c) => PageScroll(
    title: 'Settings',
    desc: t(
      'Manage your account, privacy and preferences.',
      'మీ ఖాతా, గోప్యత మరియు ప్రాధాన్యతలను నిర్వహించండి.',
    ),
    children: [
      grp(c, 'General', [
        row(
          c,
          'Language',
          below: LiquidSegmented(
            const ['English', 'తెలుగు'],
            app.telugu ? 1 : 0,
            (k) => app.set(() => app.telugu = k == 1),
          ),
        ),
        row(
          c,
          'Theme',
          below: LiquidSegmented(
            const ['Light', 'Dark', 'System'],
            app.theme.index == 1 ? 0 : (app.theme == ThemeMode.dark ? 1 : 2),
            (k) => app.set(
              () => app.theme = [
                ThemeMode.light,
                ThemeMode.dark,
                ThemeMode.system,
              ][k],
            ),
          ),
        ),
        row(
          c,
          'Date format',
          sub: app.dateFmt,
          onTap: () => app.set(
            () => app.dateFmt = app.dateFmt == 'DD/MM/YYYY'
                ? 'MM/DD/YYYY'
                : 'DD/MM/YYYY',
          ),
        ),
      ]),
      grp(c, 'Liquid Glass', [
        row(
          c,
          'Clear lens effects',
          sub: 'Live refraction and prismatic edge reflections. Turn off to save battery on older phones.',
          trail: sw(app.liquid, (v) => app.liquid = v),
        ),
        row(
          c,
          'Tilt-reactive highlight',
          sub: 'The light on the glass edges follows your phone',
          trail: sw(app.tiltLight, (v) => app.tiltLight = v),
        ),
        row(
          c,
          'Reflection intensity',
          sub: app.glass < .34
              ? 'Subtle'
              : (app.glass > .66 ? 'Defined' : 'Balanced'),
          below: LiquidSlider(
            value: app.glass,
            onChanged: (v) => app.set(() => app.glass = v),
          ),
        ),
      ]),
      grp(c, 'Account', [
        row(c, 'Full name', sub: app.user),
        row(c, 'Email address', sub: app.email),
        row(
          c,
          'Change password',
          onTap: () => info(
            c,
            'Change password',
            'Available when the secure backend is connected (demo).',
          ),
        ),
        row(c, 'Sign out', onTap: () => app.set(() => app.stage = 0)),
      ]),
      grp(c, 'Family & Access', [
        row(
          c,
          'Manage family profiles',
          sub: 'Open Family Health Vault from the menu',
        ),
        for (final m in app.members)
          row(
            c,
            '${m.name} (${m.rel})',
            sub: 'Can view shared records',
            trail: sw(
              app.access[m.name] ?? true,
              (v) => app.access[m.name] = v,
            ),
          ),
      ]),
      grp(c, 'Privacy & Security', [
        row(
          c,
          'Biometric lock',
          sub: 'Fingerprint or Face ID where supported',
          trail: sw(app.bio, (v) => app.bio = v),
        ),
        row(
          c,
          'Authentication settings',
          onTap: () => info(
            c,
            'Authentication',
            'Secure login (JWT) will be connected with the backend (demo).',
          ),
        ),
        row(
          c,
          'Health data access history',
          onTap: () => info(
            c,
            'Access history',
            'Today 09:12 · Viewed Ravi · CBC Blood Test\nYesterday 18:40 · Uploaded Lakshmi · Thyroid Panel\n\nSample entries (demo).',
          ),
        ),
        row(
          c,
          'Active sessions',
          onTap: () =>
              info(c, 'Active sessions', 'This device · Active now (demo).'),
        ),
        row(
          c,
          'Export my data',
          onTap: () =>
              toast(c, 'Export will be available with the backend (demo).'),
        ),
        row(
          c,
          'Delete health records',
          onTap: () => confirm(
            c,
            'Delete all health records?',
            'This permanently removes every report from all family profiles.',
            () => app.set(() {
              for (final m in app.members) {
                m.reports.clear();
              }
            }),
          ),
        ),
        row(
          c,
          'Delete account',
          onTap: () => confirm(
            c,
            'Delete account?',
            'This permanently deletes your account and all data.',
            () => app.set(() {
              app.members.clear();
              app.stage = 0;
            }),
          ),
        ),
      ]),
      grp(c, 'Notifications', [
        row(
          c,
          'Report analysis completion',
          trail: sw(app.nReport, (v) => app.nReport = v),
        ),
        row(
          c,
          'Family health record updates',
          trail: sw(app.nFamily, (v) => app.nFamily = v),
        ),
        row(
          c,
          'Security notifications',
          trail: sw(app.nSecurity, (v) => app.nSecurity = v),
        ),
      ]),
      grp(c, 'About DiagnoSphereX', [
        row(c, 'Version', sub: '1.1.0 · MVP 1 demo · Liquid Glass UI'),
        row(
          c,
          'About the platform',
          onTap: () => info(
            c,
            'About',
            'DiagnoSphereX helps you understand medical reports, organize family health records and discover connections across documents. Decode. Diagnose. Deliver.',
          ),
        ),
        row(
          c,
          'Privacy policy',
          onTap: () => info(c, 'Privacy policy', 'Placeholder text (demo).'),
        ),
        row(
          c,
          'Terms of use',
          onTap: () => info(c, 'Terms of use', 'Placeholder text (demo).'),
        ),
        row(
          c,
          'Medical disclaimer',
          onTap: () => info(c, 'Medical disclaimer', disclaimer),
        ),
        row(c, 'Contact', sub: 'support@diagnospherex.example'),
      ]),
    ],
  );
}
