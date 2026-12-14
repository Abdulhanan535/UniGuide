import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app_shell.dart';
import '../data/catalog.dart';
import '../data/engine.dart';
import '../data/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class FindScreen extends StatefulWidget {
  const FindScreen({super.key});

  @override
  State<FindScreen> createState() => _FindScreenState();
}

class _FindScreenState extends State<FindScreen> {
  final _matricO = TextEditingController();
  final _matricT = TextEditingController();
  final _interO = TextEditingController();
  final _interT = TextEditingController();
  final _testO = TextEditingController();
  final _testT = TextEditingController();

  String _background = 'Pre-Engineering';
  String _testId = 'net';
  bool _ready = false;
  bool _showAll = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    final profile = AppScope.of(context).profile;
    _background = profile.background;
    _testId = profile.testId;
    _matricO.text = profile.matricO;
    _matricT.text = profile.matricT;
    _interO.text = profile.interO;
    _interT.text = profile.interT;
    _testO.text = profile.testO;
    _testT.text = profile.testT;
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

  List<MeritResult> get _evaluated =>
      Catalog.programs.map((program) => MeritEngine.evaluate(program, _input())).toList();

  bool _clear(MeritResult result) =>
      result.errors.isEmpty &&
      result.aggregate != null &&
      result.backgroundOk &&
      result.meetsMinimum &&
      result.testAccepted;

  @override
  Widget build(BuildContext context) {
    if (!_ready) return const SizedBox.shrink();
    final all = _evaluated;
    final eligible = all.where(_clear).toList();
    final excluded = all.where((r) => !_clear(r)).toList();
    final inRange = eligible.where((r) => MeritEngine.categorize(r).key == 'inRange').toList();
    final competitive = eligible.where((r) => MeritEngine.categorize(r).key == 'competitive').toList();
    final eligibleOnly = eligible.where((r) => !const ['inRange', 'competitive'].contains(MeritEngine.categorize(r).key)).toList();

    final basicErrors = MeritEngine.basicMarkErrors(_input());

    return AppScaffold(
      active: 'find',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PageHeader(
            title: 'Find universities by your marks',
            subtitle:
                'Compare your estimate against every programme in the demo catalogue. Each result applies that programme\'s own formula, then checks eligibility before ranking against historical closing merit.',
          ),
          LayoutBuilder(builder: (context, constraints) {
            final form = _FindForm(
              background: _background,
              testId: _testId,
              matricO: _matricO,
              matricT: _matricT,
              interO: _interO,
              interT: _interT,
              testO: _testO,
              testT: _testT,
              onBackground: (value) => setState(() => _background = value),
              onTest: (value) => setState(() => _testId = value),
              onChanged: () => setState(() {}),
              onProfile: () {
                final profile = AppScope.of(context).profile;
                setState(() {
                  _background = profile.background;
                  _testId = profile.testId;
                  _matricO.text = profile.matricO;
                  _matricT.text = profile.matricT;
                  _interO.text = profile.interO;
                  _interT.text = profile.interT;
                  _testO.text = profile.testO;
                  _testT.text = profile.testT;
                });
              },
            );

            final summary = _Summary(
              withinRange: inRange.length,
              competitive: competitive.length,
              eligibilityOnly: eligibleOnly.length,
              excluded: excluded.length,
            );

            return Column(
              children: [
                if (constraints.maxWidth >= 900)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 10, child: form),
                      const SizedBox(width: 16),
                      Expanded(flex: 9, child: summary),
                    ],
                  )
                else ...[
                  form,
                  const SizedBox(height: 14),
                  summary,
                ],
              ],
            );
          }),
          if (basicErrors.isNotEmpty) ...[
            const SizedBox(height: 14),
            DemoNote(basicErrors.first, icon: Icons.error_outline_rounded, tone: Brand.red),
          ],
          const SizedBox(height: 24),
          if (basicErrors.isEmpty) ...[
            _ResultSection(
              title: 'Historical merit appears within range',
              subtitle: 'Your estimate is at or above the Fall 2025 closing estimate by less than 1.5 points, or above it.',
              tone: Brand.green,
              icon: Icons.check_circle_outline_rounded,
              results: inRange,
            ),
            _ResultSection(
              title: 'Historical merit appears competitive',
              subtitle: 'Your estimate is within 7 points below the Fall 2025 closing estimate. These are stretch options.',
              tone: Brand.amber,
              icon: Icons.trending_up_rounded,
              results: competitive,
            ),
            _ResultSection(
              title: 'Meets basic eligibility',
              subtitle: 'You clear the minimum percentage, subject background and test route, but historical merit data is limited or your estimate is further below the reference.',
              tone: Brand.royal,
              icon: Icons.info_outline_rounded,
              results: eligibleOnly,
            ),
            if (_showAll)
              _ResultSection(
                title: 'Not eligible on current inputs',
                subtitle: 'Eligibility is checked before merit. Fixing the flagged requirement is the first step, regardless of aggregate.',
                tone: Brand.red,
                icon: Icons.cancel_outlined,
                results: excluded,
              ),
            if (excluded.isNotEmpty)
              Center(
                child: TextButton.icon(
                  onPressed: () => setState(() => _showAll = !_showAll),
                  icon: Icon(_showAll ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 16),
                  label: Text(_showAll ? 'Hide ineligible programmes' : 'Show ${excluded.length} ineligible programmes'),
                ),
              ),
          ],
          const SizedBox(height: 20),
          DemoNote(
            'Matching uses illustrative historical closing values, not current merit. A "within range" label is not an admission guarantee — seats, quotas, campus and documents all matter.',
          ),
        ],
      ),
    );
  }
}

class _FindForm extends StatelessWidget {
  const _FindForm({
    required this.background,
    required this.testId,
    required this.matricO,
    required this.matricT,
    required this.interO,
    required this.interT,
    required this.testO,
    required this.testT,
    required this.onBackground,
    required this.onTest,
    required this.onChanged,
    required this.onProfile,
  });

  final String background;
  final String testId;
  final TextEditingController matricO;
  final TextEditingController matricT;
  final TextEditingController interO;
  final TextEditingController interT;
  final TextEditingController testO;
  final TextEditingController testT;
  final ValueChanged<String> onBackground;
  final ValueChanged<String> onTest;
  final VoidCallback onChanged;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(child: Text('Your academic record', style: context.texts.headlineSmall?.copyWith(fontSize: 17))),
            const SizedBox(width: 8),
            TextButton.icon(onPressed: onProfile, icon: const Icon(Icons.person_outline_rounded, size: 15), label: const Text('Use profile')),
          ]),
          const SizedBox(height: 4),
          Text('Marks are entered as obtained / total. Empty or invalid fields are highlighted before matching.', style: context.texts.bodySmall?.copyWith(fontSize: 11.2)),
          const SizedBox(height: 14),
          _Select(
            label: 'Academic background',
            value: background,
            options: Catalog.backgrounds,
            display: (value) => value,
            onChanged: onBackground,
          ),
          const SizedBox(height: 10),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: PercentPairField(label: 'Matric / O-Level equivalence', obtained: matricO, total: matricT, obtainedKey: 'f-matricO', totalKey: 'f-matricT')),
            const SizedBox(width: 10),
            Expanded(child: PercentPairField(label: 'Intermediate / A-Level equivalence', obtained: interO, total: interT, obtainedKey: 'f-interO', totalKey: 'f-interT')),
          ]),
          const SizedBox(height: 10),
          _Select(
            label: 'Entry test',
            value: testId,
            options: Catalog.tests.map((t) => t.id).toList(),
            display: (value) => '${Catalog.test(value).short} — ${Catalog.test(value).name}',
            onChanged: onTest,
          ),
          const SizedBox(height: 10),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: TextField(controller: testO, onChanged: (_) => onChanged(), keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Test obtained marks', hintText: 'e.g. 170'))),
            const Padding(padding: EdgeInsets.symmetric(horizontal: 7), child: Text('/', style: TextStyle(fontSize: 12))),
            Expanded(child: TextField(controller: testT, onChanged: (_) => onChanged(), keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Test total marks', hintText: 'e.g. 200'))),
          ]),
          const SizedBox(height: 9),
          Text(
            background == 'A-Level'
                ? 'Use IBCC equivalence marks so A-Level results are comparable with the Pakistani percentage formulas.'
                : 'Results update as you type. Only programmes that accept this test are matched against historical merit.',
            style: TextStyle(fontSize: 10.4, height: 1.4, color: context.muted),
          ),
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.withinRange, required this.competitive, required this.eligibilityOnly, required this.excluded});

  final int withinRange;
  final int competitive;
  final int eligibilityOnly;
  final int excluded;

  @override
  Widget build(BuildContext context) {
    final rows = [
      ('Within range', withinRange, Brand.green, 'Your estimate sits at or above the historical reference.'),
      ('Competitive', competitive, Brand.amber, 'Within 7 points below the reference — possible with margin.'),
      ('Eligible only', eligibilityOnly, Brand.royal, 'Basic eligibility met; historical comparison is limited.'),
      ('Not eligible', excluded, Brand.red, 'Fix a requirement before counting on a merit comparison.'),
    ];
    return Column(
      children: [
        AppCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Match summary', style: context.texts.headlineSmall?.copyWith(fontSize: 17)),
              const SizedBox(height: 3),
              Text('Across ${Catalog.programs.length} demo programmes', style: context.texts.bodySmall?.copyWith(fontSize: 10.8)),
              const SizedBox(height: 14),
              ...rows.map((row) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: row.$3.withValues(alpha: context.isDark ? 0.16 : 0.09), borderRadius: BorderRadius.circular(11)),
                          child: Text('${row.$2}', style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 16, fontWeight: FontWeight.w800, color: row.$3)),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(row.$1, style: context.texts.titleSmall?.copyWith(fontSize: 12.5)),
                            Text(row.$4, style: context.texts.bodySmall?.copyWith(fontSize: 10.5, height: 1.45)),
                          ]),
                        ),
                      ],
                    ),
                  )),
            ],
          ),
        ),
        const SizedBox(height: 12),
        DemoNote('Historical references are illustrative. Use the official merit lists published by each university.', tone: Brand.amber),
      ],
    );
  }
}

class _ResultSection extends StatelessWidget {
  const _ResultSection({
    required this.title,
    required this.subtitle,
    required this.tone,
    required this.icon,
    required this.results,
  });

  final String title;
  final String subtitle;
  final Color tone;
  final IconData icon;
  final List<MeritResult> results;

  @override
  Widget build(BuildContext context) {
    if (results.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, size: 18, color: tone),
            const SizedBox(width: 7),
            Expanded(child: Text(title, style: context.texts.headlineSmall?.copyWith(fontSize: 18))),
            Pill('${results.length}', color: tone, filled: true),
          ]),
          const SizedBox(height: 3),
          Padding(
            padding: const EdgeInsets.only(left: 25, bottom: 10),
            child: Text(subtitle, style: context.texts.bodySmall?.copyWith(fontSize: 11.2)),
          ),
          GridWrap(
            minWidth: 300,
            maxColumns: 3,
            children: results.map((result) => _MatchCard(result: result, tone: tone)).toList(),
          ),
        ],
      ),
    );
  }
}

class _MatchCard extends StatelessWidget {
  const _MatchCard({required this.result, required this.tone});

  final MeritResult result;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    final program = result.program;
    final university = Catalog.university(program.universityId);
    final closing = program.closing2025;
    final diff = result.aggregate != null && closing != null ? result.aggregate! - closing : null;
    return AppCard(
      padding: const EdgeInsets.all(15),
      onTap: () => context.go('/program/${program.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Monogram(university, size: 38),
              const SizedBox(width: 9),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(program.name, style: context.texts.titleSmall?.copyWith(fontSize: 12.5, height: 1.3), maxLines: 2, overflow: TextOverflow.ellipsis),
                  Text(university.shortName, style: TextStyle(fontSize: 10.2, color: context.muted)),
                ]),
              ),
              const Icon(Icons.chevron_right_rounded, size: 17),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('${one(result.aggregate, 2)}%', style: context.texts.headlineSmall?.copyWith(fontSize: 23, color: tone)),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Text('estimate', style: TextStyle(fontSize: 9.4, color: context.muted), maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              if (diff != null)
                Pill(
                  '${diff >= 0 ? '+' : ''}${one(diff)} vs 2025',
                  color: diff >= 0 ? Brand.green : diff >= -7 ? Brand.amber : Brand.red,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(spacing: 5, runSpacing: 5, children: [
            Pill(program.category, color: Brand.royal),
            Pill('Min ${program.minInter.toStringAsFixed(0)}%', color: context.muted),
            Pill(program.tests.isEmpty ? 'No test' : Catalog.test(result.testId).short, color: Brand.teal),
          ]),
          const SizedBox(height: 10),
          Divider(color: context.line),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
              child: Text(
                program.closing2025 == null ? 'No historical data' : '2025 closing ${one(closing)}%',
                style: TextStyle(fontSize: 9.8, color: context.muted),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Text('Details', style: TextStyle(fontSize: 10.4, fontWeight: FontWeight.w600, color: context.scheme.primary)),
          ]),
        ],
      ),
    );
  }
}

class _Select extends StatelessWidget {
  const _Select({required this.label, required this.value, required this.options, required this.display, required this.onChanged});

  final String label;
  final String value;
  final List<String> options;
  final String Function(String) display;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final safe = options.contains(value) ? value : options.first;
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
              value: safe,
              isExpanded: true,
              isDense: true,
              icon: Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: context.muted),
              style: TextStyle(fontSize: 12.3, color: context.scheme.onSurface),
              items: options
                  .map((option) => DropdownMenuItem(
                        value: option,
                        child: Text(display(option), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.3)),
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
