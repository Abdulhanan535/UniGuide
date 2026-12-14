import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app_shell.dart';
import '../data/catalog.dart';
import '../data/models.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class UpdatesScreen extends StatefulWidget {
  const UpdatesScreen({super.key});

  @override
  State<UpdatesScreen> createState() => _UpdatesScreenState();
}

class _UpdatesScreenState extends State<UpdatesScreen> {
  String _category = 'All';
  String _university = 'All';

  @override
  Widget build(BuildContext context) {
    const categories = ['All', 'Admissions', 'Entry Test', 'Merit List'];
    final updates = Catalog.updates.where((u) {
      if (_category != 'All' && u.category != _category) return false;
      if (_university != 'All' && u.universityId != _university) return false;
      return true;
    }).toList()
      ..sort((a, b) => b.published.compareTo(a.published));

    final deadlines = Catalog.upcomingDeadlines.where((u) => (Catalog.daysUntil(u.deadline) ?? -1) >= 0).toList();
    final next = deadlines.isEmpty ? null : deadlines.first;

    return AppScaffold(
      active: 'updates',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PageHeader(
            title: 'Admission updates',
            subtitle: 'Deadlines, entry-test registration windows and merit announcements from the demo catalogue, each with a publication date and source.',
          ),
          if (next != null)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Brand.navy, Color(0xFF143C68)], begin: Alignment.centerLeft, end: Alignment.centerRight),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Wrap(
                spacing: 18,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(13)),
                    child: const Icon(Icons.alarm_rounded, color: Color(0xFF58E2D5)),
                  ),
                  SizedBox(
                    width: 520,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Next deadline', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.8, color: Colors.white.withValues(alpha: 0.6))),
                        const SizedBox(height: 3),
                        Text(next.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
                        const SizedBox(height: 3),
                        Text(
                          '${Catalog.university(next.universityId).shortName} · closes ${Catalog.formatDate(next.deadline)}',
                          style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.72)),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                    decoration: BoxDecoration(color: Brand.teal.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(11), border: Border.all(color: Brand.teal.withValues(alpha: 0.35))),
                    child: Text(
                      '${Catalog.daysUntil(next.deadline) ?? 0} days left',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF8FF0E6)),
                    ),
                  ),
                  FilledButton(
                    onPressed: () => launchExternal(next.sourceUrl),
                    style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Brand.navy),
                    child: const Text('Official notice'),
                  ),
                ],
              ),
            ),
          AppCard(
            padding: const EdgeInsets.all(12),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ...categories.map((category) {
                  final selected = _category == category;
                  final count = category == 'All' ? Catalog.updates.length : Catalog.updates.where((u) => u.category == category).length;
                  return ChoiceChip(
                    selected: selected,
                    onSelected: (_) => setState(() => _category = category),
                    label: Text('$category  $count'),
                    labelStyle: TextStyle(fontSize: 11.2, fontWeight: selected ? FontWeight.w700 : FontWeight.w500, color: selected ? context.scheme.primary : context.muted),
                    selectedColor: context.scheme.primaryContainer,
                    backgroundColor: context.scheme.surface,
                    side: BorderSide(color: selected ? context.scheme.primary : context.line),
                    showCheckmark: false,
                  );
                }),
                Container(
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 11),
                  decoration: BoxDecoration(color: context.scheme.surface, border: Border.all(color: context.line), borderRadius: BorderRadius.circular(99)),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _university,
                      isDense: true,
                      icon: Icon(Icons.keyboard_arrow_down_rounded, size: 17, color: context.muted),
                      style: TextStyle(fontSize: 11.5, color: context.scheme.onSurface),
                      items: [
                        const DropdownMenuItem(value: 'All', child: Text('All universities', style: TextStyle(fontSize: 11.5))),
                        ...Catalog.universities.map((u) => DropdownMenuItem(value: u.id, child: Text(u.shortName, style: const TextStyle(fontSize: 11.5)))),
                      ],
                      onChanged: (value) {
                        if (value != null) setState(() => _university = value);
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: Text('${updates.length} announcement${updates.length == 1 ? '' : 's'}', style: context.texts.titleSmall?.copyWith(fontSize: 12.5))),
              const SizedBox(width: 8),
              const Pill('Verified records', color: Brand.green),
            ],
          ),
          const SizedBox(height: 11),
          if (updates.isEmpty)
            EmptyState(
              title: 'No updates match',
              text: 'Try a different category or university. The catalogue only holds announcements that were seeded with a source.',
              icon: Icons.notifications_none_rounded,
              action: OutlinedButton(
                onPressed: () => setState(() {
                  _category = 'All';
                  _university = 'All';
                }),
                child: const Text('Reset filters'),
              ),
            )
          else
            ...updates.map((update) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _UpdateCard(update: update),
                )),
          const SizedBox(height: 10),
          const DemoNote(
            'Announcements are demo records with illustrative dates. Verify every deadline on the official admission portal before acting. UniGuide never guarantees admission.',
          ),
        ],
      ),
    );
  }
}

class _UpdateCard extends StatelessWidget {
  const _UpdateCard({required this.update});
  final AdmissionUpdate update;

  @override
  Widget build(BuildContext context) {
    final university = Catalog.university(update.universityId);
    final days = Catalog.daysUntil(update.deadline);
    final color = update.category == 'Admissions'
        ? Brand.royal
        : update.category == 'Entry Test'
            ? Brand.amber
            : Brand.green;
    return AppCard(
      padding: const EdgeInsets.all(16),
      onTap: () => context.go('/university/${university.id}'),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: color.withValues(alpha: context.isDark ? 0.16 : 0.09), borderRadius: BorderRadius.circular(11)),
            child: Icon(
              update.category == 'Entry Test'
                  ? Icons.assignment_outlined
                  : update.category == 'Merit List'
                      ? Icons.list_alt_rounded
                      : Icons.campaign_outlined,
              size: 20,
              color: color,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(spacing: 6, runSpacing: 5, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  Pill(update.category, color: color),
                  Pill(university.shortName, color: context.muted),
                  Pill(update.session, color: Brand.violet),
                  if (update.deadline != null)
                    Pill(
                      days == null || days < 0 ? 'Closed' : days == 0 ? 'Due today' : '$days days left',
                      color: days == null || days < 0 ? context.muted : days <= 14 ? Brand.red : Brand.amber,
                    ),
                ]),
                const SizedBox(height: 7),
                Text(update.title, style: context.texts.titleMedium?.copyWith(fontSize: 13.4)),
                const SizedBox(height: 3),
                Text(update.description, style: context.texts.bodySmall?.copyWith(fontSize: 11.4, height: 1.5)),
                const SizedBox(height: 9),
                Wrap(spacing: 12, runSpacing: 5, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  MiniMeta(Icons.event_outlined, 'Published ${shortDate(update.published)}', size: 10.3),
                  if (update.deadline != null) MiniMeta(Icons.event_busy_outlined, 'Deadline ${shortDate(update.deadline)}', size: 10.3),
                  MiniMeta(Icons.verified_outlined, 'Verified ${shortDate(update.verified)}', size: 10.3),
                ]),
                const SizedBox(height: 7),
                Wrap(spacing: 12, runSpacing: 2, children: [
                  TextButton.icon(
                    onPressed: () => launchExternal(update.sourceUrl),
                    icon: const Icon(Icons.open_in_new_rounded, size: 13),
                    label: const Text('Official source', style: TextStyle(fontSize: 10.8)),
                    style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 26)),
                  ),
                  TextButton(
                    onPressed: () => context.go('/university/${university.id}'),
                    style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 26)),
                    child: const Text('University', style: TextStyle(fontSize: 10.8)),
                  ),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
