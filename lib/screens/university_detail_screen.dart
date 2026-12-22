import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app_shell.dart';
import '../data/catalog.dart';
import '../data/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class UniversityDetailScreen extends StatefulWidget {
  const UniversityDetailScreen({super.key, required this.universityId});
  final String universityId;

  @override
  State<UniversityDetailScreen> createState() => _UniversityDetailScreenState();
}

class _UniversityDetailScreenState extends State<UniversityDetailScreen> {
  int _tab = 0;

  static const _tabs = ['Overview', 'Programs', 'Eligibility', 'Entry Tests', 'Merit Criteria', 'Previous Merit', 'Fees', 'MCQ Test', 'Updates'];

  @override
  Widget build(BuildContext context) {
    final university = Catalog.university(widget.universityId);
    final programs = Catalog.programsFor(university.id);
    final app = AppScope.of(context);

    return AppScaffold(
      active: 'universities',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              TextButton.icon(
                onPressed: () => context.go('/universities'),
                icon: const Icon(Icons.arrow_back_rounded, size: 16),
                label: const Text('Universities'),
              ),
              Icon(Icons.chevron_right_rounded, size: 15, color: context.muted),
              Text(university.shortName, style: TextStyle(fontSize: 11.8, color: context.muted)),
            ],
          ),
          const SizedBox(height: 6),
          _UniversityHero(university: university, programs: programs, favorite: app.isFavorite(university.id), onFavorite: () => app.toggleFavorite(university.id)),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(_tabs.length, (index) {
                final selected = _tab == index;
                final count = switch (index) {
                  1 => programs.length,
                  3 => programs.expand((p) => p.tests).toSet().length,
                  7 => Catalog.mcqFor(university.id)?.questions.length,
                  8 => Catalog.updatesFor(university.id).length,
                  _ => null,
                };
                return InkWell(
                  onTap: () => setState(() => _tab = index),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: selected ? context.scheme.primary : Colors.transparent, width: 2)),
                    ),
                    child: Row(
                      children: [
                        Text(_tabs[index], style: TextStyle(fontSize: 12.2, fontWeight: selected ? FontWeight.w700 : FontWeight.w500, color: selected ? context.scheme.primary : context.muted)),
                        if (count != null && count > 0) ...[
                          const SizedBox(width: 5),
                          Pill('$count', color: context.muted),
                        ],
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 18),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: KeyedSubtree(
              key: ValueKey(_tab),
              child: switch (_tab) {
                0 => _Overview(university: university, programs: programs),
                1 => _ProgramsTab(university: university, programs: programs),
                2 => _EligibilityTab(programs: programs),
                3 => _TestsTab(university: university, programs: programs),
                4 => _MeritCriteriaTab(programs: programs),
                5 => _PreviousMeritTab(university: university, programs: programs),
                6 => _FeesTab(programs: programs),
                7 => _McqTab(university: university),
                _ => _UpdatesTab(university: university),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _UniversityHero extends StatelessWidget {
  const _UniversityHero({required this.university, required this.programs, required this.favorite, required this.onFavorite});
  final University university;
  final List<Program> programs;
  final bool favorite;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    final compact = context.compact;
    return ClipRRect(
      borderRadius: BorderRadius.circular(compact ? 20 : 25),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [Color(university.color1), Color(university.color2)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -80,
              top: -150,
              child: Container(width: 380, height: 380, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.10))),
            ),
            Padding(
              padding: EdgeInsets.all(compact ? 20 : 27),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: compact ? 52 : 62,
                        height: compact ? 52 : 62,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
                        ),
                        alignment: Alignment.center,
                        child: Text(university.monogram, style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: compact ? 17 : 20, fontWeight: FontWeight.w800, color: Colors.white)),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(university.shortName, style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: compact ? 22 : 27, fontWeight: FontWeight.w800, letterSpacing: -0.8, color: Colors.white)),
                            const SizedBox(height: 3),
                            Text(university.name, style: TextStyle(fontSize: 11.8, height: 1.4, color: Colors.white.withValues(alpha: 0.72))),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: onFavorite,
                        tooltip: favorite ? 'Remove favourite' : 'Save favourite',
                        icon: Icon(favorite ? Icons.favorite_rounded : Icons.favorite_border_rounded, color: favorite ? const Color(0xFFFFB4C0) : Colors.white.withValues(alpha: 0.8)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _heroPill(Icons.account_balance_rounded, university.type),
                      _heroPill(Icons.place_outlined, university.city),
                      _heroPill(Icons.location_city_rounded, university.campus),
                    ],
                  ),
                  const SizedBox(height: 13),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(7)),
                        child: Text('${programs.length} programmes', style: const TextStyle(fontSize: 10.8, fontWeight: FontWeight.w600, color: Colors.white)),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => launchExternal(university.admissionPortal),
                        icon: const Icon(Icons.open_in_new_rounded, size: 14),
                        label: const Text('Admission portal'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: BorderSide(color: Colors.white.withValues(alpha: 0.3)),
                          backgroundColor: Colors.white.withValues(alpha: 0.08),
                          minimumSize: const Size(0, 34),
                          textStyle: const TextStyle(fontSize: 11.3, fontWeight: FontWeight.w600),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => launchExternal(university.website),
                        icon: const Icon(Icons.language_rounded, size: 14),
                        label: const Text('Official website'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: BorderSide(color: Colors.white.withValues(alpha: 0.3)),
                          backgroundColor: Colors.white.withValues(alpha: 0.08),
                          minimumSize: const Size(0, 34),
                          textStyle: const TextStyle(fontSize: 11.3, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _heroPill(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(99)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 12, color: Colors.white.withValues(alpha: 0.8)),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w500, color: Colors.white.withValues(alpha: 0.9))),
      ]),
    );
  }
}

class _Overview extends StatelessWidget {
  const _Overview({required this.university, required this.programs});
  final University university;
  final List<Program> programs;

  @override
  Widget build(BuildContext context) {
    final tests = programs.expand((p) => p.tests).toSet().map(Catalog.test).toList();
    final nearest = Catalog.updatesFor(university.id).where((u) => u.deadline != null).toList()
      ..sort((a, b) => a.deadline!.compareTo(b.deadline!));
    final minInter = programs.map((p) => p.minInter).reduce((a, b) => a < b ? a : b);
    final maxInter = programs.map((p) => p.minInter).reduce((a, b) => a > b ? a : b);
    final content = <Widget>[
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('About ${university.shortName}', style: context.texts.headlineSmall?.copyWith(fontSize: 17)),
            const SizedBox(height: 8),
            Text(university.description, style: context.texts.bodyMedium?.copyWith(fontSize: 13, height: 1.65)),
            const SizedBox(height: 15),
            Text('Faculties', style: context.texts.titleSmall?.copyWith(fontSize: 12.4)),
            const SizedBox(height: 7),
            Wrap(spacing: 6, runSpacing: 6, children: university.faculties.map((f) => Pill(f, color: Brand.royal)).toList()),
            const SizedBox(height: 16),
            Divider(color: context.line),
            const SizedBox(height: 13),
            Text('How admission usually works', style: context.texts.titleSmall?.copyWith(fontSize: 12.4)),
            const SizedBox(height: 8),
            ...List.generate(4, (index) {
              const steps = [
                ('Choose a programme', 'Check the programme page and confirm the campus that offers it.'),
                ('Check eligibility first', 'Intermediate percentage, required subjects and academic background.'),
                ('Register for the accepted test', 'Use the official test portal; the university sets the accepted routes.'),
                ('Apply on the admission portal', 'Submit documents before the deadline and track merit lists.'),
              ];
              final step = steps[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(
                    width: 22,
                    height: 22,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: context.scheme.primaryContainer, borderRadius: BorderRadius.circular(99)),
                    child: Text('${index + 1}', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: context.scheme.primary)),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(step.$1, style: context.texts.titleSmall?.copyWith(fontSize: 12.2)),
                      Text(step.$2, style: context.texts.bodySmall?.copyWith(fontSize: 11.2)),
                    ]),
                  ),
                ]),
              );
            }),
          ],
        ),
      ),
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Expanded(child: Text('Programme snapshot', style: context.texts.titleLarge?.copyWith(fontSize: 15))),
              const SizedBox(width: 8),
              Text('${programs.length} total', style: TextStyle(fontSize: 11, color: context.muted)),
            ]),
            const SizedBox(height: 10),
            ...programs.take(4).map((p) => InkWell(
                  onTap: () => context.go('/program/${p.id}'),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(p.name, style: context.texts.titleSmall?.copyWith(fontSize: 12.3)),
                          Text('${p.duration} · Min ${p.minInter.toStringAsFixed(0)}%', style: TextStyle(fontSize: 10.5, color: context.muted)),
                        ]),
                      ),
                      Text(p.closing2025 == null ? '—' : '${one(p.closing2025)}%', style: context.texts.titleSmall?.copyWith(fontSize: 12.3)),
                      const SizedBox(width: 5),
                      Icon(Icons.chevron_right_rounded, size: 17, color: context.muted),
                    ]),
                  ),
                )),
            const SizedBox(height: 3),
            Divider(color: context.line),
            TextButton(
              onPressed: () => context.go('/programs'),
              child: Text('Browse all programmes'),
            ),
          ],
        ),
      ),
    ];

    return LayoutBuilder(builder: (context, constraints) {
      final side = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('At a glance', style: context.texts.titleLarge?.copyWith(fontSize: 15)),
                const SizedBox(height: 6),
                InfoRow(label: 'University type', value: university.type),
                InfoRow(label: 'City', value: university.city),
                InfoRow(label: 'Campus', value: university.campus),
                InfoRow(label: 'Address', value: university.address),
                InfoRow(label: 'Programmes', value: '${programs.length}'),
                InfoRow(label: 'Minimum intermediate', value: '${minInter.toStringAsFixed(0)}% – ${maxInter.toStringAsFixed(0)}%'),
                InfoRow(label: 'Accepted tests', value: tests.isEmpty ? 'None listed' : tests.map((t) => t.short).join(', ')),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Official links', style: context.texts.titleLarge?.copyWith(fontSize: 15)),
                const SizedBox(height: 8),
                ExternalText(label: 'University website', url: university.website),
                ExternalText(label: 'Admission portal', url: university.admissionPortal),
                const SizedBox(height: 4),
                Text('Source record: ${university.sourceUrl}', style: TextStyle(fontSize: 9.8, color: context.muted), maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _VerificationCard(university: university),
          if (nearest.isNotEmpty) ...[
            const SizedBox(height: 14),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Nearest deadline', style: context.texts.titleLarge?.copyWith(fontSize: 15)),
                  const SizedBox(height: 7),
                  Text(nearest.first.title, style: context.texts.titleSmall?.copyWith(fontSize: 12.3)),
                  const SizedBox(height: 4),
                  Row(children: [
                    Pill(Catalog.formatDate(nearest.first.deadline), color: Brand.amber),
                    const Spacer(),
                    TextButton(onPressed: () => context.go('/updates'), child: const Text('Updates')),
                  ]),
                ],
              ),
            ),
          ],
        ],
      );

      if (constraints.maxWidth < 900) {
        return Column(children: [...content, const SizedBox(height: 14), side]);
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 16, child: Column(children: content)),
          const SizedBox(width: 16),
          Expanded(flex: 8, child: side),
        ],
      );
    });
  }
}

class _VerificationCard extends StatelessWidget {
  const _VerificationCard({required this.university});
  final University university;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.verified_user_outlined, size: 17, color: Brand.green),
            const SizedBox(width: 6),
            Expanded(child: Text('Trust & verification', style: context.texts.titleLarge?.copyWith(fontSize: 15))),
          ]),
          const SizedBox(height: 8),
          InfoRow(label: 'Status', value: 'Illustrative demo'),
          InfoRow(label: 'Last verified', value: shortDate(university.verificationDate)),
          const SizedBox(height: 6),
          Text(
            'Every production record must carry a source URL, verification date and administrator audit trail. This demo is not official admission advice.',
            style: context.texts.bodySmall?.copyWith(fontSize: 10.6, height: 1.5),
          ),
        ],
      ),
    );
  }
}

class _ProgramsTab extends StatelessWidget {
  const _ProgramsTab({required this.university, required this.programs});
  final University university;
  final List<Program> programs;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DemoNote('Only programmes actually offered by ${university.shortName} in this demo catalogue are listed. Tap a row for eligibility, tests and merit details.'),
        const SizedBox(height: 12),
        ...programs.map((program) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
                onTap: () => context.go('/program/${program.id}'),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(color: context.softSurface, borderRadius: BorderRadius.circular(10)),
                      child: Icon(program.category == 'Medical' ? Icons.local_hospital_outlined : program.category == 'Business' ? Icons.business_center_outlined : Icons.code_rounded, size: 18, color: context.scheme.primary),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(program.name, style: context.texts.titleMedium?.copyWith(fontSize: 13)),
                          const SizedBox(height: 2),
                          Wrap(spacing: 10, runSpacing: 4, children: [
                            MiniMeta(Icons.schedule_rounded, program.duration, size: 10.5),
                            MiniMeta(Icons.adjust_rounded, 'Min ${program.minInter.toStringAsFixed(0)}%', size: 10.5),
                            MiniMeta(Icons.assignment_outlined, program.tests.map((t) => Catalog.test(t).short).join(', '), size: 10.5),
                          ]),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(program.closing2025 == null ? '—' : '${one(program.closing2025)}%', style: context.texts.titleMedium?.copyWith(fontSize: 13.5)),
                        Text('Closing 2025', style: TextStyle(fontSize: 9.2, color: context.muted)),
                      ],
                    ),
                    const SizedBox(width: 6),
                    Icon(Icons.chevron_right_rounded, size: 18, color: context.muted),
                  ],
                ),
              ),
            )),
      ],
    );
  }
}

class _EligibilityTab extends StatelessWidget {
  const _EligibilityTab({required this.programs});
  final List<Program> programs;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const DemoNote('Eligibility is programme-specific. A high aggregate does not replace the minimum academic requirement or subject prerequisites.'),
        const SizedBox(height: 12),
        ...programs.map((p) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: AppCard(
                padding: const EdgeInsets.all(16),
                onTap: () => context.go('/program/${p.id}'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(child: Text(p.name, style: context.texts.titleMedium?.copyWith(fontSize: 13.2))),
                      Pill('Min ${p.minInter.toStringAsFixed(0)}%', color: Brand.royal),
                    ]),
                    const SizedBox(height: 7),
                    InfoRow(label: 'Required subjects', value: p.subjects.join(', ')),
                    InfoRow(label: 'Accepted backgrounds', value: p.backgrounds.join(', ')),
                    InfoRow(label: 'Accepted tests', value: p.tests.isEmpty ? 'No test requirement listed' : p.tests.map((t) => Catalog.test(t).short).join(', ')),
                  ],
                ),
              ),
            )),
      ],
    );
  }
}

class _TestsTab extends StatelessWidget {
  const _TestsTab({required this.university, required this.programs});
  final University university;
  final List<Program> programs;

  @override
  Widget build(BuildContext context) {
    final testIds = programs.expand((p) => p.tests).toSet().toList();
    if (testIds.isEmpty) {
      return EmptyState(title: 'No entry test listed', text: 'This university has no test-based route in the demo catalogue. Check the official prospectus.', icon: Icons.assignment_outlined);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DemoNote('Test acceptance is stored separately for each programme. Never assume that a test accepted by one programme is accepted by another.'),
        const SizedBox(height: 12),
        ...testIds.map((id) {
          final test = Catalog.test(id);
          final accepting = programs.where((p) => p.tests.contains(id)).toList();
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(color: Color(test.color), borderRadius: BorderRadius.circular(11)),
                      alignment: Alignment.center,
                      child: Text(test.short, style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: Colors.white)),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(test.name, style: context.texts.titleMedium?.copyWith(fontSize: 13.2)),
                        Text(test.org, style: context.texts.bodySmall?.copyWith(fontSize: 10.6)),
                      ]),
                    ),
                    TextButton(onPressed: () => context.go('/test/${test.id}'), child: const Text('Guide')),
                  ]),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 6,
                    runSpacing: 5,
                    children: accepting.map((p) => Pill(p.name, color: Brand.teal)).toList(),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _MeritCriteriaTab extends StatelessWidget {
  const _MeritCriteriaTab({required this.programs});
  final List<Program> programs;

  @override
  Widget build(BuildContext context) {
    final formulas = programs.map((p) => Catalog.formula(p.formulaId)).toSet().toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DemoNote('Formulas are stored as configurable data, not hardcoded in the app. The weights below are illustrative and may change by session, campus and admission route.'),
        const SizedBox(height: 12),
        ...formulas.map((formula) {
          final applicable = programs.where((p) => p.formulaId == formula.id).toList();
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(formula.label, style: context.texts.titleLarge?.copyWith(fontSize: 15)),
                  const SizedBox(height: 3),
                  Text('${formula.admissionRoute} · Effective from ${shortDate(formula.effectiveFrom)}', style: context.texts.bodySmall?.copyWith(fontSize: 10.8)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: formula.components.map((c) {
                      final color = c.key == 'test' ? Brand.royal : c.key == 'inter' ? Brand.teal : Brand.amber;
                      return Container(
                        width: 142,
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(color: color.withValues(alpha: context.isDark ? 0.12 : 0.07), borderRadius: BorderRadius.circular(10)),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('${c.weight.toStringAsFixed(0)}%', style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 19, fontWeight: FontWeight.w800, color: color)),
                          Text(c.label, style: TextStyle(fontSize: 10, height: 1.35, color: context.muted)),
                        ]),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 10),
                  Text(formula.note, style: context.texts.bodySmall?.copyWith(fontSize: 11, height: 1.5)),
                  const SizedBox(height: 7),
                  Wrap(spacing: 5, runSpacing: 5, children: applicable.map((p) => Pill(p.name, color: context.muted)).toList()),
                  const SizedBox(height: 9),
                  Row(children: [
                    Icon(Icons.verified_outlined, size: 13, color: Brand.green),
                    const SizedBox(width: 4),
                    Flexible(child: Text('Source: ${formula.sourceUrl}', style: TextStyle(fontSize: 9.5, color: context.muted), maxLines: 1, overflow: TextOverflow.ellipsis)),
                    const Spacer(),
                    Pill('Verified ${shortDate(formula.verificationDate)}', color: context.muted),
                  ]),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _PreviousMeritTab extends StatelessWidget {
  const _PreviousMeritTab({required this.university, required this.programs});
  final University university;
  final List<Program> programs;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          const Expanded(child: DemoNote('Historical closing merit is shown only where the demo has a record. It is not current merit and does not predict admission.')),
          const SizedBox(width: 10),
          FilledButton.icon(
            onPressed: () => context.go('/merit-lists'),
            icon: const Icon(Icons.list_alt_rounded, size: 16),
            label: const Text('Merit explorer'),
          ),
        ]),
        const SizedBox(height: 12),
        ...programs.map((p) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: AppCard(
                padding: const EdgeInsets.all(15),
                child: Row(
                  children: [
                    Expanded(child: Text(p.name, style: context.texts.titleMedium?.copyWith(fontSize: 13))),
                    _yearValue(context, '2025', p.closing2025),
                    const SizedBox(width: 16),
                    _yearValue(context, '2024', p.closing2024),
                    const SizedBox(width: 8),
                  ],
                ),
              ),
            )),
      ],
    );
  }

  Widget _yearValue(BuildContext context, String year, double? value) {
    return SizedBox(
      width: 66,
      child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Text(value == null ? '—' : '${one(value)}%', style: context.texts.titleSmall?.copyWith(fontSize: 12.5)),
        Text(year, style: TextStyle(fontSize: 9.2, color: context.muted)),
      ]),
    );
  }
}

class _FeesTab extends StatelessWidget {
  const _FeesTab({required this.programs});
  final List<Program> programs;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const DemoNote('Tuition is indicative and shown per semester for comparison only. Fees vary by credit hours, campus and admission year — verify the official fee schedule.'),
        const SizedBox(height: 12),
        AppCard(
          padding: const EdgeInsets.all(4),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columnSpacing: 28,
              headingRowHeight: 42,
              dataRowMinHeight: 44,
              dataRowMaxHeight: 54,
              headingTextStyle: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.5, color: context.muted),
              dataTextStyle: TextStyle(fontSize: 12, color: context.scheme.onSurface),
              columns: const [
                DataColumn(label: Text('PROGRAMME')),
                DataColumn(label: Text('DEGREE')),
                DataColumn(label: Text('DURATION')),
                DataColumn(label: Text('INDICATIVE FEE / SEMESTER')),
              ],
              rows: programs.map((p) => DataRow(cells: [
                    DataCell(Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600))),
                    DataCell(Text(p.degree)),
                    DataCell(Text(p.duration)),
                    DataCell(Text(pkr(p.fee))),
                  ])).toList(),
            ),
          ),
        ),
      ],
    );
  }
}

class _UpdatesTab extends StatelessWidget {
  const _UpdatesTab({required this.university});
  final University university;

  @override
  Widget build(BuildContext context) {
    final updates = Catalog.updatesFor(university.id);
    if (updates.isEmpty) {
      return EmptyState(title: 'No updates yet', text: 'No verified admission announcement is stored for this university in the demo catalogue.', icon: Icons.notifications_none_rounded);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const DemoNote('Each announcement must include a publication date, session, official source URL and last verification date. Never publish fabricated announcements.'),
        const SizedBox(height: 12),
        ...updates.map((u) => Padding(padding: const EdgeInsets.only(bottom: 9), child: UpdateTile(update: u))),
      ],
    );
  }
}

class _McqTab extends StatelessWidget {
  const _McqTab({required this.university});
  final University university;

  @override
  Widget build(BuildContext context) {
    final test = Catalog.mcqFor(university.id);
    if (test == null) {
      return EmptyState(
        title: 'No MCQ practice test yet',
        text: 'There is no practice MCQ set stored for ${university.shortName} in the demo catalogue.',
        icon: Icons.quiz_outlined,
        action: FilledButton(onPressed: () => context.go('/mcq'), child: const Text('Browse MCQ tests')),
      );
    }
    final app = AppScope.of(context);
    final best = app.bestMcqScore(university.id);
    final topics = test.questions.map((q) => q.topic).toSet().toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const DemoNote(
          'These are original illustrative practice questions for the demo, not official past papers. Best scores are stored only on this device.',
        ),
        const SizedBox(height: 12),
        AppCard(
          padding: EdgeInsets.all(context.compact ? 17 : 21),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Monogram(university, size: 48),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(test.title, style: context.texts.titleLarge?.copyWith(fontSize: 16.5)),
                        const SizedBox(height: 3),
                        Text(university.name, style: context.texts.bodySmall?.copyWith(fontSize: 11.4)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (best != null) Pill('Best $best%', color: Brand.green) else Pill('Not attempted', color: context.muted),
                ],
              ),
              const SizedBox(height: 13),
              Text(test.description, style: context.texts.bodyMedium?.copyWith(fontSize: 12.4, height: 1.55)),
              const SizedBox(height: 13),
              Wrap(
                spacing: 13,
                runSpacing: 7,
                children: [
                  MiniMeta(Icons.quiz_outlined, '${test.questions.length} multiple-choice questions', size: 11),
                  MiniMeta(Icons.timer_outlined, '${test.minutes} min suggested', size: 11),
                  MiniMeta(Icons.assignment_outlined, '${Catalog.test(test.entryTestId).short} style', size: 11),
                ],
              ),
              const SizedBox(height: 12),
              Text('Topics covered', style: context.texts.titleSmall?.copyWith(fontSize: 12)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: topics.map((topic) => Pill(topic, color: Brand.royal)).toList(),
              ),
              const SizedBox(height: 15),
              Wrap(
                spacing: 10,
                runSpacing: 9,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  FilledButton.icon(
                    key: ValueKey('start-mcq-${university.id}'),
                    onPressed: () => context.go('/mcq/${university.id}'),
                    icon: const Icon(Icons.play_arrow_rounded, size: 18),
                    label: Text(best == null ? 'Start MCQ test' : 'Retake MCQ test'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => context.go('/mcq'),
                    icon: const Icon(Icons.grid_view_rounded, size: 16),
                    label: const Text('All university MCQs'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
