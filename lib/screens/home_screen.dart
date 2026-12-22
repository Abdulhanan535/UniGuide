import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app_shell.dart';
import '../data/catalog.dart';
import '../data/models.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _submitSearch() {
    final q = _search.text.trim();
    context.go('/universities${q.isEmpty ? '' : '?q=${Uri.encodeQueryComponent(q)}'}');
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      active: 'home',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Hero(search: _search, onSubmit: _submitSearch),
          const SizedBox(height: 22),
          GridWrap(
            minWidth: 210,
            maxColumns: 4,
            gap: 11,
            children: [
              _QuickAction(icon: Icons.account_balance_rounded, title: 'Explore universities', subtitle: '9 Islamabad institutions', route: '/universities', color: Brand.royal),
              _QuickAction(icon: Icons.menu_book_rounded, title: 'Explore programs', subtitle: '41 degree programmes', route: '/programs', color: Brand.teal),
              _QuickAction(icon: Icons.calculate_rounded, title: 'Calculate my merit', subtitle: 'University-specific formulas', route: '/calculator', color: Brand.violet),
              _QuickAction(icon: Icons.assignment_turned_in_outlined, title: 'Entry test guide', subtitle: 'NET, NAT, MDCAT & more', route: '/tests', color: Brand.amber),
              _QuickAction(icon: Icons.list_alt_rounded, title: 'Previous merit lists', subtitle: 'Compare historical closing', route: '/merit-lists', color: Brand.green),
              _QuickAction(icon: Icons.travel_explore_rounded, title: 'Find by my marks', subtitle: 'Match eligible programmes', route: '/find', color: const Color(0xFF0369A1)),
              _QuickAction(icon: Icons.balance_rounded, title: 'Compare universities', subtitle: 'Side-by-side decision table', route: '/compare', color: Brand.red),
              _QuickAction(icon: Icons.notifications_none_rounded, title: 'Admission updates', subtitle: 'Deadlines & announcements', route: '/updates', color: const Color(0xFF475569)),
            ],
          ),
          const SizedBox(height: 32),
          LayoutBuilder(builder: (context, constraints) {
            if (constraints.maxWidth < 980) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _featuredSection(),
                  const SizedBox(height: 28),
                  _deadlineSection(),
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 17, child: _featuredSection()),
                const SizedBox(width: 18),
                Expanded(flex: 9, child: _deadlineSection()),
              ],
            );
          }),
          const SizedBox(height: 30),
          SectionHeader(
            title: 'Popular programmes',
            subtitle: 'Start with what students explore most',
            actionLabel: 'All programmes',
            onAction: () => context.go('/programs'),
          ),
          GridWrap(
            minWidth: 300,
            maxColumns: 3,
            children: ['nust-cs', 'fast-cs', 'comsats-ai', 'nums-mbbs', 'air-cyber', 'iiui-bba']
                .map((id) => Catalog.maybeProgram(id))
                .whereType<Program>()
                .map((program) => ProgramCard(program: program))
                .toList(),
          ),
          const SizedBox(height: 24),
          _testStrip(),
          const SizedBox(height: 24),
          _findCta(),
        ],
      ),
    );
  }

  Widget _featuredSection() {
    final featured = Catalog.universities.where((u) => u.featured).take(4).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Featured universities',
          subtitle: 'Curated institutions in and around Islamabad',
          actionLabel: 'View all',
          onAction: () => context.go('/universities'),
        ),
        GridWrap(
          minWidth: 280,
          maxColumns: 2,
          children: featured.map((university) => UniversityCard(university: university)).toList(),
        ),
      ],
    );
  }

  Widget _deadlineSection() {
    final updates = Catalog.upcomingDeadlines.where((u) => u.deadline != null && (Catalog.daysUntil(u.deadline) ?? -1) >= 0).take(4).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Upcoming deadlines',
          actionLabel: 'All updates',
          onAction: () => context.go('/updates'),
        ),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 8),
          child: Column(
            children: [
              for (var i = 0; i < updates.length; i++) ...[
                _DeadlineRow(update: updates[i]),
                if (i != updates.length - 1) Divider(color: context.line),
              ],
              const SizedBox(height: 4),
              TextButton(
                onPressed: () => context.go('/updates'),
                child: const Text('See every deadline'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _testStrip() {
    final tests = ['net', 'ecat', 'nat', 'mdcat', 'sat', 'hat'].map(Catalog.test).toList();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Brand.navy, Color(0xFF123962)], begin: Alignment.centerLeft, end: Alignment.centerRight),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Wrap(
        spacing: 14,
        runSpacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Know your entry test', style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 15.5, fontWeight: FontWeight.w700, color: Colors.white)),
              const SizedBox(height: 3),
              Text('Accepted tests, format and official registration links.', style: TextStyle(fontSize: 11.5, color: Colors.white.withValues(alpha: 0.65))),
            ],
          ),
          ...tests.map((t) => InkWell(
                onTap: () => context.go('/test/${t.id}'),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
                  ),
                  child: Text(t.short, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFFE2EAF5))),
                ),
              )),
          InkWell(
            onTap: () => context.go('/mcq'),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text('MCQ practice', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Brand.tealDark.withValues(alpha: 0.95))),
              const SizedBox(width: 3),
              const Icon(Icons.quiz_outlined, size: 14, color: Brand.tealDark),
            ]),
          ),
          InkWell(
            onTap: () => context.go('/tests'),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text('View guide', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Brand.tealDark.withValues(alpha: 0.95))),
              const SizedBox(width: 3),
              const Icon(Icons.arrow_forward_rounded, size: 14, color: Brand.tealDark),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _findCta() {
    return AppCard(
      padding: const EdgeInsets.all(22),
      child: Wrap(
        spacing: 18,
        runSpacing: 14,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: Brand.royal.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(14)),
            child: const Icon(Icons.travel_explore_rounded, color: Brand.royal),
          ),
          SizedBox(
            width: 560,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Not sure where you stand?', style: context.texts.titleLarge),
                const SizedBox(height: 3),
                Text(
                  'Enter your Matric, Intermediate and test marks. We apply each university\'s own formula and flag programmes where your estimate meets the published minimum.',
                  style: context.texts.bodySmall?.copyWith(fontSize: 12.2),
                ),
              ],
            ),
          ),
          FilledButton.icon(
            onPressed: () => context.go('/find'),
            icon: const Icon(Icons.arrow_forward_rounded, size: 17),
            label: const Text('Find universities by my marks'),
          ),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.search, required this.onSubmit});
  final TextEditingController search;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final compact = context.compact;
    return ClipRRect(
      borderRadius: BorderRadius.circular(compact ? 22 : 28),
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF07172E), Color(0xFF0B2347), Color(0xFF123A69)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -100,
              top: -160,
              child: Container(
                width: 460,
                height: 460,
                decoration: BoxDecoration(shape: BoxShape.circle, color: Brand.teal.withValues(alpha: 0.14)),
              ),
            ),
            Positioned(
              right: 70,
              bottom: -200,
              child: Container(
                width: 380,
                height: 380,
                decoration: BoxDecoration(shape: BoxShape.circle, color: Brand.royal.withValues(alpha: 0.25)),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: compact ? 21 : 42, vertical: compact ? 27 : 38),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.09),
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Container(width: 6, height: 6, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF35E0CF))),
                      const SizedBox(width: 7),
                      Flexible(
                        child: Text(
                          'Admissions 2027 · Islamabad',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 10.8, fontWeight: FontWeight.w600, color: Colors.white.withValues(alpha: 0.82)),
                        ),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 17),
                  RichText(
                    text: TextSpan(
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: compact ? 32 : 46,
                        height: 1.06,
                        fontWeight: FontWeight.w800,
                        letterSpacing: compact ? -1.2 : -1.8,
                        color: Colors.white,
                      ),
                      children: const [
                        TextSpan(text: 'Your future. Your university.\n'),
                        TextSpan(text: 'Your decision.', style: TextStyle(color: Color(0xFF58E2D5))),
                      ],
                    ),
                  ),
                  const SizedBox(height: 13),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 620),
                    child: Text(
                      'Understand eligibility, entry tests and university-specific merit formulas before you apply — with an official source on every record.',
                      style: TextStyle(fontSize: compact ? 13 : 14.5, height: 1.6, color: const Color(0xFFB9CBE2)),
                    ),
                  ),
                  const SizedBox(height: 22),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 660),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(13, 5, 5, 5),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.28), blurRadius: 30, offset: const Offset(0, 18))],
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.search_rounded, size: 20, color: Color(0xFF6B7790)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: search,
                              onSubmitted: (_) => onSubmit(),
                              textInputAction: TextInputAction.search,
                              style: const TextStyle(fontSize: 13.5, color: Brand.ink),
                              decoration: const InputDecoration(
                                hintText: 'Search NUST, computer science, MBBS…',
                                hintStyle: TextStyle(color: Color(0xFF8490A5), fontSize: 13),
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                filled: false,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                          FilledButton(
                            onPressed: onSubmit,
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 38),
                              backgroundColor: Brand.royal,
                              padding: const EdgeInsets.symmetric(horizontal: 15),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            child: const Text('Search', style: TextStyle(fontSize: 12.5)),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 11),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text('Popular:', style: TextStyle(fontSize: 10.8, color: Colors.white.withValues(alpha: 0.55))),
                      _heroChip('NUST', () => context.go('/university/nust')),
                      _heroChip('FAST CS', () => context.go('/program/fast-cs')),
                      _heroChip('MBBS', () => context.go('/program/nums-mbbs')),
                      _heroChip('Merit calculator', () => context.go('/calculator')),
                      _heroChip('Find by marks', () => context.go('/find')),
                    ],
                  ),
                  const SizedBox(height: 26),
                  Container(
                    padding: const EdgeInsets.only(top: 18),
                    decoration: BoxDecoration(border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.12)))),
                    child: Wrap(
                      spacing: compact ? 24 : 42,
                      runSpacing: 14,
                      children: [
                        _stat('9', 'Universities'),
                        _stat('41', 'Programmes'),
                        _stat('15', 'Entry tests'),
                        _stat('2024–27', 'Admission data'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _heroChip(String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(99),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
        ),
        child: Text(label, style: const TextStyle(fontSize: 10.8, fontWeight: FontWeight.w500, color: Color(0xFFDCE7F6))),
      ),
    );
  }

  Widget _stat(String value, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: const TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 21, fontWeight: FontWeight.w800, letterSpacing: -0.5, color: Colors.white)),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(fontSize: 10.8, color: Colors.white.withValues(alpha: 0.58))),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.icon, required this.title, required this.subtitle, required this.route, required this.color});
  final IconData icon;
  final String title;
  final String subtitle;
  final String route;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      onTap: () => context.go(route),
      radius: 15,
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(color: color.withValues(alpha: context.isDark ? 0.18 : 0.10), borderRadius: BorderRadius.circular(11)),
            child: Icon(icon, size: 19, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.texts.titleSmall?.copyWith(fontSize: 12.4, height: 1.25)),
                const SizedBox(height: 2),
                Text(subtitle, style: TextStyle(fontSize: 10.3, color: context.muted), maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DeadlineRow extends StatelessWidget {
  const _DeadlineRow({required this.update});
  final AdmissionUpdate update;

  @override
  Widget build(BuildContext context) {
    final date = Catalog.parseDate(update.deadline)!;
    final days = Catalog.daysUntil(update.deadline) ?? 0;
    const months = ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'];
    final university = Catalog.university(update.universityId);
    return InkWell(
      onTap: () => context.go('/university/${university.id}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 48,
              decoration: BoxDecoration(color: context.softSurface, borderRadius: BorderRadius.circular(10)),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(months[date.month - 1], style: const TextStyle(fontSize: 8.5, fontWeight: FontWeight.w800, letterSpacing: 0.6, color: Brand.red)),
                  Text('${date.day}', style: context.texts.headlineSmall?.copyWith(fontSize: 17)),
                ],
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(update.title, style: context.texts.titleSmall?.copyWith(fontSize: 12, height: 1.35), maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 3),
                  Text('${university.shortName} · ${update.category}', style: TextStyle(fontSize: 10.2, color: context.muted)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Pill('$days d', color: Brand.amber),
          ],
        ),
      ),
    );
  }
}
