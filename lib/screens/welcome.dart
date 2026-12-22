import 'package:flutter/material.dart';

import '../glass.dart';
import '../state.dart';
import '../theme.dart';

class Welcome extends StatefulWidget {
  const Welcome({super.key});
  @override
  State<Welcome> createState() => _W();
}

class _W extends State<Welcome> {
  final fKey = GlobalKey();
  final sc = ScrollController();
  static const feats = [
    (
      Icons.description_outlined,
      'Report Analyzer & Simplifier',
      'Upload your blood test report and understand every medical parameter in simple Telugu.',
    ),
    (
      Icons.groups_2_outlined,
      'Family Health Vault',
      'Keep your family\'s medical reports, health profiles, and report history organized in one secure place.',
    ),
    (
      Icons.hub_outlined,
      'Instant Health Intelligence',
      'Analyze multiple medical documents together and understand the connections between your health information.',
    ),
  ];
  static const steps = [
    'Upload your medical documents.',
    'DiagnoSphereX extracts and organizes the information.',
    'AI analyzes the medical information and identifies relevant connections.',
    'Receive a clear summary to help you understand your health information and prepare for a doctor visit.',
  ];
  static const secList = [
    'Encrypted health records',
    'Secure authentication',
    'Family member access controls',
    'Access history',
    'User-controlled data deletion',
  ];

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              controller: sc,
              padding: const EdgeInsets.fromLTRB(22, 10, 22, 40),
              physics: const BouncingScrollPhysics(),
              children: [
                Row(
                  children: [
                    const Spacer(),
                    GBtn(
                      'Sign In',
                      () => app.set(() => app.stage = 1),
                      ghost: true,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const LiquidIntro(),
                Center(
                  child: RichText(
                    text: TextSpan(
                      style: TextStyle(
                        fontSize: 22,
                        letterSpacing: 3,
                        color: ink(context),
                        fontWeight: FontWeight.w300,
                      ),
                      children: const [
                        TextSpan(text: 'Diagno'),
                        TextSpan(
                          text: 'Sphere',
                          style: TextStyle(
                            color: C.violet,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextSpan(text: 'X'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Center(
                  child: Text(
                    'Decode. Diagnose. Deliver.',
                    style: TextStyle(
                      fontSize: 12,
                      letterSpacing: 2,
                      color: muted(context),
                    ),
                  ),
                ),
                const SizedBox(height: 34),
                Rise(
                  delay: 350,
                  child: Text(
                    'Your Health Reports.\nFinally, Understood.',
                    style: TextStyle(
                      fontSize: w > 400 ? 40 : 34,
                      height: 1.1,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -1.4,
                      color: ink(context),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Rise(
                  delay: 450,
                  child: Text(
                    'Understand your medical reports, organize your family\'s health records, and discover meaningful insights across your medical documents — all in one intelligent health platform.',
                    style: TextStyle(
                      fontSize: 15.5,
                      height: 1.6,
                      color: muted(context),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Rise(
                  delay: 550,
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      GBtn(
                        'Get Started',
                        () => app.set(() => app.stage = 1),
                        icon: Icons.arrow_forward_rounded,
                      ),
                      GBtn(
                        'Explore Features',
                        () => sc.animateTo(
                          sc.offset + 640,
                          duration: const Duration(milliseconds: 700),
                          curve: Curves.easeOutCubic,
                        ),
                        ghost: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 26),
                Rise(
                  delay: 650,
                  child: Glass(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        for (final s in const [
                          'Understand medical reports in simple Telugu.',
                          'Keep your family\'s health records organized.',
                          'Connect information across multiple medical documents.',
                        ])
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.check_circle_rounded,
                                  color: C.teal,
                                  size: 20,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    s,
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                Container(key: fKey),
                sec(context, 'Everything in one place'),
                for (final f in feats)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Glass(
                      onTap: () => info(context, f.$2, f.$3),
                      child: Row(
                        children: [
                          LiquidPane(
                            radius: 18,
                            blur: 0,
                            shadow: false,
                            gradient: LinearGradient(
                              colors: [
                                C.cyan.withOpacity(.14),
                                C.violet.withOpacity(.10),
                              ],
                            ),
                            child: SizedBox(
                              width: 52,
                              height: 52,
                              child: Icon(f.$1, color: ink(context)),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  f.$2,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15.5,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  f.$3,
                                  style: TextStyle(
                                    fontSize: 13,
                                    height: 1.5,
                                    color: muted(context),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'Learn More',
                                  style: TextStyle(
                                    color: C.teal,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                sec(context, 'How it works'),
                for (var k = 0; k < steps.length; k++)
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Column(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: [
                                    C.cyan.withOpacity(.14),
                                    C.violet.withOpacity(.10),
                                  ],
                                ),
                                border: Border.all(
                                  color: Colors.white.withOpacity(.48),
                                ),
                              ),
                              child: Text(
                                '${k + 1}',
                                style: TextStyle(
                                  color: ink(context),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            if (k < 3)
                              Expanded(
                                child: Container(
                                  width: 2,
                                  color: C.teal.withOpacity(.3),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 22, top: 5),
                            child: Text(
                              steps[k],
                              style: const TextStyle(
                                fontSize: 14.5,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                sec(context, 'Your Health Data Deserves Privacy.'),
                Glass(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final s in secList)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.lock_outline_rounded,
                                size: 19,
                                color: C.violet,
                              ),
                              const SizedBox(width: 12),
                              Text(s),
                            ],
                          ),
                        ),
                      const SizedBox(height: 10),
                      Text(
                        'Demo build: these are design targets. None are active until verified and implemented.',
                        style: TextStyle(fontSize: 11.5, color: muted(context)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 34),
                Center(
                  child: Text(
                    'Understand More. Worry Less.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -.8,
                      color: ink(context),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Center(
                  child: Text(
                    'Take control of your medical information with a smarter, simpler way to understand your health.',
                    textAlign: TextAlign.center,
                    style: TextStyle(height: 1.6, color: muted(context)),
                  ),
                ),
                const SizedBox(height: 18),
                GBtn(
                  'Start with DiagnoSphereX',
                  () => app.set(() => app.stage = 1),
                  expand: true,
                ),
                const SizedBox(height: 26),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 16,
                  children: [
                    for (final s in const [
                      'Product',
                      'Features',
                      'Privacy',
                      'Terms',
                      'Contact',
                      'Medical Disclaimer',
                    ])
                      GestureDetector(
                        onTap: () => info(
                          context,
                          s,
                          s == 'Medical Disclaimer'
                              ? disclaimer
                              : '$s page (demo).',
                        ),
                        child: Text(
                          s,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: muted(context),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  disclaimer,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.5,
                    color: muted(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
