import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app_shell.dart';
import '../data/catalog.dart';
import '../data/models.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class TestsScreen extends StatefulWidget {
  const TestsScreen({super.key});

  @override
  State<TestsScreen> createState() => _TestsScreenState();
}

class _TestsScreenState extends State<TestsScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final tests = Catalog.tests.where((t) {
      if (q.isEmpty) return true;
      return t.name.toLowerCase().contains(q) || t.short.toLowerCase().contains(q) || t.org.toLowerCase().contains(q);
    }).toList();

    return AppScaffold(
      active: 'tests',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PageHeader(
            title: 'Entry test guide',
            subtitle: 'Understand what each test is for, who conducts it and which demo programmes accept it. Registration always happens on the official portal.',
          ),
          AppCard(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 14,
              runSpacing: 11,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(color: Brand.violet.withValues(alpha: context.isDark ? 0.18 : 0.09), borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.quiz_outlined, size: 21, color: Brand.violet),
                ),
                SizedBox(
                  width: 420,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Practice MCQs for every university', style: context.texts.titleMedium?.copyWith(fontSize: 12.8, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text('Short original quizzes with instant explanations and saved best scores.', style: context.texts.bodySmall?.copyWith(fontSize: 11.2)),
                    ],
                  ),
                ),
                FilledButton.icon(
                  key: const ValueKey('open-mcq-tests'),
                  onPressed: () => context.go('/mcq'),
                  icon: const Icon(Icons.quiz_outlined, size: 16),
                  label: const Text('Open MCQ tests'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (value) => setState(() => _query = value),
                    decoration: const InputDecoration(
                      hintText: 'Search NET, NAT, MDCAT, SAT…',
                      prefixIcon: Icon(Icons.search_rounded, size: 19),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Pill('${Catalog.tests.length} tests', color: Brand.teal),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (tests.isEmpty)
            EmptyState(
              title: 'No test matches',
              text: 'Try another name or clear the search. The guide covers national, provincial and university-specific tests in the demo dataset.',
              icon: Icons.assignment_outlined,
              action: OutlinedButton(onPressed: () => setState(() => _query = ''), child: const Text('Clear search')),
            )
          else
            GridWrap(
              minWidth: 300,
              maxColumns: 3,
              children: tests.map((test) => _TestCard(test: test)).toList(),
            ),
          const SizedBox(height: 18),
          const DemoNote(
            'Test formats, question counts and durations change between sessions. The values here are descriptive summaries, not the official instructions. Verify dates and fees on the conducting body\'s website.',
          ),
        ],
      ),
    );
  }
}

class _TestCard extends StatelessWidget {
  const _TestCard({required this.test});
  final EntryTest test;

  @override
  Widget build(BuildContext context) {
    final accepting = test.acceptedBy.map(Catalog.university).toList();
    return AppCard(
      onTap: () => context.go('/test/${test.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: Color(test.color), borderRadius: BorderRadius.circular(12)),
                alignment: Alignment.center,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Text(test.short, textAlign: TextAlign.center, style: const TextStyle(fontSize: 8.6, fontWeight: FontWeight.w800, color: Colors.white, height: 1.1)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(test.name, style: context.texts.titleLarge?.copyWith(fontSize: 14), maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text(test.org, style: context.texts.bodySmall?.copyWith(fontSize: 10.2), maxLines: 2, overflow: TextOverflow.ellipsis),
                ]),
              ),
              const Icon(Icons.chevron_right_rounded, size: 18),
            ],
          ),
          const SizedBox(height: 11),
          Text(test.purpose, style: context.texts.bodySmall?.copyWith(fontSize: 11.2, height: 1.5), maxLines: 3, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 10),
          Wrap(spacing: 11, runSpacing: 5, children: [
            MiniMeta(Icons.desktop_windows_outlined, test.format, size: 10.3),
            MiniMeta(Icons.timer_outlined, test.duration, size: 10.3),
          ]),
          const SizedBox(height: 11),
          Divider(color: context.line),
          const SizedBox(height: 8),
          Row(children: [
            Text('Accepted by', style: TextStyle(fontSize: 9.8, color: context.muted)),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                accepting.isEmpty ? 'Programme-specific' : accepting.map((u) => u.shortName).take(3).join(', '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 9.8, fontWeight: FontWeight.w600, color: context.scheme.primary),
              ),
            ),
          ]),
        ],
      ),
    );
  }
}

class TestDetailScreen extends StatelessWidget {
  const TestDetailScreen({super.key, required this.testId});
  final String testId;

  @override
  Widget build(BuildContext context) {
    final test = Catalog.test(testId);
    final accepting = Catalog.universities.where((u) => Catalog.programsFor(u.id).any((p) => p.tests.contains(test.id))).toList();
    final relatedPrograms = Catalog.programs.where((p) => p.tests.contains(test.id)).toList();

    return AppScaffold(
      active: 'tests',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              TextButton(onPressed: () => context.go('/tests'), child: const Text('Entry tests')),
              Icon(Icons.chevron_right_rounded, size: 15, color: context.muted),
              Text(test.short, style: TextStyle(fontSize: 11.8, color: context.muted)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(gradient: LinearGradient(colors: [Color(test.color), Color.lerp(Color(test.color), Brand.navy, 0.45)!], begin: Alignment.topLeft, end: Alignment.bottomRight)),
              child: Stack(
                children: [
                  Positioned(
                    right: -70,
                    top: -130,
                    child: Container(width: 320, height: 320, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.10))),
                  ),
                  Padding(
                    padding: EdgeInsets.all(context.compact ? 20 : 26),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(99)),
                          child: Text(test.short, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, letterSpacing: 0.5, color: Colors.white)),
                        ),
                        const SizedBox(height: 12),
                        Text(test.fullName, style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: context.compact ? 23 : 30, fontWeight: FontWeight.w800, height: 1.15, letterSpacing: -0.8, color: Colors.white)),
                        const SizedBox(height: 5),
                        Text(test.org, style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.78))),
                        const SizedBox(height: 14),
                        Wrap(spacing: 8, runSpacing: 8, children: [
                          FilledButton.icon(
                            onPressed: () => launchExternal(test.registration),
                            icon: const Icon(Icons.open_in_new_rounded, size: 15),
                            label: const Text('Official registration'),
                            style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Brand.navy),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => launchExternal(test.prep),
                            icon: const Icon(Icons.menu_book_outlined, size: 15),
                            label: const Text('Preparation info'),
                            style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: BorderSide(color: Colors.white.withValues(alpha: 0.35))),
                          ),
                        ]),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(builder: (context, constraints) {
            final main = Column(
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('What it is for', style: context.texts.headlineSmall?.copyWith(fontSize: 17)),
                      const SizedBox(height: 7),
                      Text(test.purpose, style: context.texts.bodyMedium?.copyWith(fontSize: 13, height: 1.65)),
                      const SizedBox(height: 14),
                      Divider(color: context.line),
                      const SizedBox(height: 8),
                      InfoRow(label: 'Conducting body', value: test.org),
                      InfoRow(label: 'Format', value: test.format),
                      InfoRow(label: 'Questions', value: test.questions),
                      InfoRow(label: 'Duration', value: test.duration),
                      InfoRow(label: 'Validity', value: test.validity),
                      InfoRow(label: 'Minimum / qualifying', value: test.minScore),
                    ],
                  ),
                ),
                const SizedBox(height: 13),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Programmes accepting this test', style: context.texts.headlineSmall?.copyWith(fontSize: 17)),
                      const SizedBox(height: 4),
                      Text('Acceptance is programme-specific in the demo catalogue — not university-wide.', style: context.texts.bodySmall?.copyWith(fontSize: 10.8)),
                      const SizedBox(height: 11),
                      if (relatedPrograms.isEmpty)
                        Text('No demo programme lists this test as an accepted route. It may still be relevant for other institutions.', style: context.texts.bodySmall?.copyWith(fontSize: 11.5))
                      else
                        GridWrap(
                          minWidth: 260,
                          maxColumns: 2,
                          children: relatedPrograms.take(6).map((p) {
                            final u = Catalog.university(p.universityId);
                            return AppCard(
                              padding: const EdgeInsets.all(12),
                              onTap: () => context.go('/program/${p.id}'),
                              child: Row(children: [
                                Monogram(u, size: 32),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Text(p.name, style: context.texts.titleSmall?.copyWith(fontSize: 11.6), maxLines: 2, overflow: TextOverflow.ellipsis),
                                    Text(u.shortName, style: TextStyle(fontSize: 9.8, color: context.muted)),
                                  ]),
                                ),
                                const Icon(Icons.chevron_right_rounded, size: 16),
                              ]),
                            );
                          }).toList(),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 13),
                const DemoNote(
                  'Never rely on a third-party summary for test dates. Registration windows, fees, city options and syllabus updates are announced on the official conducting-body website.',
                ),
              ],
            );
            final side = Column(
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Universities in guide', style: context.texts.titleLarge?.copyWith(fontSize: 15)),
                      const SizedBox(height: 8),
                      ...accepting.map((u) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: InkWell(
                              onTap: () => context.go('/university/${u.id}'),
                              child: Row(children: [
                                Monogram(u, size: 30),
                                const SizedBox(width: 8),
                                Expanded(child: Text(u.shortName, style: const TextStyle(fontSize: 11.6, fontWeight: FontWeight.w600))),
                                Icon(Icons.chevron_right_rounded, size: 16, color: context.muted),
                              ]),
                            ),
                          )),
                      if (accepting.isEmpty)
                        Text('No university in the demo lists this test yet.', style: context.texts.bodySmall?.copyWith(fontSize: 11)),
                    ],
                  ),
                ),
                const SizedBox(height: 13),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Official links', style: context.texts.titleLarge?.copyWith(fontSize: 15)),
                      const SizedBox(height: 6),
                      ExternalText(label: 'Registration portal', url: test.registration),
                      ExternalText(label: 'Preparation resources', url: test.prep),
                    ],
                  ),
                ),
                const SizedBox(height: 13),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Before you register', style: context.texts.titleLarge?.copyWith(fontSize: 15)),
                      const SizedBox(height: 8),
                      ...const [
                        'Check that your target programme accepts this test.',
                        'Confirm the current session dates and test cities.',
                        'Keep your CNIC/B-Form and photograph ready.',
                        'Read the official syllabus and negative-marking rules.',
                      ].map((tip) => Padding(
                            padding: const EdgeInsets.only(bottom: 7),
                            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              const Icon(Icons.check_rounded, size: 14, color: Brand.teal),
                              const SizedBox(width: 6),
                              Expanded(child: Text(tip, style: context.texts.bodySmall?.copyWith(fontSize: 10.8, height: 1.45))),
                            ]),
                          )),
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
