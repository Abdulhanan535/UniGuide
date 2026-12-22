import 'models.dart';
import 'seed_formulas.dart';
import 'seed_mcqs.dart';
import 'seed_programs.dart';
import 'seed_tests.dart';
import 'seed_universities.dart';
import 'seed_updates.dart';

class Catalog {
  static const String dataUpdated = '14 Dec 2026';
  static const List<String> categories = [
    'All', 'Computing', 'Engineering', 'Business', 'Medical', 'Sciences', 'Social Sciences',
  ];
  static const List<String> backgrounds = [
    'Pre-Engineering', 'Pre-Medical', 'ICS', 'FA', 'A-Level',
  ];
  static const List<String> cities = ['All', 'Islamabad', 'Rawalpindi / Islamabad'];
  static const List<String> universityTypes = ['All', 'Public', 'Private', 'Semi-government'];

  static final List<University> universities = seedUniversities;
  static final List<Program> programs = seedPrograms;
  static final List<EntryTest> tests = seedTests;
  static final List<McqTest> mcqTests = seedMcqTests;
  static final Map<String, MeritFormula> formulas = seedFormulas;
  static final List<AdmissionUpdate> updates = seedUpdates;

  static University university(String id) =>
      universities.firstWhere((u) => u.id == id, orElse: () => universities.first);

  static Program program(String id) =>
      programs.firstWhere((p) => p.id == id, orElse: () => programs.first);

  static Program? maybeProgram(String id) {
    for (final p in programs) {
      if (p.id == id) return p;
    }
    return null;
  }

  static MeritFormula formula(String id) =>
      formulas[id] ?? formulas.values.first;

  static EntryTest test(String id) =>
      tests.firstWhere((t) => t.id == id, orElse: () => tests.first);

  static EntryTest? maybeTest(String id) {
    for (final t in tests) {
      if (t.id == id) return t;
    }
    return null;
  }

  static McqTest? maybeMcqTest(String universityId) {
    for (final test in mcqTests) {
      if (test.universityId == universityId) return test;
    }
    return null;
  }

  static McqTest? mcqFor(String universityId) => maybeMcqTest(universityId);

  static List<Program> programsFor(String universityId) =>
      programs.where((p) => p.universityId == universityId).toList();

  static List<AdmissionUpdate> updatesFor(String universityId) =>
      updates.where((u) => u.universityId == universityId).toList();

  static List<AdmissionUpdate> get upcomingDeadlines {
    final list = updates.where((u) => u.deadline != null).toList()
      ..sort((a, b) => a.deadline!.compareTo(b.deadline!));
    return list;
  }

  static DateTime? parseDate(String? iso) {
    if (iso == null || iso.isEmpty) return null;
    return DateTime.tryParse(iso);
  }

  static int? daysUntil(String? iso) {
    final date = parseDate(iso);
    if (date == null) return null;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return date.difference(today).inDays;
  }

  static String formatDate(String? iso) {
    final d = parseDate(iso);
    if (d == null) return '—';
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }
}
