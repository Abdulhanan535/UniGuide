import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app_shell.dart';
import '../data/catalog.dart';
import '../data/models.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class ProgramDetailScreen extends StatelessWidget {
  const ProgramDetailScreen({super.key, required this.programId});
  final String programId;

  @override
  Widget build(BuildContext context) {
    final program = Catalog.program(programId);
    final university = Catalog.university(program.universityId);
    final formula = Catalog.formula(program.formulaId);

    return AppScaffold(
      active: 'programs',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 5,
            children: [
              TextButton(onPressed: () => context.go('/programs'), child: const Text('Programmes')),
              Icon(Icons.chevron_right_rounded, size: 15, color: context.muted),
              InkWell(
                onTap: () => context.go('/university/${university.id}'),
                child: Text(university.shortName, style: TextStyle(fontSize: 11.8, color: context.scheme.primary)),
              ),
              Icon(Icons.chevron_right_rounded, size: 15, color: context.muted),
              Text(program.name, style: TextStyle(fontSize: 11.8, color: context.muted)),
            ],
          ),
          const SizedBox(height: 6),
          _ProgramHero(program: program, university: university),
          const SizedBox(height: 16),
          LayoutBuilder(builder: (context, constraints) {
            final main = Column(
              children: [
                _About(program: program),
                const SizedBox(height: 13),
                _Eligibility(program: program),
                const SizedBox(height: 13),
                _Tests(program: program),
                const SizedBox(height: 13),
                _Formula(program: program, formula: formula),
                const SizedBox(height: 13),
                _Historical(program: program, university: university),
                const SizedBox(height: 24),
                SectionHeader(title: 'Similar programmes', subtitle: 'Same discipline in the demo catalogue', actionLabel: 'All programmes', onAction: () => context.go('/programs')),
                GridWrap(
                  minWidth: 270,
                  maxColumns: 3,
                  children: Catalog.programs
                      .where((p) => p.category == program.category && p.id != program.id)
                      .take(3)
                      .map((program) => ProgramCard(program: program))
                      .toList(),
                ),
              ],
            );
            final side = Column(
              children: [
                AppCard(
                  onTap: () => context.go('/university/${university.id}'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Monogram(university, size: 42),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(university.shortName, style: context.texts.titleMedium?.copyWith(fontSize: 13.5)),
                            Text(university.city, style: context.texts.bodySmall?.copyWith(fontSize: 10.6)),
                          ]),
                        ),
                        const Icon(Icons.chevron_right_rounded, size: 19),
                      ]),
                      const SizedBox(height: 11),
                      InfoRow(label: 'Campus', value: university.campus),
                      InfoRow(label: 'Type', value: university.type),
                      InfoRow(label: 'Programmes', value: '${Catalog.programsFor(university.id).length}'),
                      const SizedBox(height: 6),
                      SizedBox(width: double.infinity, child: OutlinedButton(onPressed: () => context.go('/university/${university.id}'), child: const Text('View university'))),
                    ],
                  ),
                ),
                const SizedBox(height: 13),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Official sources', style: context.texts.titleLarge?.copyWith(fontSize: 15)),
                      const SizedBox(height: 7),
                      ExternalText(label: 'Admission portal', url: university.admissionPortal),
                      ExternalText(label: 'University website', url: university.website),
                      ExternalText(label: 'Test registration', url: formula.sourceUrl),
                      const SizedBox(height: 3),
                      Text('Always confirm eligibility, fees and deadlines on the official portal.', style: context.texts.bodySmall?.copyWith(fontSize: 10.5)),
                    ],
                  ),
                ),
                const SizedBox(height: 13),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Icon(Icons.verified_outlined, size: 16, color: Brand.green),
                        const SizedBox(width: 5),
                        Text('Record verification', style: context.texts.titleLarge?.copyWith(fontSize: 15)),
                      ]),
                      const SizedBox(height: 8),
                      InfoRow(label: 'Status', value: 'Illustrative demo'),
                      InfoRow(label: 'Formula verified', value: shortDate(formula.verificationDate)),
                      InfoRow(label: 'Session', value: program.sessions.join(', ')),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () => context.go('/calculator?program=${program.id}'),
                          icon: const Icon(Icons.calculate_rounded, size: 17),
                          label: const Text('Calculate my merit'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
            if (constraints.maxWidth < 900) {
              return Column(children: [main, const SizedBox(height: 14), side]);
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 16, child: main),
                const SizedBox(width: 16),
                Expanded(flex: 8, child: side),
              ],
            );
          }),
        ],
      ),
    );
  }
}

class _ProgramHero extends StatelessWidget {
  const _ProgramHero({required this.program, required this.university});
  final Program program;
  final University university;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [Color(university.color1), Color(university.color2)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -60,
              top: -140,
              child: Container(width: 340, height: 340, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.10))),
            ),
            Padding(
              padding: EdgeInsets.all(context.compact ? 20 : 26),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(spacing: 6, runSpacing: 6, children: [
                    _pill(Icons.account_balance_rounded, university.shortName),
                    _pill(Icons.category_outlined, program.category),
                    _pill(Icons.schedule_rounded, program.duration),
                    _pill(Icons.school_outlined, program.degree),
                  ]),
                  const SizedBox(height: 12),
                  Text(program.name, style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: context.compact ? 24 : 30, fontWeight: FontWeight.w800, letterSpacing: -0.9, height: 1.15, color: Colors.white)),
                  const SizedBox(height: 6),
                  Text('${university.name} · ${university.city}', style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.72))),
                  const SizedBox(height: 15),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    FilledButton.icon(
                      onPressed: () => context.go('/calculator?program=${program.id}'),
                      icon: const Icon(Icons.calculate_rounded, size: 17),
                      label: const Text('Calculate my merit'),
                      style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Brand.navy),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => context.go('/university/${university.id}'),
                      icon: const Icon(Icons.account_balance_rounded, size: 16),
                      label: const Text('University profile'),
                      style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: BorderSide(color: Colors.white.withValues(alpha: 0.35))),
                    ),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pill(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.13), borderRadius: BorderRadius.circular(99)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 12, color: Colors.white.withValues(alpha: 0.8)),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 10.3, fontWeight: FontWeight.w500, color: Colors.white.withValues(alpha: 0.9))),
      ]),
    );
  }
}

class _About extends StatelessWidget {
  const _About({required this.program});
  final Program program;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Programme overview', style: context.texts.headlineSmall?.copyWith(fontSize: 17)),
          const SizedBox(height: 8),
          Text(
            '${program.name} is a ${program.duration} ${program.degree} programme in the ${program.category} discipline. This page consolidates the eligibility, entry-test and merit information a student needs before applying.',
            style: context.texts.bodyMedium?.copyWith(fontSize: 13, height: 1.65),
          ),
          const SizedBox(height: 13),
          Wrap(spacing: 6, runSpacing: 6, children: [
            ...program.sessions.map((s) => Pill(s, color: Brand.royal)),
            Pill('Minimum ${program.minInter.toStringAsFixed(0)}%', color: Brand.teal),
            Pill('${program.duration}', color: context.muted),
            Pill('${pkr(program.fee)} / sem', color: Brand.amber),
          ]),
          const SizedBox(height: 12),
          Divider(color: context.line),
          const SizedBox(height: 10),
          InfoRow(label: 'Discipline', value: program.discipline),
          InfoRow(label: 'Degree', value: program.degree),
          InfoRow(label: 'Duration', value: program.duration),
          InfoRow(label: 'Admission sessions', value: program.sessions.join(', ')),
        ],
      ),
    );
  }
}

class _Eligibility extends StatelessWidget {
  const _Eligibility({required this.program});
  final Program program;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.checklist_rounded, size: 18, color: Brand.royal),
            const SizedBox(width: 7),
            Expanded(child: Text('Eligibility requirements', style: context.texts.headlineSmall?.copyWith(fontSize: 17))),
          ]),
          const SizedBox(height: 10),
          InfoRow(label: 'Minimum Intermediate', value: '${program.minInter.toStringAsFixed(0)}%'),
          InfoRow(label: 'Required subjects', value: program.subjects.join(', ')),
          InfoRow(label: 'Accepted academic backgrounds', value: program.backgrounds.join(', ')),
          InfoRow(label: 'Accepted entry tests', value: program.tests.isEmpty ? 'No test listed for this route' : program.tests.map((t) => Catalog.test(t).short).join(', ')),
          const SizedBox(height: 10),
          const DemoNote('Eligibility is checked before merit. A high aggregate does not make you eligible if the minimum percentage or subjects are missing.'),
        ],
      ),
    );
  }
}

class _Tests extends StatelessWidget {
  const _Tests({required this.program});
  final Program program;

  @override
  Widget build(BuildContext context) {
    if (program.tests.isEmpty) {
      return AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Entry test', style: context.texts.headlineSmall?.copyWith(fontSize: 17)),
          const SizedBox(height: 7),
          Text('No entry test is listed for this programme. The formula is intermediate-merit based in the demo catalogue.', style: context.texts.bodyMedium?.copyWith(fontSize: 12.5)),
        ]),
      );
    }
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Accepted entry tests', style: context.texts.headlineSmall?.copyWith(fontSize: 17)),
          const SizedBox(height: 4),
          Text('Acceptance is specific to this programme — never generalised from another programme.', style: context.texts.bodySmall?.copyWith(fontSize: 10.8)),
          const SizedBox(height: 11),
          ...program.tests.map((id) {
            final test = Catalog.test(id);
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                onTap: () => context.go('/test/${test.id}'),
                borderRadius: BorderRadius.circular(11),
                child: Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(color: context.scheme.surfaceContainerHighest.withValues(alpha: 0.55), border: Border.all(color: context.line), borderRadius: BorderRadius.circular(11)),
                  child: Row(children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(color: Color(test.color), borderRadius: BorderRadius.circular(9)),
                      alignment: Alignment.center,
                      child: Text(test.short, style: const TextStyle(fontSize: 8.5, fontWeight: FontWeight.w800, color: Colors.white)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(test.name, style: context.texts.titleSmall?.copyWith(fontSize: 12.3)),
                        Text('${test.format} · ${test.duration}', style: context.texts.bodySmall?.copyWith(fontSize: 10.4)),
                      ]),
                    ),
                    Icon(Icons.arrow_forward_rounded, size: 15, color: context.scheme.primary),
                  ]),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _Formula extends StatelessWidget {
  const _Formula({required this.program, required this.formula});
  final Program program;
  final MeritFormula formula;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Merit calculation formula', style: context.texts.headlineSmall?.copyWith(fontSize: 17)),
          const SizedBox(height: 3),
          Text('${formula.admissionRoute} · stored as configurable data', style: context.texts.bodySmall?.copyWith(fontSize: 10.8)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: formula.components.map((c) {
              final color = c.key == 'test' ? Brand.royal : c.key == 'inter' ? Brand.teal : Brand.amber;
              return Container(
                width: 150,
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(color: color.withValues(alpha: context.isDark ? 0.12 : 0.07), borderRadius: BorderRadius.circular(11)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${c.weight.toStringAsFixed(0)}%', style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 21, fontWeight: FontWeight.w800, color: color)),
                  const SizedBox(height: 2),
                  Text(c.label, style: TextStyle(fontSize: 10.2, height: 1.35, color: context.muted)),
                ]),
              );
            }).toList(),
          ),
          const SizedBox(height: 11),
          Text(formula.note, style: context.texts.bodySmall?.copyWith(fontSize: 11.2, height: 1.55)),
          const SizedBox(height: 8),
          Row(children: [
            Icon(Icons.verified_outlined, size: 13, color: Brand.green),
            const SizedBox(width: 4),
            Expanded(child: Text('Verified ${shortDate(formula.verificationDate)} · ${formula.verificationStatus}', style: TextStyle(fontSize: 10, color: context.muted))),
            TextButton(onPressed: () => context.go('/calculator?program=${program.id}'), child: const Text('Try calculator')),
          ]),
        ],
      ),
    );
  }
}

class _Historical extends StatelessWidget {
  const _Historical({required this.program, required this.university});
  final Program program;
  final University university;

  @override
  Widget build(BuildContext context) {
    final history = program.meritHistory;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(child: Text('Previous closing merit', style: context.texts.headlineSmall?.copyWith(fontSize: 17))),
            TextButton(onPressed: () => context.go('/merit-lists'), child: const Text('Full merit lists')),
          ]),
          const SizedBox(height: 4),
          if (history.isEmpty)
            Text('No historical closing merit is available in the demo catalogue. The app says so instead of inventing a value.', style: context.texts.bodySmall?.copyWith(fontSize: 11.5))
          else
            Row(
              children: history.map((year) => Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Container(
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(color: context.scheme.surfaceContainerHighest.withValues(alpha: 0.55), borderRadius: BorderRadius.circular(11), border: Border.all(color: context.line)),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(year.session, style: TextStyle(fontSize: 10.5, color: context.muted)),
                          const SizedBox(height: 4),
                          Text('${one(year.finalClosing)}%', style: context.texts.headlineSmall?.copyWith(fontSize: 24)),
                          Text('Final closing · illustrative', style: TextStyle(fontSize: 9.2, color: context.muted)),
                        ]),
                      ),
                    ),
                  )).toList(),
            ),
          const SizedBox(height: 9),
          Text('Historical merit is not current merit and is not a prediction. The university makes the final decision.', style: context.texts.bodySmall?.copyWith(fontSize: 10.6)),
          const SizedBox(height: 6),
          ExternalText(label: 'Official merit-list source', url: university.admissionPortal),
        ],
      ),
    );
  }
}
