import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app_shell.dart';
import '../data/catalog.dart';
import '../data/models.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class MeritListsScreen extends StatefulWidget {
  const MeritListsScreen({super.key});

  @override
  State<MeritListsScreen> createState() => _MeritListsScreenState();
}

class _MeritListsScreenState extends State<MeritListsScreen> {
  String _universityId = 'nust';
  int _year = 2025;

  MeritYear? _yearFor(Program program) {
    for (final year in program.meritHistory) {
      if (year.year == _year) return year;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final university = Catalog.university(_universityId);
    final programs = Catalog.programsFor(_universityId);
    final rows = programs.map((p) {
      final year = _yearFor(p);
      return (program: p, year: year);
    }).toList();
    final finals = rows.map((r) => r.year?.finalClosing).whereType<double>().toList();
    final lowest = finals.isEmpty ? null : finals.reduce((a, b) => a < b ? a : b);
    final highest = finals.isEmpty ? null : finals.reduce((a, b) => a > b ? a : b);

    return AppScaffold(
      active: 'merit',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PageHeader(
            title: 'Previous merit lists',
            subtitle: 'Explore historical closing merit by university, programme and merit round. Every value is labelled illustrative and is not a prediction for 2027.',
          ),
          AppCard(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: Catalog.universities.map((u) {
                      final selected = u.id == _universityId;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          selected: selected,
                          onSelected: (_) => setState(() => _universityId = u.id),
                          avatar: Monogram(u, size: 22),
                          label: Text(u.shortName),
                          labelStyle: TextStyle(fontSize: 11.2, fontWeight: FontWeight.w600, color: selected ? context.scheme.onPrimary : context.muted),
                          selectedColor: context.isDark ? context.scheme.primary : Brand.navy,
                          backgroundColor: context.scheme.surface,
                          side: BorderSide(color: context.line),
                          showCheckmark: false,
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text('Session', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: context.muted)),
                    ...[2025, 2024].map((year) => ChoiceChip(
                          selected: _year == year,
                          onSelected: (_) => setState(() => _year = year),
                          label: Text('Fall $year'),
                          labelStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: _year == year ? context.scheme.primary : context.muted),
                          selectedColor: context.scheme.primaryContainer,
                          backgroundColor: context.scheme.surface,
                          side: BorderSide(color: _year == year ? context.scheme.primary : context.line),
                          showCheckmark: false,
                        )),
                    const SizedBox(width: 6),
                    const Pill('Illustrative data', color: Brand.amber),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${university.shortName} · Fall $_year', style: context.texts.headlineSmall?.copyWith(fontSize: 18)),
                  Text('${programs.length} programmes · ${university.campus}', style: context.texts.bodySmall?.copyWith(fontSize: 11)),
                ]),
              ),
              if (lowest != null)
                Pill('Range ${one(lowest)}% – ${one(highest)}%', color: Brand.royal, background: context.softSurface),
            ],
          ),
          const SizedBox(height: 12),
          AppCard(
            padding: const EdgeInsets.all(4),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columnSpacing: 18,
                headingRowHeight: 44,
                dataRowMinHeight: 46,
                dataRowMaxHeight: 60,
                headingTextStyle: TextStyle(fontSize: 9.6, fontWeight: FontWeight.w700, letterSpacing: 0.4, color: context.muted),
                dataTextStyle: TextStyle(fontSize: 11.6, color: context.scheme.onSurface),
                columns: const [
                  DataColumn(label: Text('PROGRAMME')),
                  DataColumn(label: Text('MIN %')),
                  DataColumn(label: Text('1ST LIST')),
                  DataColumn(label: Text('2ND LIST')),
                  DataColumn(label: Text('3RD LIST')),
                  DataColumn(label: Text('FINAL')),
                  DataColumn(label: Text('ACTION')),
                ],
                rows: rows.map((entry) {
                  final p = entry.program;
                  final year = entry.year;
                  final rounds = year?.rounds ?? const <MeritRound>[];
                  String cell(int index) => index < rounds.length ? '${one(rounds[index].closing)}%' : '—';
                  return DataRow(
                    cells: [
                      DataCell(SizedBox(
                        width: 190,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.name, style: const TextStyle(fontSize: 11.6, fontWeight: FontWeight.w600)),
                            Text(p.category, style: TextStyle(fontSize: 9.4, color: context.muted)),
                          ],
                        ),
                      )),
                      DataCell(Text('${p.minInter.toStringAsFixed(0)}%')),
                      DataCell(Text(cell(0))),
                      DataCell(Text(cell(1))),
                      DataCell(Text(cell(2))),
                      DataCell(Text(cell(3), style: const TextStyle(fontWeight: FontWeight.w700))),
                      DataCell(TextButton(
                        onPressed: () => context.go('/program/${p.id}'),
                        style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 28)),
                        child: const Text('View', style: TextStyle(fontSize: 10.8)),
                      )),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                child: DemoNote(
                  'Merit lists are compiled demo records. Round-by-round values are illustrative and do not reproduce any official list. Always use the university\'s published merit lists for decisions.',
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton.icon(
                onPressed: () => launchExternal(university.admissionPortal),
                icon: const Icon(Icons.open_in_new_rounded, size: 15),
                label: const Text('Official lists'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SectionHeader(
            title: 'Where does your estimate sit?',
            subtitle: 'Run your marks against these historical reference points',
            actionLabel: 'Find by marks',
            onAction: () => context.go('/find'),
          ),
          GridWrap(
            minWidth: 280,
            maxColumns: 3,
            children: programs.take(6).map((p) {
              final year = _yearFor(p);
              return AppCard(
                padding: const EdgeInsets.all(15),
                onTap: () => context.go('/program/${p.id}'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.name, style: context.texts.titleSmall?.copyWith(fontSize: 12.5), maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 8),
                    Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Expanded(
                        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                          Text(year == null ? '—' : '${one(year.finalClosing)}%', style: context.texts.headlineSmall?.copyWith(fontSize: 23)),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 3),
                              child: Text('Fall $_year final', style: TextStyle(fontSize: 9.4, color: context.muted), maxLines: 1, overflow: TextOverflow.ellipsis),
                            ),
                          ),
                        ]),
                      ),
                      const SizedBox(width: 6),
                      Pill('Min ${p.minInter.toStringAsFixed(0)}%', color: Brand.royal),
                    ]),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
