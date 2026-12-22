import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'data/catalog.dart';
import 'data/models.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';
import 'widgets/common.dart';

class AppScaffold extends StatelessWidget {
  const AppScaffold({super.key, required this.active, required this.body, this.padded = true});

  final String active;
  final Widget body;
  final bool padded;

  static const _primary = [
    ('home', 'Home', '/home'),
    ('universities', 'Universities', '/universities'),
    ('programs', 'Programs', '/programs'),
    ('calculator', 'Calculator', '/calculator'),
    ('merit', 'Merit Lists', '/merit-lists'),
  ];

  int get _bottomIndex => switch (active) {
        'home' => 0,
        'universities' || 'programs' => 1,
        'calculator' => 2,
        'merit' => 3,
        'profile' => 4,
        _ => 0,
      };

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final mobile = context.compact;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: mobile ? 4 : 20,
        title: Row(
          children: [
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: InkWell(
                  onTap: () => context.go('/home'),
                  borderRadius: BorderRadius.circular(10),
                  child: BrandLockup(compact: mobile),
                ),
              ),
            ),
            if (!context.medium) ...[
              const SizedBox(width: 26),
              ..._primary.map((item) => _NavLink(
                    label: item.$2,
                    selected: active == item.$1,
                    onTap: () => context.go(item.$3),
                  )),
            ],
          ],
        ),
        actions: [
          if (!context.medium) const Padding(padding: EdgeInsets.only(right: 4), child: Pill('Demo data', color: Brand.amber)),
          IconButton(
            tooltip: 'Search',
            onPressed: () => showSearch(context: context, delegate: AppSearchDelegate(open: context.go)),
            icon: const Icon(Icons.search_rounded),
          ),
          IconButton(
            tooltip: app.dark ? 'Light mode' : 'Dark mode',
            onPressed: app.toggleDark,
            icon: Icon(app.dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 2, right: 14),
            child: InkWell(
              onTap: () => context.go('/profile'),
              customBorder: const CircleBorder(),
              child: Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: [Brand.teal, Brand.royal], begin: Alignment.topLeft, end: Alignment.bottomRight),
                ),
                child: Text(
                  initials(app.profile.fullName),
                  style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: context.line),
        ),
      ),
      drawer: context.medium ? _AppDrawer(active: active) : null,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.only(bottom: mobile ? 92 : 40),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: Padding(
                padding: EdgeInsets.fromLTRB(mobile ? 16 : 22, mobile ? 14 : 22, mobile ? 16 : 22, 0),
                child: padded ? body : body,
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: mobile
          ? NavigationBar(
              height: 68,
              selectedIndex: _bottomIndex,
              onDestinationSelected: (index) {
                final routes = ['/home', '/universities', '/calculator', '/merit-lists', '/profile'];
                context.go(routes[index]);
              },
              destinations: const [
                NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Home'),
                NavigationDestination(icon: Icon(Icons.account_balance_outlined), selectedIcon: Icon(Icons.account_balance_rounded), label: 'Universities'),
                NavigationDestination(icon: Icon(Icons.calculate_outlined), selectedIcon: Icon(Icons.calculate_rounded), label: 'Calculator'),
                NavigationDestination(icon: Icon(Icons.list_alt_outlined), selectedIcon: Icon(Icons.list_alt_rounded), label: 'Merit Lists'),
                NavigationDestination(icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded), label: 'Profile'),
              ],
            )
          : null,
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 1),
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          foregroundColor: selected ? context.scheme.primary : context.muted,
          backgroundColor: selected ? context.scheme.primaryContainer.withValues(alpha: 0.7) : Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
          minimumSize: const Size(0, 36),
          textStyle: TextStyle(fontSize: 12.8, fontWeight: selected ? FontWeight.w700 : FontWeight.w600),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
        ),
        child: Text(label),
      ),
    );
  }
}

class _AppDrawer extends StatelessWidget {
  const _AppDrawer({required this.active});
  final String active;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    const items = [
      ('home', 'Home', Icons.home_outlined, '/home'),
      ('universities', 'Universities', Icons.account_balance_outlined, '/universities'),
      ('programs', 'Programs', Icons.menu_book_outlined, '/programs'),
      ('calculator', 'Merit calculator', Icons.calculate_outlined, '/calculator'),
      ('merit', 'Merit lists', Icons.list_alt_outlined, '/merit-lists'),
      ('find', 'Find by my marks', Icons.travel_explore_rounded, '/find'),
      ('compare', 'Compare universities', Icons.balance_rounded, '/compare'),
      ('tests', 'Entry test guide', Icons.assignment_outlined, '/tests'),
      ('mcq', 'MCQ practice tests', Icons.quiz_outlined, '/mcq'),
      ('updates', 'Admission updates', Icons.notifications_none_rounded, '/updates'),
      ('profile', 'Profile', Icons.person_outline_rounded, '/profile'),
    ];
    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(padding: EdgeInsets.fromLTRB(18, 18, 18, 12), child: BrandLockup()),
            const Divider(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                children: items.map((item) {
                  final selected = active == item.$1;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: ListTile(
                      dense: true,
                      selected: selected,
                      selectedTileColor: context.scheme.primaryContainer.withValues(alpha: 0.65),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      leading: Icon(item.$3, size: 19, color: selected ? context.scheme.primary : context.muted),
                      title: Text(item.$2, style: TextStyle(fontSize: 13, fontWeight: selected ? FontWeight.w700 : FontWeight.w500)),
                      onTap: () {
                        Navigator.of(context).pop();
                        context.go(item.$4);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const Divider(),
            SwitchListTile(
              dense: true,
              value: app.dark,
              onChanged: app.setDark,
              secondary: Icon(app.dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded, size: 19),
              title: const Text('Dark mode', style: TextStyle(fontSize: 12.5)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 16),
              child: Text('Demo build · verify official data', style: TextStyle(fontSize: 10, color: context.muted)),
            ),
          ],
        ),
      ),
    );
  }
}

class AppSearchDelegate extends SearchDelegate<void> {
  AppSearchDelegate({required this.open}) : super(searchFieldLabel: 'Search universities, programmes, tests…');

  final void Function(String location) open;

  @override
  ThemeData appBarTheme(BuildContext context) {
    return Theme.of(context).copyWith(
      appBarTheme: Theme.of(context).appBarTheme.copyWith(backgroundColor: context.scheme.surface),
    );
  }

  @override
  List<Widget>? buildActions(BuildContext context) => [
        if (query.isNotEmpty)
          IconButton(
            onPressed: () => query = '',
            icon: const Icon(Icons.close_rounded),
          ),
      ];

  @override
  Widget? buildLeading(BuildContext context) => IconButton(
        onPressed: () => close(context, null),
        icon: const Icon(Icons.arrow_back_rounded),
      );

  @override
  Widget buildResults(BuildContext context) => _results(context);

  @override
  Widget buildSuggestions(BuildContext context) => _results(context);

  Widget _results(BuildContext context) {
    final q = query.trim().toLowerCase();
    final universities = Catalog.universities
        .where((u) => q.isEmpty ? u.featured : (u.name.toLowerCase().contains(q) || u.shortName.toLowerCase().contains(q) || u.city.toLowerCase().contains(q)))
        .toList();
    final programs = Catalog.programs
        .where((p) => q.isNotEmpty && (p.name.toLowerCase().contains(q) || p.category.toLowerCase().contains(q)))
        .take(8)
        .toList();
    final tests = Catalog.tests
        .where((t) => q.isNotEmpty && (t.name.toLowerCase().contains(q) || t.short.toLowerCase().contains(q)))
        .take(5)
        .toList();

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 4, 6, 8),
          child: Text(q.isEmpty ? 'POPULAR UNIVERSITIES' : 'UNIVERSITIES', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, letterSpacing: 0.8, color: context.muted)),
        ),
        ...universities.map((u) => ListTile(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              leading: Monogram(u, size: 36),
              title: Text(u.shortName, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              subtitle: Text(u.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11)),
              onTap: () {
                close(context, null);
                open('/university/${u.id}');
              },
            )),
        if (programs.isNotEmpty) ...[
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 4, 6, 8),
            child: Text('PROGRAMMES', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, letterSpacing: 0.8, color: context.muted)),
          ),
          ...programs.map((p) {
            final u = Catalog.university(p.universityId);
            return ListTile(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              leading: Icon(Icons.menu_book_outlined, color: context.scheme.primary, size: 20),
              title: Text(p.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              subtitle: Text('${u.shortName} · ${p.category}', style: const TextStyle(fontSize: 11)),
              onTap: () {
                close(context, null);
                open('/program/${p.id}');
              },
            );
          }),
        ],
        if (tests.isNotEmpty) ...[
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 4, 6, 8),
            child: Text('ENTRY TESTS', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, letterSpacing: 0.8, color: context.muted)),
          ),
          ...tests.map((t) => ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                leading: Icon(Icons.assignment_outlined, color: Brand.teal, size: 20),
                title: Text(t.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                subtitle: Text(t.org, style: const TextStyle(fontSize: 11)),
                onTap: () {
                  close(context, null);
                  open('/test/${t.id}');
                },
              )),
        ],
        if (universities.isEmpty && programs.isEmpty && tests.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text('No match for "$query". Try NUST, computer science or NET.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: context.muted)),
          ),
      ],
    );
  }
}

String initials(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  final first = parts.isNotEmpty ? parts.first[0] : 'S';
  final second = parts.length > 1 ? parts[1][0] : '';
  return '$first$second'.toUpperCase();
}

AdmissionUpdate? nextUpdateFor(University u) {
  final list = Catalog.updatesFor(u.id).where((e) => e.deadline != null).toList()
    ..sort((a, b) => a.deadline!.compareTo(b.deadline!));
  return list.isEmpty ? null : list.first;
}
