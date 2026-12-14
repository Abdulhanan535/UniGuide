import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../app_shell.dart';
import '../data/catalog.dart';
import '../data/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _matricO = TextEditingController();
  final _matricT = TextEditingController();
  final _interO = TextEditingController();
  final _interT = TextEditingController();
  final _testO = TextEditingController();
  final _testT = TextEditingController();

  String _background = 'Pre-Engineering';
  String _discipline = 'Computing';
  String _testId = 'net';
  bool _ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    final profile = AppScope.of(context).profile;
    _name.text = profile.fullName;
    _email.text = profile.email;
    _matricO.text = profile.matricO;
    _matricT.text = profile.matricT;
    _interO.text = profile.interO;
    _interT.text = profile.interT;
    _testO.text = profile.testO;
    _testT.text = profile.testT;
    _background = profile.background;
    _discipline = profile.discipline;
    _testId = profile.testId;
    _ready = true;
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _matricO.dispose();
    _matricT.dispose();
    _interO.dispose();
    _interT.dispose();
    _testO.dispose();
    _testT.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final app = AppScope.of(context);
    final profile = StudentProfile(
      fullName: _name.text.trim().isEmpty ? 'Student' : _name.text.trim(),
      email: _email.text.trim(),
      background: _background,
      matricO: _matricO.text.trim(),
      matricT: _matricT.text.trim(),
      interO: _interO.text.trim(),
      interT: _interT.text.trim(),
      testId: _testId,
      testO: _testO.text.trim(),
      testT: _testT.text.trim(),
      discipline: _discipline,
    );
    await app.updateProfile(profile);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile saved on this device.')));
  }

  Future<void> _showExport() async {
    final app = AppScope.of(context);
    final data = app.exportJson();
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Export my data', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        content: SizedBox(
          width: 520,
          child: SingleChildScrollView(
            child: SelectableText(data, style: const TextStyle(fontFamily: 'monospace', fontSize: 10.5, height: 1.5)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: data));
              if (context.mounted) Navigator.of(context).pop();
            },
            child: const Text('Copy JSON'),
          ),
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Close')),
        ],
      ),
    );
  }

  Future<void> _confirmClear() async {
    final app = AppScope.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear local data?', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        content: const Text(
          'This removes your saved favourites, calculations and profile from this browser. It cannot be undone.',
          style: TextStyle(fontSize: 13, height: 1.5),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Clear data')),
        ],
      ),
    );
    if (confirmed != true) return;
    await app.clearLocalData();
    if (!mounted) return;
    setState(() {
      _name.text = app.profile.fullName;
      _email.text = app.profile.email;
      _matricO.text = app.profile.matricO;
      _matricT.text = app.profile.matricT;
      _interO.text = app.profile.interO;
      _interT.text = app.profile.interT;
      _testO.text = app.profile.testO;
      _testT.text = app.profile.testT;
      _background = app.profile.background;
      _discipline = app.profile.discipline;
      _testId = app.profile.testId;
    });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Local data cleared.')));
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) return const SizedBox.shrink();
    final app = AppScope.of(context);
    final favorites = Catalog.universities.where((u) => app.isFavorite(u.id)).toList();
    final saved = app.saved;
    final initialsLocal = initials(_name.text.trim().isEmpty ? 'Student' : _name.text);

    return AppScaffold(
      active: 'profile',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PageHeader(
            title: 'Student profile',
            subtitle: 'Your saved marks, favourite universities and calculations live in this browser. Sign-in is simulated for the demo.',
          ),
          LayoutBuilder(builder: (context, constraints) {
            final main = Column(
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Expanded(child: Text('Personal details', style: context.texts.headlineSmall?.copyWith(fontSize: 17))),
                        const SizedBox(width: 8),
                        const Pill('Demo account', color: Brand.amber),
                      ]),
                      const SizedBox(height: 13),
                      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Expanded(child: LabeledField(label: 'Full name', child: TextField(controller: _name, onChanged: (_) => setState(() {}), decoration: const InputDecoration(hintText: 'Ayesha Khan')))),
                        const SizedBox(width: 10),
                        Expanded(child: LabeledField(label: 'Email', child: TextField(controller: _email, decoration: const InputDecoration(hintText: 'you@example.com')))),
                      ]),
                      const SizedBox(height: 11),
                      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Expanded(
                          child: LabeledField(
                            label: 'Academic background',
                            child: _Picker(
                              value: _background,
                              options: Catalog.backgrounds,
                              display: (value) => value,
                              onChanged: (value) => setState(() => _background = value),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: LabeledField(
                            label: 'Interest area',
                            child: _Picker(
                              value: _discipline,
                              options: const ['Computing', 'Engineering', 'Business', 'Medical', 'Sciences', 'Social Sciences'],
                              display: (value) => value,
                              onChanged: (value) => setState(() => _discipline = value),
                            ),
                          ),
                        ),
                      ]),
                    ],
                  ),
                ),
                const SizedBox(height: 13),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Academic marks', style: context.texts.headlineSmall?.copyWith(fontSize: 17)),
                      const SizedBox(height: 4),
                      Text('These values pre-fill the merit calculator and find-by-marks screens.', style: context.texts.bodySmall?.copyWith(fontSize: 11)),
                      const SizedBox(height: 13),
                      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Expanded(child: PercentPairField(label: 'Matric / O-Level', obtained: _matricO, total: _matricT, obtainedKey: 'p-matricO', totalKey: 'p-matricT')),
                        const SizedBox(width: 10),
                        Expanded(child: PercentPairField(label: 'Intermediate / A-Level', obtained: _interO, total: _interT, obtainedKey: 'p-interO', totalKey: 'p-interT')),
                      ]),
                      const SizedBox(height: 11),
                      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Expanded(
                          child: LabeledField(
                            label: 'Entry test',
                            child: _Picker(
                              value: _testId,
                              options: Catalog.tests.map((t) => t.id).toList(),
                              display: (value) => '${Catalog.test(value).short} — ${Catalog.test(value).name}',
                              onChanged: (value) => setState(() => _testId = value),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: TextField(controller: _testO, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Test obtained'))),
                        const SizedBox(width: 8),
                        Expanded(child: TextField(controller: _testT, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Test total'))),
                      ]),
                      const SizedBox(height: 8),
                      if (_background == 'A-Level')
                        const DemoNote('Enter IBCC equivalence marks so your A-Level record is comparable to the Pakistani percentage formulas.', icon: Icons.school_outlined, tone: Brand.royal),
                      const SizedBox(height: 12),
                      Wrap(spacing: 8, runSpacing: 8, children: [
                        FilledButton.icon(onPressed: _save, icon: const Icon(Icons.save_outlined, size: 16), label: const Text('Save profile')),
                        OutlinedButton.icon(
                          onPressed: () => context.go('/calculator'),
                          icon: const Icon(Icons.calculate_outlined, size: 16),
                          label: const Text('Open calculator'),
                        ),
                      ]),
                    ],
                  ),
                ),
                const SizedBox(height: 13),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Expanded(child: Text('Saved calculations', style: context.texts.headlineSmall?.copyWith(fontSize: 17), maxLines: 1, overflow: TextOverflow.ellipsis)),
                        const SizedBox(width: 8),
                        Pill('${saved.length}', color: Brand.royal),
                      ]),
                      const SizedBox(height: 4),
                      Text('Estimates you saved from the merit calculator.', style: context.texts.bodySmall?.copyWith(fontSize: 11)),
                      const SizedBox(height: 10),
                      if (saved.isEmpty)
                        Text('No saved calculations yet. Run the calculator and tap “Save calculation”.', style: context.texts.bodySmall?.copyWith(fontSize: 11.5))
                      else
                        ...saved.map((calc) {
                          final program = Catalog.maybeProgram(calc.programId);
                          final university = Catalog.university(calc.universityId);
                          final closing = program?.closing2025;
                          final diff = closing == null ? null : calc.aggregate - closing;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Container(
                              padding: const EdgeInsets.all(11),
                              decoration: BoxDecoration(color: context.scheme.surfaceContainerHighest.withValues(alpha: 0.5), border: Border.all(color: context.line), borderRadius: BorderRadius.circular(11)),
                              child: Row(children: [
                                Monogram(university, size: 34),
                                const SizedBox(width: 9),
                                Expanded(
                                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Text(program?.name ?? calc.programId, style: context.texts.titleSmall?.copyWith(fontSize: 11.8), maxLines: 1, overflow: TextOverflow.ellipsis),
                                    Text('${university.shortName} · ${calc.session}', style: TextStyle(fontSize: 9.6, color: context.muted)),
                                  ]),
                                ),
                                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                                  Text('${one(calc.aggregate, 2)}%', style: context.texts.titleSmall?.copyWith(fontSize: 12.5)),
                                  if (diff != null)
                                    Text(
                                      '${diff >= 0 ? '+' : ''}${one(diff)} vs 2025',
                                      style: TextStyle(fontSize: 8.6, color: diff >= 0 ? Brand.green : Brand.red),
                                    ),
                                ]),
                                IconButton(
                                  onPressed: () => app.deleteCalculation(calc.id),
                                  tooltip: 'Delete',
                                  icon: const Icon(Icons.delete_outline_rounded, size: 17),
                                  visualDensity: VisualDensity.compact,
                                ),
                              ]),
                            ),
                          );
                        }),
                    ],
                  ),
                ),
              ],
            );

            final side = Column(
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Container(
                          width: 52,
                          height: 52,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [Brand.teal, Brand.royal], begin: Alignment.topLeft, end: Alignment.bottomRight)),
                          child: Text(initialsLocal, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(_name.text.trim().isEmpty ? 'Student' : _name.text, style: context.texts.titleLarge?.copyWith(fontSize: 15), maxLines: 1, overflow: TextOverflow.ellipsis),
                            Text(_email.text.trim().isEmpty ? 'No email saved' : _email.text, style: context.texts.bodySmall?.copyWith(fontSize: 10.3), maxLines: 1, overflow: TextOverflow.ellipsis),
                          ]),
                        ),
                      ]),
                      const SizedBox(height: 12),
                      InfoRow(label: 'Background', value: _background),
                      InfoRow(label: 'Interest area', value: _discipline),
                      InfoRow(label: 'Favourites', value: '${favorites.length} universities'),
                      InfoRow(label: 'Saved estimates', value: '${saved.length}'),
                    ],
                  ),
                ),
                const SizedBox(height: 13),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Expanded(child: Text('Favourite universities', style: context.texts.titleLarge?.copyWith(fontSize: 15), maxLines: 1, overflow: TextOverflow.ellipsis)),
                        const SizedBox(width: 8),
                        Pill('${favorites.length}', color: Brand.red),
                      ]),
                      const SizedBox(height: 8),
                      if (favorites.isEmpty)
                        Text('Tap the heart on any university card to save it here.', style: context.texts.bodySmall?.copyWith(fontSize: 11))
                      else
                        ...favorites.map((u) => Padding(
                              padding: const EdgeInsets.only(bottom: 7),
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
                    ],
                  ),
                ),
                const SizedBox(height: 13),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Preferences & data', style: context.texts.titleLarge?.copyWith(fontSize: 15)),
                      const SizedBox(height: 4),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        value: app.dark,
                        onChanged: app.setDark,
                        title: const Text('Dark mode', style: TextStyle(fontSize: 12.3)),
                        secondary: Icon(app.dark ? Icons.dark_mode_rounded : Icons.light_mode_rounded, size: 18),
                      ),
                      const Divider(),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        leading: const Icon(Icons.download_outlined, size: 18),
                        title: const Text('Export my data', style: TextStyle(fontSize: 12.3)),
                        subtitle: const Text('JSON of profile, favourites and calculations', style: TextStyle(fontSize: 9.8)),
                        trailing: const Icon(Icons.chevron_right_rounded, size: 17),
                        onTap: _showExport,
                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        leading: const Icon(Icons.delete_outline_rounded, size: 18, color: Brand.red),
                        title: const Text('Clear local data', style: TextStyle(fontSize: 12.3, color: Brand.red)),
                        trailing: const Icon(Icons.chevron_right_rounded, size: 17),
                        onTap: _confirmClear,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 13),
                const DemoNote(
                  'This demo stores everything in browser storage. No account is created and nothing is uploaded. Production would use Firebase Authentication and Firestore with role-based access.',
                ),
              ],
            );

            if (constraints.maxWidth < 900) {
              return Column(children: [main, const SizedBox(height: 14), side]);
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 15, child: main),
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

class _Picker extends StatelessWidget {
  const _Picker({required this.value, required this.options, required this.display, required this.onChanged});

  final String value;
  final List<String> options;
  final String Function(String) display;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final safe = options.contains(value) ? value : options.first;
    return Container(
      height: 44,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(color: context.scheme.surface, border: Border.all(color: context.line), borderRadius: BorderRadius.circular(11)),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: safe,
          isExpanded: true,
          isDense: true,
          icon: Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: context.muted),
          style: TextStyle(fontSize: 12.3, color: context.scheme.onSurface),
          items: options
              .map((option) => DropdownMenuItem(
                    value: option,
                    child: Text(display(option), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.3)),
                  ))
              .toList(),
          onChanged: (next) {
            if (next != null) onChanged(next);
          },
        ),
      ),
    );
  }
}
