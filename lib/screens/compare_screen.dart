import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app_shell.dart';
import '../data/catalog.dart';
import '../data/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class CompareScreen extends StatelessWidget {
  const CompareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final selected = app.compare.map(Catalog.university).toList();
    final remaining = Catalog.universities.where((u) => !app.compare.contains(u.id)).toList();

    return AppScaffold(
      active: 'compare',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeader(
            title: 'Compare universities',
            subtitle: 'Put up to three institutions side by side on programme breadth, entry tests, merit formulas, indicative fees and historical closing merit.',
            action: FilledButton.icon(
              onPressed: () {
                final next = remaining.isEmpty ? null : remaining.first.id;
                if (next == null) return;
                final ids = [...app.compare, next].take(3).toList();
                app.setCompare(ids);
              },
              icon: const Icon(Icons.add_rounded, size: 17),
              label: const Text('Add university'),
            ),
          ),
          if (remaining.isNotEmpty)
            AppCard(
              padding: const EdgeInsets.all(12),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('Add to comparison', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: context.muted)),
                  ...remaining.map((u) => ActionChip(
                        onPressed: () {
                          if (app.compare.length >= 3) return;
                          app.setCompare([...app.compare, u.id]);
                        },
                        avatar: CircleAvatar(
                          radius: 9,
                          backgroundColor: Color(u.color1),
                          child: Text(u.monogram, style: const TextStyle(fontSize: 6, fontWeight: FontWeight.w800, color: Colors.white)),
                        ),
                        label: Text(u.shortName),
                        labelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                        side: BorderSide(color: context.line),
                        backgroundColor: context.scheme.surface,
                      )),
                ],
              ),
            ),
          const SizedBox(height: 16),
          if (selected.isEmpty)
            EmptyState(
              title: 'Nothing to compare yet',
              text: 'Add up to three universities to build a side-by-side decision table.',
              icon: Icons.balance_rounded,
              action: FilledButton(
                onPressed: () => app.setCompare(['nust', 'fast', 'comsats']),
                child: const Text('Load a suggested comparison'),
              ),
            )
          else ...[
            _SelectionBar(universities: selected, onRemove: (id) {
              app.setCompare(app.compare.where((e) => e != id).toList());
            }),
            const SizedBox(height: 14),
            AppCard(
              padding: const EdgeInsets.all(4),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columnSpacing: 24,
                  headingRowHeight: 62,
                  dataRowMinHeight: 46,
                  dataRowMaxHeight: 72,
                  headingTextStyle: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.4, color: context.muted),
                  dataTextStyle: TextStyle(fontSize: 11.6, color: context.scheme.onSurface),
                  columns: [
                    const DataColumn(label: Text('ATTRIBUTE')),
                    ...selected.map((u) => DataColumn(
                          label: SizedBox(
                            width: 158,
                            child: Row(
                              children: [
                                Monogram(u, size: 30),
                                const SizedBox(width: 7),
                                Expanded(
                                  child: Text(
                                    u.shortName,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: context.scheme.onSurface),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )),
                  ],
                  rows: _rows(context, selected),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const DemoNote(
              'Comparison values are drawn from demo records. Entry-test acceptance and formula weights can differ by programme, so confirm the exact route on the programme page and the official prospectus.',
            ),
            const SizedBox(height: 20),
            SectionHeader(title: 'Programme-level comparison', subtitle: 'Popular programmes at the selected universities', actionLabel: 'All programmes', onAction: () => context.go('/programs')),
            GridWrap(
              minWidth: 280,
              maxColumns: 3,
              children: selected
                  .expand((u) => Catalog.programsFor(u.id).take(2))
                  .map((program) => ProgramCard(program: program))
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  List<DataRow> _rows(BuildContext context, List<University> list) {
    String minInter(University u) {
      final values = Catalog.programsFor(u.id).map((p) => p.minInter).toList();
      if (values.isEmpty) return '—';
      final lo = values.reduce((a, b) => a < b ? a : b);
      final hi = values.reduce((a, b) => a > b ? a : b);
      return lo == hi ? '${lo.toStringAsFixed(0)}%' : '${lo.toStringAsFixed(0)}% – ${hi.toStringAsFixed(0)}%';
    }

    String fees(University u) {
      final values = Catalog.programsFor(u.id).map((p) => p.fee).toList();
      if (values.isEmpty) return '—';
      final lo = values.reduce((a, b) => a < b ? a : b);
      final hi = values.reduce((a, b) => a > b ? a : b);
      return lo == hi ? pkr(lo) : '${pkr(lo)} – ${pkr(hi)}';
    }

    String tests(University u) {
      final ids = Catalog.programsFor(u.id).expand((p) => p.tests).toSet().toList();
      if (ids.isEmpty) return 'None listed';
      return ids.map((id) => Catalog.test(id).short).join(', ');
    }

    String formula(University u) {
      final ids = Catalog.programsFor(u.id).map((p) => p.formulaId).toSet().toList();
      return ids.map((id) => MeritWording.weights(Catalog.formula(id))).join('  ·  ');
    }

    String closing(University u) {
      final values = Catalog.programsFor(u.id).map((p) => p.closing2025).whereType<double>().toList();
      if (values.isEmpty) return '—';
      final lo = values.reduce((a, b) => a < b ? a : b);
      final hi = values.reduce((a, b) => a > b ? a : b);
      return '${lo.toStringAsFixed(1)}% – ${hi.toStringAsFixed(1)}%';
    }

    DataRow row(String label, String Function(University) value) => DataRow(
          cells: [
            DataCell(Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: context.muted))),
            ...list.map((u) => DataCell(Text(value(u), style: const TextStyle(fontSize: 11.4)))),
          ],
        );

    return [
      row('Type', (u) => u.type),
      row('City', (u) => u.city),
      row('Campus', (u) => u.campus),
      row('Programmes listed', (u) => '${Catalog.programsFor(u.id).length}'),
      row('Faculties', (u) => u.faculties.join(', ')),
      row('Minimum intermediate', minInter),
      row('Accepted entry tests', tests),
      row('Merit formula (illustrative)', formula),
      row('Indicative fee / semester', fees),
      row('Fall 2025 closing range', closing),
      row('Admission updates', (u) => '${Catalog.updatesFor(u.id).length}'),
      DataRow(
        cells: [
          DataCell(Text('Official portal', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: context.muted))),
          ...list.map((u) => DataCell(
                TextButton(
                  onPressed: () => launchExternal(u.admissionPortal),
                  style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 30)),
                  child: const Text('Open', style: TextStyle(fontSize: 11)),
                ),
              )),
        ],
      ),
      DataRow(
        cells: [
          DataCell(Text('Profile', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: context.muted))),
          ...list.map((u) => DataCell(
                TextButton(
                  onPressed: () => context.go('/university/${u.id}'),
                  style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 30)),
                  child: const Text('View profile', style: TextStyle(fontSize: 11)),
                ),
              )),
        ],
      ),
    ];
  }
}

class _SelectionBar extends StatelessWidget {
  const _SelectionBar({required this.universities, required this.onRemove});

  final List<University> universities;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: universities
            .map((u) => InputChip(
                  avatar: Monogram(u, size: 22),
                  label: Text(u.shortName),
                  labelStyle: const TextStyle(fontSize: 11.2, fontWeight: FontWeight.w600),
                  onDeleted: () => onRemove(u.id),
                  deleteIcon: const Icon(Icons.close_rounded, size: 15),
                  side: BorderSide(color: context.line),
                  backgroundColor: context.softSurface,
                ))
            .toList(),
      ),
    );
  }
}

class MeritWording {
  static String weights(MeritFormula formula) => formula.components
      .where((c) => c.weight > 0)
      .map((c) => '${c.key == 'matric' ? 'Matric' : c.key == 'inter' ? 'Inter' : 'Test'} ${c.weight.toStringAsFixed(0)}%')
      .join(' / ');
}
