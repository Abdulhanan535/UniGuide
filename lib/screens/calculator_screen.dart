import 'package:flutter/material.dart';

import '../app_shell.dart';
import '../data/catalog.dart';
import '../data/engine.dart';
import '../data/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key, this.initialProgramId});
  final String? initialProgramId;

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final _matricO = TextEditingController();
  final _matricT = TextEditingController();
  final _interO = TextEditingController();
  final _interT = TextEditingController();
  final _testO = TextEditingController();
  final _testT = TextEditingController();

  String _background = 'Pre-Engineering';
  String _universityId = 'nust';
  String _programId = 'nust-cs';
  String _session = 'Fall 2027';
  String _testId = 'net';
  bool _ready = false;

  Program get _program => Catalog.program(_programId);
  MeritFormula get _formula => Catalog.formula(_program.formulaId);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    final app = AppScope.of(context);
    final initial = widget.initialProgramId == null ? Catalog.program('nust-cs') : Catalog.program(widget.initialProgramId!);
    _universityId = initial.universityId;
    _programId = initial.id;
    _background = initial.backgrounds.contains(app.profile.background) ? app.profile.background : initial.backgrounds.first;
    _testId = initial.tests.isEmpty ? '' : initial.tests.first;
    _session = initial.sessions.first;
    _matricO.text = app.profile.matricO;
    _matricT.text = app.profile.matricT;
    _interO.text = app.profile.interO;
    _interT.text = app.profile.interT;
    _testO.text = app.profile.testO;
    _testT.text = app.profile.testT;
    _ready = true;
  }

  @override
  void dispose() {
    _matricO.dispose();
    _matricT.dispose();
    _interO.dispose();
    _interT.dispose();
    _testO.dispose();
    _testT.dispose();
    super.dispose();
  }

  MeritInput _input() => MeritInput(
        background: _background,
        testId: _testId,
        matricO: _matricO.text,
        matricT: _matricT.text,
        interO: _interO.text,
        interT: _interT.text,
        testO: _testO.text,
        testT: _testT.text,
      );

  void _selectUniversity(String id) {
    final programs = Catalog.programsFor(id);
    if (programs.isEmpty) return;
    final next = programs.firstWhere((p) => p.backgrounds.contains(_background), orElse: () => programs.first);
    setState(() {
      _universityId = id;
      _programId = next.id;
      _testId = next.tests.isEmpty ? '' : next.tests.first;
      _session = next.sessions.first;
    });
  }

  void _selectProgram(String id) {
    final next = Catalog.program(id);
    setState(() {
      _programId = id;
      _session = next.sessions.first;
      _testId = next.tests.isEmpty ? '' : next.tests.first;
    });
  }

  void _selectBackground(String background) {
    setState(() {
      _background = background;
      final current = _program;
      if (!current.backgrounds.contains(background)) {
        final programs = Catalog.programsFor(_universityId);
        final next = programs.where((p) => p.backgrounds.contains(background)).toList();
        if (next.isNotEmpty) {
          _programId = next.first.id;
          _testId = next.first.tests.isEmpty ? '' : next.first.tests.first;
          _session = next.first.sessions.first;
        }
      }
    });
  }

  void _resetFromProfile() {
    final app = AppScope.of(context);
    setState(() {
      _matricO.text = app.profile.matricO;
      _matricT.text = app.profile.matricT;
      _interO.text = app.profile.interO;
      _interT.text = app.profile.interT;
      _testO.text = app.profile.testO;
      _testT.text = app.profile.testT;
      _selectBackground(app.profile.background);
    });
  }

  void _save(MeritResult result) {
    if (result.aggregate == null) return;
    final app = AppScope.of(context);
    app.saveCalculation(SavedCalculation(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      programId: _program.id,
      universityId: _universityId,
      session: _session,
      aggregate: result.aggregate!,
      date: DateTime.now().toIso8601String(),
      input: _input(),
    ));
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Calculation saved to your profile.')));
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) return const SizedBox.shrink();
    final programs = Catalog.programsFor(_universityId);
    if (!programs.any((p) => p.id == _programId)) {
      _programId = programs.first.id;
      _testId = programs.first.tests.isEmpty ? '' : programs.first.tests.first;
    }
    final program = _program;
    final result = MeritEngine.evaluate(program, _input());

    return AppScaffold(
      active: 'calculator',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PageHeader(
            title: 'Merit calculator',
            subtitle: 'Pick a university and programme, enter your marks and see the weighted aggregate using that programme\'s stored formula. Nothing is hardcoded.',
          ),
          LayoutBuilder(builder: (context, constraints) {
            final form = _CalcForm(
              background: _background,
              universityId: _universityId,
              programId: _programId,
              session: _session,
              testId: _testId,
              programs: programs,
              program: program,
              formula: _formula,
              matricO: _matricO,
              matricT: _matricT,
              interO: _interO,
              interT: _interT,
              testO: _testO,
              testT: _testT,
              onBackground: _selectBackground,
              onUniversity: _selectUniversity,
              onProgram: _selectProgram,
              onSession: (value) => setState(() => _session = value),
              onTest: (value) => setState(() => _testId = value),
              onChanged: () => setState(() {}),
              onReset: _resetFromProfile,
            );
            final resultCard = _ResultCard(
              result: result,
              session: _session,
              onSave: () => _save(result),
            );
            if (constraints.maxWidth < 960) {
              return Column(children: [form, const SizedBox(height: 16), resultCard]);
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 11, child: form),
                const SizedBox(width: 16),
                Expanded(flex: 9, child: resultCard),
              ],
            );
          }),
          const SizedBox(height: 16),
          DemoNote('This calculator estimates an aggregate from the demo formula. It does not decide admission. Eligibility also depends on subjects, documents, quota, campus and the university\'s final review.'),
        ],
      ),
    );
  }
}

class _CalcForm extends StatelessWidget {
  const _CalcForm({
    required this.background,
    required this.universityId,
    required this.programId,
    required this.session,
    required this.testId,
    required this.programs,
    required this.program,
    required this.formula,
    required this.matricO,
    required this.matricT,
    required this.interO,
    required this.interT,
    required this.testO,
    required this.testT,
    required this.onBackground,
    required this.onUniversity,
    required this.onProgram,
    required this.onSession,
    required this.onTest,
    required this.onChanged,
    required this.onReset,
  });

  final String background;
  final String universityId;
  final String programId;
  final String session;
  final String testId;
  final List<Program> programs;
  final Program program;
  final MeritFormula formula;
  final TextEditingController matricO;
  final TextEditingController matricT;
  final TextEditingController interO;
  final TextEditingController interT;
  final TextEditingController testO;
  final TextEditingController testT;
  final ValueChanged<String> onBackground;
  final ValueChanged<String> onUniversity;
  final ValueChanged<String> onProgram;
  final ValueChanged<String> onSession;
  final ValueChanged<String> onTest;
  final VoidCallback onChanged;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final testWeight = formula.components
        .firstWhere((c) => c.key == 'test', orElse: () => const FormulaComponent('test', 'Test', 0))
        .weight;
    final acceptedTests = program.tests.map(Catalog.test).toList();
    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(child: Text('Tell us about your results', style: context.texts.headlineSmall?.copyWith(fontSize: 17))),
            const SizedBox(width: 8),
            TextButton.icon(onPressed: onReset, icon: const Icon(Icons.refresh_rounded, size: 15), label: const Text('Profile marks')),
          ]),
          const SizedBox(height: 4),
          Text('Every input feeds the selected formula. Invalid marks are rejected before an aggregate is shown.', style: context.texts.bodySmall?.copyWith(fontSize: 11.2)),
          const SizedBox(height: 16),
          const _StepLabel(number: '01', title: 'Academic background'),
          _Picker(
            label: 'Your qualification',
            value: background,
            options: Catalog.backgrounds.map((b) => (b, b)).toList(),
            onChanged: onBackground,
          ),
          if (background == 'A-Level') ...[
            const SizedBox(height: 8),
            const DemoNote('Enter your IBCC equivalence marks, not raw O/A-Level grades. Raw grades are not automatically equivalent to Pakistani marks.', icon: Icons.school_outlined, tone: Brand.royal),
          ],
          const SizedBox(height: 16),
          const _StepLabel(number: '02', title: 'University & programme'),
          Row(children: [
            Expanded(
              child: _Picker(
                label: 'University',
                value: universityId,
                options: Catalog.universities.map((u) => (u.id, u.shortName)).toList(),
                onChanged: onUniversity,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _Picker(
                label: 'Admission session',
                value: program.sessions.contains(session) ? session : program.sessions.first,
                options: program.sessions.map((s) => (s, s)).toList(),
                onChanged: onSession,
              ),
            ),
          ]),
          const SizedBox(height: 10),
          _Picker(
            label: 'Programme',
            value: programId,
            options: programs.map((p) => (p.id, p.name)).toList(),
            onChanged: onProgram,
          ),
          const SizedBox(height: 8),
          Wrap(spacing: 5, runSpacing: 5, children: [
            Pill('Min ${program.minInter.toStringAsFixed(0)}%', color: Brand.teal),
            Pill(program.degree, color: context.muted),
            Pill('${pkr(program.fee)} / sem', color: Brand.amber),
          ]),
          const SizedBox(height: 16),
          const _StepLabel(number: '03', title: 'Academic marks'),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: PercentPairField(
                label: 'Matric / O-Level equivalence',
                obtained: matricO,
                total: matricT,
                obtainedKey: 'matricO',
                totalKey: 'matricT',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: PercentPairField(
                label: 'Intermediate / A-Level equivalence',
                obtained: interO,
                total: interT,
                obtainedKey: 'interO',
                totalKey: 'interT',
              ),
            ),
          ]),
          const SizedBox(height: 6),
          Text(
            background == 'A-Level'
                ? 'Use IBCC equivalence marks so the formula receives comparable percentage values.'
                : 'Use the total marks printed on your result card. Percentages are calculated automatically.',
            style: TextStyle(fontSize: 10.5, color: context.muted),
          ),
          const SizedBox(height: 16),
          const _StepLabel(number: '04', title: 'Entry test'),
          if (testWeight > 0 && acceptedTests.isNotEmpty) ...[
            _Picker(
              label: 'Accepted test for this programme',
              value: acceptedTests.any((t) => t.id == testId) ? testId : acceptedTests.first.id,
              options: acceptedTests.map((t) => (t.id, '${t.short} — ${t.name}')).toList(),
              onChanged: onTest,
            ),
            const SizedBox(height: 10),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: TextField(controller: testO, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Test obtained marks', hintText: 'e.g. 170'))),
              const Padding(padding: EdgeInsets.symmetric(horizontal: 7), child: Text('/', style: TextStyle(fontSize: 12))),
              Expanded(child: TextField(controller: testT, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Test total marks', hintText: 'e.g. 200'))),
            ]),
          ] else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: context.softSurface, borderRadius: BorderRadius.circular(11)),
              child: Text(
                testWeight == 0 ? 'This formula does not include an entry-test component.' : 'No test is listed for this programme.',
                style: context.texts.bodySmall?.copyWith(fontSize: 11.5),
              ),
            ),
          const SizedBox(height: 13),
          Text('Formula weights', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: 0.4, color: context.muted)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 5,
            runSpacing: 5,
            children: formula.components.map((c) => Pill('${c.key == 'matric' ? 'Matric' : c.key == 'inter' ? 'Inter' : 'Test'} ${c.weight.toStringAsFixed(0)}%', color: c.key == 'test' ? Brand.royal : c.key == 'inter' ? Brand.teal : Brand.amber)).toList(),
          ),
        ],
      ),
    );
  }
}

class _StepLabel extends StatelessWidget {
  const _StepLabel({required this.number, required this.title});
  final String number;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(children: [
        Container(
          width: 21,
          height: 21,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: context.scheme.primaryContainer, borderRadius: BorderRadius.circular(99)),
          child: Text(number, style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w800, color: context.scheme.primary)),
        ),
        const SizedBox(width: 7),
        Text(title.toUpperCase(), style: TextStyle(fontSize: 10.3, fontWeight: FontWeight.w800, letterSpacing: 0.7, color: context.muted)),
      ]),
    );
  }
}

class _Picker extends StatelessWidget {
  const _Picker({required this.label, required this.value, required this.options, required this.onChanged});
  final String label;
  final String value;
  final List<(String, String)> options;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final safeValue = options.any((o) => o.$1 == value) ? value : options.first.$1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 11.4, fontWeight: FontWeight.w600, color: context.muted)),
        const SizedBox(height: 5),
        Container(
          height: 44,
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(color: context.scheme.surface, border: Border.all(color: context.line), borderRadius: BorderRadius.circular(11)),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: safeValue,
              isExpanded: true,
              isDense: true,
              icon: Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: context.muted),
              style: TextStyle(fontSize: 12.3, color: context.scheme.onSurface),
              items: options
                  .map((option) => DropdownMenuItem(
                        value: option.$1,
                        child: Text(option.$2, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.3)),
                      ))
                  .toList(),
              onChanged: (next) {
                if (next != null) onChanged(next);
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.result, required this.session, required this.onSave});
  final MeritResult result;
  final String session;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final university = Catalog.university(result.program.universityId);
    final aggregate = result.aggregate;
    final hasErrors = result.errors.isNotEmpty;
    final statusColor = hasErrors ? Brand.red : result.eligible ? Brand.green : Brand.red;
    final statusText = hasErrors ? 'Complete the required marks' : result.eligible ? 'Eligible on entered criteria' : 'Not eligible yet';
    final closing = result.program.closing2025;
    final diff = aggregate != null && closing != null ? aggregate - closing : null;

    return Column(
      children: [
        AppCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _Gauge(value: aggregate),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('ESTIMATED AGGREGATE', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, letterSpacing: 0.8, color: context.scheme.primary)),
                        const SizedBox(height: 3),
                        Text(university.shortName, style: context.texts.titleLarge?.copyWith(fontSize: 17)),
                        Text('${result.program.name} · $session', style: context.texts.bodySmall?.copyWith(fontSize: 10.8), maxLines: 2, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 7),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(99)),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            Icon(hasErrors || !result.eligible ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded, size: 12, color: statusColor),
                            const SizedBox(width: 4),
                            Flexible(child: Text(statusText, style: TextStyle(fontSize: 9.8, fontWeight: FontWeight.w600, color: statusColor))),
                          ]),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(spacing: 5, runSpacing: 5, children: [
                Pill(result.formula.admissionRoute, color: context.muted),
                Pill('Verified ${shortDate(result.formula.verificationDate)}', color: context.muted),
              ]),
              const SizedBox(height: 16),
              ...result.parts.where((p) => p.weight > 0).map((part) => Padding(
                    padding: const EdgeInsets.only(bottom: 11),
                    child: Column(children: [
                      Row(children: [
                        Expanded(child: Text('${_component(part.key)} · ${part.weight.toStringAsFixed(0)}%', style: TextStyle(fontSize: 11, color: context.muted))),
                        Text('${one(part.contribution, 2)} / ${part.weight.toStringAsFixed(0)}', style: context.texts.titleSmall?.copyWith(fontSize: 11.5)),
                      ]),
                      const SizedBox(height: 5),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: (part.percent ?? 0) / 100,
                          minHeight: 7,
                          backgroundColor: context.softSurface,
                          color: part.key == 'inter' ? Brand.teal : part.key == 'test' ? Brand.royal : Brand.amber,
                        ),
                      ),
                    ]),
                  )),
              if (hasErrors) ...[
                const SizedBox(height: 4),
                ...result.errors.map((e) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Icon(Icons.close_rounded, size: 13, color: Brand.red),
                        const SizedBox(width: 5),
                        Expanded(child: Text(e, style: const TextStyle(fontSize: 10.8, color: Brand.red, height: 1.4))),
                      ]),
                    )),
              ],
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: context.scheme.surfaceContainerHighest.withValues(alpha: 0.6), border: Border.all(color: context.line), borderRadius: BorderRadius.circular(11)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Icon(Icons.calculate_outlined, size: 14, color: context.scheme.primary),
                      const SizedBox(width: 5),
                      Text('Formula breakdown', style: context.texts.titleSmall?.copyWith(fontSize: 11.5)),
                    ]),
                    const SizedBox(height: 6),
                    ...result.parts.where((p) => p.weight > 0).map((p) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Row(children: [
                            Expanded(child: Text('${_component(p.key)}: ${one(p.percent, 2)}% × ${p.weight.toStringAsFixed(0)}%', style: TextStyle(fontSize: 10.6, color: context.muted))),
                            Text(one(p.contribution, 2), style: const TextStyle(fontSize: 10.8, fontWeight: FontWeight.w600)),
                          ]),
                        )),
                    Divider(color: context.line),
                    Row(children: [
                      Expanded(child: Text('Final aggregate', style: TextStyle(fontSize: 10.8, color: context.muted))),
                      Text(aggregate == null ? '—' : '${one(aggregate, 2)}%', style: context.texts.titleSmall?.copyWith(fontSize: 11.5)),
                    ]),
                    if (closing != null) ...[
                      Row(children: [
                        Expanded(child: Text('Fall 2025 closing (illustrative)', style: TextStyle(fontSize: 10.6, color: context.muted))),
                        Text('${one(closing)}%', style: const TextStyle(fontSize: 10.8, fontWeight: FontWeight.w600)),
                      ]),
                      if (diff != null)
                        Row(children: [
                          Expanded(child: Text('Your estimate vs closing', style: TextStyle(fontSize: 10.6, color: context.muted))),
                          Text('${diff > 0 ? '+' : ''}${one(diff)}', style: TextStyle(fontSize: 10.8, fontWeight: FontWeight.w700, color: diff >= 0 ? Brand.green : Brand.red)),
                        ]),
                    ],
                    const SizedBox(height: 5),
                    Text(result.formula.note, style: TextStyle(fontSize: 9.6, height: 1.45, color: context.muted)),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              ...result.checks.map((check) {
                final color = check.kind == EligibilityKind.ok ? Brand.green : check.kind == EligibilityKind.fail ? Brand.red : Brand.amber;
                final icon = check.kind == EligibilityKind.ok ? Icons.check_circle_outline_rounded : check.kind == EligibilityKind.fail ? Icons.cancel_outlined : Icons.info_outline_rounded;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Icon(icon, size: 14, color: color),
                    const SizedBox(width: 6),
                    Expanded(child: Text(check.text, style: TextStyle(fontSize: 10.7, height: 1.45, color: check.kind == EligibilityKind.fail ? Brand.red : context.muted))),
                  ]),
                );
              }),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: aggregate == null ? null : onSave,
                  icon: const Icon(Icons.bookmark_add_outlined, size: 17),
                  label: const Text('Save calculation'),
                ),
              ),
              const SizedBox(height: 8),
              Row(children: [
                Icon(Icons.verified_outlined, size: 12, color: Brand.green),
                const SizedBox(width: 4),
                Expanded(child: Text('Source: ${result.formula.sourceUrl}', style: TextStyle(fontSize: 9.2, color: context.muted), maxLines: 1, overflow: TextOverflow.ellipsis)),
              ]),
            ],
          ),
        ),
        const SizedBox(height: 10),
        DemoNote('Estimate only. The university makes the final admission decision; historical closing merit is a reference, not a guarantee.'),
      ],
    );
  }

  String _component(String key) => key == 'matric' ? 'Matric' : key == 'inter' ? 'Intermediate' : 'Entry test';
}

class _Gauge extends StatelessWidget {
  const _Gauge({required this.value});
  final double? value;

  @override
  Widget build(BuildContext context) {
    final v = value;
    final color = v == null ? context.muted : v >= 80 ? Brand.green : v >= 60 ? Brand.royal : Brand.amber;
    return SizedBox(
      width: 108,
      height: 108,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: (v ?? 0) / 100),
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeOutCubic,
        builder: (context, animated, child) => Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 108,
              height: 108,
              child: CircularProgressIndicator(
                value: animated,
                strokeWidth: 8,
                backgroundColor: context.softSurface,
                color: color,
                strokeCap: StrokeCap.round,
              ),
            ),
            Column(mainAxisSize: MainAxisSize.min, children: [
              Text(v == null ? '—' : one(v), style: context.texts.headlineMedium?.copyWith(fontSize: 25)),
              Text('AGGREGATE', style: TextStyle(fontSize: 7.5, fontWeight: FontWeight.w700, letterSpacing: 0.6, color: context.muted)),
            ]),
          ],
        ),
      ),
    );
  }
}
