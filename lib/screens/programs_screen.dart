import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app_shell.dart';
import '../data/catalog.dart';
import '../data/models.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class ProgramsScreen extends StatefulWidget {
  const ProgramsScreen({super.key, this.initialQuery = ''});
  final String initialQuery;

  @override
  State<ProgramsScreen> createState() => _ProgramsScreenState();
}

class _ProgramsScreenState extends State<ProgramsScreen> {
  late final TextEditingController _search;
  String _category = 'All';
  String _background = 'All';
  String _test = 'All';
  String _university = 'All';

  @override
  void initState() {
    super.initState();
    _search = TextEditingController(text: widget.initialQuery);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Program> get _filtered {
    final q = _search.text.trim().toLowerCase();
    return Catalog.programs.where((p) {
      if (_category != 'All' && p.category != _category) return false;
      if (_background != 'All' && !p.backgrounds.contains(_background)) return false;
      if (_test != 'All' && !p.tests.contains(_test)) return false;
      if (_university != 'All' && p.universityId != _university) return false;
      if (q.isEmpty) return true;
      final u = Catalog.university(p.universityId);
      return p.name.toLowerCase().contains(q) || u.shortName.toLowerCase().contains(q) || p.category.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final results = _filtered;
    final universities = [('All', 'All universities'), ...Catalog.universities.map((u) => (u.id, u.shortName))];
    return AppScaffold(
      active: 'programs',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeader(
            title: 'Degree programmes',
            subtitle: 'Search by discipline, academic background and entry test. Each card links to the university that actually offers the programme.',
            action: FilledButton.icon(
              onPressed: () => context.go('/find'),
              icon: const Icon(Icons.travel_explore_rounded, size: 17),
              label: const Text('Find by my marks'),
            ),
          ),
          AppCard(
            padding: const EdgeInsets.all(10),
            child: Column(
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(
                      width: context.compact ? double.infinity : 290,
                      child: TextField(
                        controller: _search,
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          hintText: 'Search programme…',
                          prefixIcon: Icon(Icons.search_rounded, size: 19),
                        ),
                      ),
                    ),
                    _Select(
                      value: _background,
                      options: ['All', ...Catalog.backgrounds],
                      label: 'Background',
                      onChanged: (v) => setState(() => _background = v),
                    ),
                    _Select(
                      value: _test,
                      options: ['All', ...Catalog.tests.map((t) => t.short)],
                      label: 'Test',
                      onChanged: (value) => setState(() {
                        _test = value == 'All' ? 'All' : Catalog.tests.firstWhere((t) => t.short == value).id;
                      }),
                    ),
                    _Select(
                      value: _university,
                      options: universities.map((e) => e.$1).toList(),
                      label: 'University',
                      display: (value) => universities.firstWhere((e) => e.$1 == value).$2,
                      onChanged: (v) => setState(() => _university = v),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: Catalog.categories.map((category) {
                      final active = _category == category;
                      final count = category == 'All' ? Catalog.programs.length : Catalog.programs.where((p) => p.category == category).length;
                      return ChoiceChip(
                        selected: active,
                        onSelected: (_) => setState(() => _category = category),
                        label: Text('$category  $count'),
                        labelStyle: TextStyle(fontSize: 11.2, fontWeight: active ? FontWeight.w700 : FontWeight.w500, color: active ? context.scheme.onPrimary : context.muted),
                        selectedColor: context.isDark ? context.scheme.primary : Brand.navy,
                        backgroundColor: context.scheme.surface,
                        side: BorderSide(color: context.line),
                        showCheckmark: false,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99)),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Text('${results.length} programme${results.length == 1 ? '' : 's'}', style: context.texts.titleSmall?.copyWith(fontSize: 12.5)),
              if (_test != 'All') ...[const SizedBox(width: 8), Pill(Catalog.test(_test).short, color: Brand.teal)],
              if (_background != 'All') ...[const SizedBox(width: 6), Pill(_background, color: Brand.royal)],
              const Spacer(),
              InkWell(
                onTap: () => setState(() {
                  _search.clear();
                  _category = 'All';
                  _background = 'All';
                  _test = 'All';
                  _university = 'All';
                }),
                child: Text('Reset', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: context.scheme.primary)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (results.isEmpty)
            EmptyState(
              title: 'No programme matches',
              text: 'Try a different test or academic background. Not every university offers every programme — the directory only lists actual seeded offerings.',
              icon: Icons.menu_book_outlined,
              action: OutlinedButton(
                onPressed: () => setState(() {
                  _search.clear();
                  _category = 'All';
                  _background = 'All';
                  _test = 'All';
                  _university = 'All';
                }),
                child: const Text('Reset filters'),
              ),
            )
          else
            GridWrap(minWidth: 300, maxColumns: 3, children: results.map((program) => ProgramCard(program: program)).toList()),
          const SizedBox(height: 18),
          DemoNote('Eligibility, fees and closing merit shown here are illustrative records structured for the UniGuide data model. Confirm details with the official prospectus.'),
        ],
      ),
    );
  }
}

class _Select extends StatelessWidget {
  const _Select({
    required this.value,
    required this.options,
    required this.onChanged,
    required this.label,
    this.display,
  });

  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;
  final String label;
  final String Function(String)? display;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 172,
      child: Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 11),
        decoration: BoxDecoration(color: context.scheme.surface, border: Border.all(color: context.line), borderRadius: BorderRadius.circular(11)),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: options.contains(value) ? value : options.first,
            isDense: true,
            isExpanded: true,
            icon: Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: context.muted),
            style: TextStyle(fontSize: 12, color: context.scheme.onSurface),
            items: options
                .map((option) => DropdownMenuItem(
                      value: option,
                      child: Text(
                        option == 'All' ? 'All ${label.toLowerCase()}' : (display?.call(option) ?? option),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ))
                .toList(),
            onChanged: (next) {
              if (next != null) onChanged(next);
            },
          ),
        ),
      ),
    );
  }
}
