import 'package:flutter/material.dart';

enum St { normal, watch, concern }

class Report {
  Report(this.name, this.type, this.date, this.st);
  final String name, type, date;
  final St st;
}

class Member {
  Member(this.name, this.age, this.gender, this.rel, [List<Report>? r]) : reports = r ?? [];
  String name, gender, rel;
  int age;
  final List<Report> reports;
}

class AppState extends ChangeNotifier {
  int stage = 0; // 0 welcome, 1 auth, 2 app
  String user = 'Tharun', email = 'you@example.com', dateFmt = 'DD/MM/YYYY';
  ThemeMode theme = ThemeMode.light;
  bool telugu = false, bio = true, nReport = true, nFamily = true, nSecurity = true;
  // Liquid Glass settings (port of Convx's glass preferences)
  bool liquid = true; // false = cheap solid cards, no backdrop blur (for low-end phones)
  bool tiltLight = true; // specular highlight follows device tilt
  double glass = .5; // glass intensity 0..1
  // Live design tuner (web preview panel); 1.0 = the designed look
  double blurK = 1, radiusK = 1, satK = 1;
  int device = 0; // web preview: 0 phone, 1 small phone, 2 tablet
  final Map<String, bool> access = {};
  final List<Member> members = [
    Member('Ravi', 58, 'Male', 'Father', [
      Report('CBC Blood Test', 'Blood test', '12 Nov 2026', St.concern),
      Report('Lipid Profile', 'Blood test', '02 Aug 2026', St.watch),
    ]),
    Member('Lakshmi', 54, 'Female', 'Mother', [Report('Thyroid Panel', 'Blood test', '28 Oct 2026', St.watch)]),
    Member('Anu', 21, 'Female', 'Sister'),
  ];
  void set(VoidCallback f) {
    f();
    notifyListeners();
  }
}

final app = AppState();
String t(String en, String te) => app.telugu ? te : en;
