import 'models.dart';
import 'catalog.dart';

class _Pair {
  final double percent;
  final double obtained;
  final double total;
  const _Pair(this.percent, this.obtained, this.total);
}

class MeritResult {
  final Program program;
  final MeritFormula formula;
  final List<PartResult> parts;
  final List<String> errors;
  final List<String> issues;
  final double? aggregate;
  final double? interPercent;
  final double? testPercent;
  final bool backgroundOk;
  final bool testAccepted;
  final bool meetsMinimum;
  final String testId;

  const MeritResult({
    required this.program,
    required this.formula,
    required this.parts,
    required this.errors,
    required this.issues,
    required this.aggregate,
    required this.interPercent,
    required this.testPercent,
    required this.backgroundOk,
    required this.testAccepted,
    required this.meetsMinimum,
    required this.testId,
  });

  bool get eligible => errors.isEmpty && issues.isEmpty;
  double get testWeight => formula.components
      .firstWhere((c) => c.key == 'test', orElse: () => const FormulaComponent('test', 'Test', 0))
      .weight;

  List<EligibilityCheck> get checks {
    final out = <EligibilityCheck>[
      EligibilityCheck(
        interPercent == null
            ? 'Enter your Intermediate marks to check the minimum.'
            : 'Intermediate ${interPercent!.toStringAsFixed(1)}% ${meetsMinimum ? 'meets' : 'is below'} the ${program.minInter.toStringAsFixed(0)}% minimum.',
        interPercent != null && meetsMinimum ? EligibilityKind.ok : EligibilityKind.fail,
      ),
      EligibilityCheck(
        backgroundOk
            ? 'Academic background is listed for this programme.'
            : 'This academic background is not listed for this programme.',
        backgroundOk ? EligibilityKind.ok : EligibilityKind.fail,
      ),
    ];
    if (testWeight > 0) {
      out.add(EligibilityCheck(
        testAccepted
            ? '${Catalog.test(testId).short} route is supported for this programme.'
            : 'The selected entry test is not listed for this programme.',
        testAccepted ? EligibilityKind.ok : EligibilityKind.fail,
      ));
    } else {
      out.add(const EligibilityCheck('This formula does not require an entry test.', EligibilityKind.ok));
    }
    out.add(EligibilityCheck(
      'Confirm Intermediate subjects: ${program.subjects.join(', ')}.',
      EligibilityKind.info,
    ));
    return out;
  }
}

class MatchCategory {
  final String label;
  final String key;
  const MatchCategory(this.label, this.key);
}

class MeritEngine {
  static double? _parse(String value) {
    final text = value.trim();
    if (text.isEmpty) return null;
    return double.tryParse(text);
  }

  static List<String> basicMarkErrors(MeritInput input) {
    final errors = <String>[];
    void checkPair(String o, String t, String label) {
      final obtained = _parse(o);
      final total = _parse(t);
      if (obtained == null) errors.add('Enter your $label obtained marks.');
      if (total == null) errors.add('Enter your $label total marks.');
      if (obtained != null && total != null) {
        if (total <= 0) {
          errors.add('$label total marks must be greater than zero.');
        } else if (obtained < 0) {
          errors.add('$label obtained marks cannot be negative.');
        } else if (obtained > total) {
          errors.add('$label obtained marks cannot exceed total marks.');
        }
      }
    }

    checkPair(input.matricO, input.matricT, 'Matric');
    checkPair(input.interO, input.interT, 'Intermediate');
    checkPair(input.testO, input.testT, 'Entry test');
    return errors;
  }

  static MeritResult evaluate(Program program, MeritInput input) {
    final formula = Catalog.formula(program.formulaId);
    final errors = <String>[];
    final issues = <String>[];

    _Pair? pair(String o, String t, String label) {
      final obtained = _parse(o);
      final total = _parse(t);
      if (obtained == null) errors.add('Enter your $label obtained marks.');
      if (total == null) errors.add('Enter your $label total marks.');
      if (obtained == null || total == null) return null;
      if (total <= 0) {
        errors.add('$label total marks must be greater than zero.');
        return null;
      }
      if (obtained < 0) {
        errors.add('$label obtained marks cannot be negative.');
        return null;
      }
      if (obtained > total) {
        errors.add('$label obtained marks cannot exceed total marks.');
        return null;
      }
      return _Pair(obtained / total * 100, obtained, total);
    }

    final matric = pair(input.matricO, input.matricT, 'Matric');
    final inter = pair(input.interO, input.interT, 'Intermediate');
    final testWeight = formula.components
        .firstWhere((c) => c.key == 'test', orElse: () => const FormulaComponent('test', 'Test', 0))
        .weight;
    _Pair? test;
    var testAccepted = true;
    if (testWeight > 0) {
      if (program.tests.isEmpty) {
        testAccepted = false;
        issues.add('No entry-test route is configured for this programme.');
      } else if (!program.tests.contains(input.testId)) {
        testAccepted = false;
        issues.add('${Catalog.test(input.testId).short} is not listed as an accepted test for this programme.');
      }
      test = pair(input.testO, input.testT, Catalog.test(input.testId).short);
    }

    final interPercent = inter?.percent;
    final meetsMinimum = interPercent != null && interPercent >= program.minInter;
    final backgroundOk = program.backgrounds.contains(input.background);
    if (!backgroundOk) {
      issues.add('${input.background} is not listed as an accepted academic background for this programme.');
    }
    if (interPercent != null && !meetsMinimum) {
      issues.add('Intermediate ${interPercent.toStringAsFixed(1)}% is below this programme\'s ${program.minInter.toStringAsFixed(0)}% minimum.');
    }

    final parts = formula.components.map((c) {
      double? percent;
      if (c.key == 'matric') percent = matric?.percent;
      if (c.key == 'inter') percent = interPercent;
      if (c.key == 'test') percent = test?.percent;
      return PartResult(
        c.key,
        c.label,
        c.weight,
        percent,
        percent == null ? null : percent * c.weight / 100,
      );
    }).toList();

    double? aggregate;
    if (errors.isEmpty && formula.weightSum > 0) {
      final sum = parts.fold<double>(0, (s, p) => s + (p.contribution ?? 0));
      aggregate = (sum * 100).round() / 100;
    }

    return MeritResult(
      program: program,
      formula: formula,
      parts: parts,
      errors: errors,
      issues: issues,
      aggregate: aggregate,
      interPercent: interPercent,
      testPercent: test?.percent,
      backgroundOk: backgroundOk,
      testAccepted: testAccepted,
      meetsMinimum: meetsMinimum,
      testId: input.testId,
    );
  }

  static MatchCategory categorize(MeritResult result) {
    final closing = result.program.closing2025;
    if (closing == null || result.aggregate == null) {
      return const MatchCategory('Insufficient historical data', 'none');
    }
    final diff = result.aggregate! - closing;
    if (diff >= -1.5) return const MatchCategory('Historical merit appears within range', 'inRange');
    if (diff >= -7) return const MatchCategory('Historical merit appears competitive', 'competitive');
    return const MatchCategory('Meets basic eligibility', 'eligible');
  }

  static String weightsLabel(MeritFormula formula) => formula.components
      .where((c) => c.weight > 0)
      .map((c) => '${_componentName(c.key)} ${c.weight.toStringAsFixed(0)}%')
      .join(' · ');

  static String _componentName(String key) =>
      key == 'matric' ? 'Matric' : key == 'inter' ? 'Intermediate' : 'Test';
}

class FindOutcome {
  final List<MeritResult> results;
  final Map<String, int> excluded;
  final String? error;
  const FindOutcome({required this.results, required this.excluded, this.error});
  int get excludedTotal => excluded.values.fold(0, (a, b) => a + b);
}
