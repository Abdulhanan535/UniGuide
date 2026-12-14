import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app_shell.dart';
import '../data/catalog.dart';
import '../data/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class UniversitiesScreen extends StatefulWidget {
  const UniversitiesScreen({super.key, this.initialQuery = ''});
  final String initialQuery;

  @override
  State<UniversitiesScreen> createState() => _UniversitiesScreenState();
}

class _UniversitiesScreenState extends State<UniversitiesScreen> {
  late final TextEditingController _search;
  String _city = 'All';
  String _type = 'All';
  String _category = 'All';
  bool _favoritesOnly = false;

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

  List<University> get _filtered {
    final app = AppScope.of(context);
    final q = _search.text.trim().toLowerCase();
    return Catalog.universities.where((u) {
      if (_favoritesOnly && !app.isFavorite(u.id)) return false;
      if (_city != 'All' && u.city != _city) return false;
      if (_type != 'All' && u.type != _type) return false;
      final programs = Catalog.programsFor(u.id);
      if (_category != 'All' && !programs.any((p) => p.category == _category)) return false;
      if (q.isEmpty) return true;
      return u.name.toLowerCase().contains(q) ||
          u.shortName.toLowerCase().contains(q) ||
          u.city.toLowerCase().contains(q) ||
          programs.any((p) => p.name.toLowerCase().contains(q) || p.category.toLowerCase().contains(q));
    }).toList()
      ..sort((a, b) {
        if (a.featured != b.featured) return a.featured ? -1 : 1;
        return a.shortName.compareTo(b.shortName);
      });
  }

  @override
  Widget build(BuildContext context) {
    final results = _filtered;
    return AppScaffold(
      active: 'universities',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeader(
            title: 'Explore universities',
            subtitle: 'Browse Islamabad institutions, filter by city, type or programme discipline, and save the ones you want to revisit.',
            action: FilledButton.icon(
              onPressed: () => context.go('/compare'),
              icon: const Icon(Icons.balance_rounded, size: 17),
              label: const Text('Compare'),
            ),
          ),
          AppCard(
            padding: const EdgeInsets.all(10),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: context.compact ? double.infinity : 300,
                  child: TextField(
                    controller: _search,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Search universities or programmes…',
                      prefixIcon: const Icon(Icons.search_rounded, size: 19),
                      suffixIcon: _search.text.isEmpty
                          ? null
                          : IconButton(
                              onPressed: () {
                                _search.clear();
                                setState(() {});
                              },
                              icon: const Icon(Icons.close_rounded, size: 17),
                            ),
                    ),
                  ),
                ),
                _FilterSelect(value: _city, options: Catalog.cities, onChanged: (value) => setState(() => _city = value)),
                _FilterSelect(value: _type, options: Catalog.universityTypes, onChanged: (value) => setState(() => _type = value)),
                _FilterSelect(value: _category, options: Catalog.categories, prefix: 'Discipline: ', onChanged: (value) => setState(() => _category = value)),
                FilterChip(
                  selected: _favoritesOnly,
                  onSelected: (value) => setState(() => _favoritesOnly = value),
                  avatar: Icon(Icons.favorite_rounded, size: 15, color: _favoritesOnly ? Brand.red : context.muted),
                  label: const Text('Saved only'),
                  selectedColor: Brand.red.withValues(alpha: 0.10),
                  checkmarkColor: Brand.red,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text('${results.length} universit${results.length == 1 ? 'y' : 'ies'}', style: context.texts.titleSmall?.copyWith(fontSize: 12.5)),
                    if (_category != 'All') Pill(_category, color: Brand.royal),
                  ],
                ),
              ),
              if (!context.compact) Text('Data is illustrative', style: TextStyle(fontSize: 10.5, color: context.muted)),
            ],
          ),
          const SizedBox(height: 12),
          if (results.isEmpty)
            EmptyState(
              title: 'No universities match',
              text: 'Try clearing a filter or searching for a different programme. New universities can be added without changing the app code.',
              icon: Icons.account_balance_outlined,
              action: OutlinedButton(
                onPressed: () => setState(() {
                  _search.clear();
                  _city = 'All';
                  _type = 'All';
                  _category = 'All';
                  _favoritesOnly = false;
                }),
                child: const Text('Reset filters'),
              ),
            )
          else
            GridWrap(
              minWidth: 285,
              maxColumns: 3,
              children: results.map((university) => UniversityCard(university: university)).toList(),
            ),
          const SizedBox(height: 18),
          DemoNote('Campus names, programmes and admission details are stored as demo records. Always open the official university portal before applying.'),
        ],
      ),
    );
  }
}

class _FilterSelect extends StatelessWidget {
  const _FilterSelect({required this.value, required this.options, required this.onChanged, this.prefix = ''});
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;
  final String prefix;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 168,
      child: Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 11),
        decoration: BoxDecoration(
          color: context.scheme.surface,
          border: Border.all(color: context.line),
          borderRadius: BorderRadius.circular(11),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: value,
            isDense: true,
            isExpanded: true,
            icon: Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: context.muted),
            style: TextStyle(fontSize: 12, color: context.scheme.onSurface),
            items: options
                .map((option) => DropdownMenuItem(
                      value: option,
                      child: Text(
                        '$prefix${option == 'All' ? 'All' : option}',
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
