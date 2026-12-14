import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/catalog.dart';
import '../data/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

String pkr(int value) => 'PKR ${value.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}';
String one(double? value, [int digits = 1]) => value == null ? '—' : value.toStringAsFixed(digits);
String shortDate(String? iso) => Catalog.formatDate(iso);

Color typeColor(String type) =>
    type == 'Public' ? Brand.green : type == 'Private' ? Brand.violet : Brand.amber;

class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.padding = const EdgeInsets.all(20), this.onTap, this.color, this.radius = 18});

  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color? color;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(color: context.line),
    );
    return Container(
      decoration: BoxDecoration(
        color: color ?? context.scheme.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: context.line),
        boxShadow: [
          BoxShadow(
            color: context.isDark ? Colors.black.withValues(alpha: 0.25) : const Color(0x0A0B1E3C),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        shape: shape,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(radius),
          hoverColor: context.softSurface.withValues(alpha: 0.6),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

class Pill extends StatelessWidget {
  const Pill(this.label, {super.key, this.icon, this.color, this.background, this.filled = false});

  final String label;
  final IconData? icon;
  final Color? color;
  final Color? background;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final c = color ?? context.muted;
    final bg = background ?? (filled ? c : c.withValues(alpha: context.isDark ? 0.16 : 0.10));
    final fg = filled ? Colors.white : c;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 12, color: fg), const SizedBox(width: 4)],
          Text(label, style: TextStyle(fontSize: 10.6, height: 1.2, fontWeight: FontWeight.w600, color: fg)),
        ],
      ),
    );
  }
}

class TypePill extends StatelessWidget {
  const TypePill(this.type, {super.key});
  final String type;
  @override
  Widget build(BuildContext context) => Pill(type, color: typeColor(type));
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.subtitle, this.actionLabel, this.onAction});

  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.texts.headlineSmall),
                if (subtitle != null) ...[
                  const SizedBox(height: 3),
                  Text(subtitle!, style: context.texts.bodySmall),
                ],
              ],
            ),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(
              onPressed: onAction,
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text(actionLabel!),
                const SizedBox(width: 3),
                const Icon(Icons.arrow_forward_rounded, size: 15),
              ]),
            ),
        ],
      ),
    );
  }
}

class PageHeader extends StatelessWidget {
  const PageHeader({super.key, required this.title, required this.subtitle, this.action});

  final String title;
  final String subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: context.compact ? context.texts.headlineMedium : context.texts.displaySmall),
        const SizedBox(height: 6),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Text(subtitle, style: context.texts.bodyMedium?.copyWith(fontSize: 13.5, height: 1.55)),
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 20),
      child: context.compact || action == null
          ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [content, if (action != null) ...[const SizedBox(height: 14), action!]])
          : Row(crossAxisAlignment: CrossAxisAlignment.end, children: [Expanded(child: content), action!]),
    );
  }
}

class GridWrap extends StatelessWidget {
  const GridWrap({super.key, required this.children, this.minWidth = 320, this.gap = 14, this.maxColumns = 3});

  final List<Widget> children;
  final double minWidth;
  final double gap;
  final int maxColumns;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(builder: (context, constraints) {
      final width = constraints.maxWidth;
      var cols = ((width + gap) / (minWidth + gap)).floor();
      cols = cols.clamp(1, maxColumns);
      final itemWidth = (width - gap * (cols - 1)) / cols;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: children.map((child) => SizedBox(width: itemWidth, child: child)).toList(),
      );
    });
  }
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 38});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Brand.royal, Brand.navy], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(size * 0.3),
        boxShadow: [BoxShadow(color: Brand.royal.withValues(alpha: 0.35), blurRadius: 14, offset: const Offset(0, 5))],
      ),
      child: Icon(Icons.school_rounded, color: Colors.white, size: size * 0.55),
    );
  }
}

class BrandLockup extends StatelessWidget {
  const BrandLockup({super.key, this.compact = false});
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        BrandMark(size: compact ? 36 : 39),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            RichText(
              text: TextSpan(
                style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: compact ? 15 : 16.5, fontWeight: FontWeight.w800, letterSpacing: -0.4, color: context.scheme.onSurface),
                children: const [
                  TextSpan(text: 'UniGuide '),
                  TextSpan(text: 'Pakistan', style: TextStyle(color: Brand.royal)),
                ],
              ),
            ),
            if (!compact)
              Text('YOUR FUTURE. YOUR DECISION.', style: TextStyle(fontSize: 8.3, letterSpacing: 1.1, fontWeight: FontWeight.w600, color: context.muted)),
          ],
        ),
      ],
    );
  }
}

class Monogram extends StatelessWidget {
  const Monogram(this.university, {super.key, this.size = 50, this.fontSize});
  final University university;
  final double size;
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(university.color1), Color(university.color2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: [BoxShadow(color: Color(university.color1).withValues(alpha: 0.25), blurRadius: 12, offset: const Offset(0, 5))],
      ),
      alignment: Alignment.center,
      child: Text(
        university.monogram,
        style: TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontSize: fontSize ?? size * 0.34,
          fontWeight: FontWeight.w800,
          color: Colors.white,
          letterSpacing: -0.4,
        ),
      ),
    );
  }
}

class DemoNote extends StatelessWidget {
  const DemoNote(this.text, {super.key, this.icon = Icons.info_outline_rounded, this.tone = Brand.amber});
  final String text;
  final IconData icon;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    final bg = Color.alphaBlend(tone.withValues(alpha: context.isDark ? 0.14 : 0.08), context.scheme.surface);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: tone.withValues(alpha: 0.28)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: tone),
          const SizedBox(width: 9),
          Expanded(
            child: Text.rich(
              TextSpan(text: text),
              style: TextStyle(fontSize: 11.8, height: 1.55, color: context.scheme.onSurface.withValues(alpha: 0.82)),
            ),
          ),
        ],
      ),
    );
  }
}

class InfoRow extends StatelessWidget {
  const InfoRow({super.key, required this.label, required this.value, this.valueColor});
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: context.texts.bodySmall?.copyWith(fontSize: 12.2))),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: context.texts.titleSmall?.copyWith(fontSize: 12.2, color: valueColor),
            ),
          ),
        ],
      ),
    );
  }
}

class MiniMeta extends StatelessWidget {
  const MiniMeta(this.icon, this.text, {super.key, this.size = 11.3});
  final IconData icon;
  final String text;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: size + 1, color: context.muted),
        const SizedBox(width: 4),
        Flexible(child: Text(text, style: TextStyle(fontSize: size, color: context.muted, height: 1.3))),
      ],
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.title, required this.text, this.icon = Icons.search_rounded, this.action});
  final String title;
  final String text;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 42, horizontal: 24),
      decoration: BoxDecoration(
        color: context.scheme.surfaceContainerHighest.withValues(alpha: 0.55),
        border: Border.all(color: context.line),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(color: context.softSurface, borderRadius: BorderRadius.circular(13)),
            child: Icon(icon, color: context.muted, size: 22),
          ),
          const SizedBox(height: 12),
          Text(title, style: context.texts.titleLarge?.copyWith(fontSize: 15)),
          const SizedBox(height: 5),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Text(text, textAlign: TextAlign.center, style: context.texts.bodySmall?.copyWith(fontSize: 12.2, height: 1.55)),
          ),
          if (action != null) ...[const SizedBox(height: 14), action!],
        ],
      ),
    );
  }
}

class LabeledField extends StatelessWidget {
  const LabeledField({super.key, required this.label, required this.child, this.hint, this.required = false});
  final String label;
  final Widget child;
  final String? hint;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11.6, fontWeight: FontWeight.w600, color: context.muted),
              ),
            ),
            if (required) const Text(' *', style: TextStyle(color: Brand.red, fontSize: 11.6)),
          ],
        ),
        const SizedBox(height: 6),
        child,
        if (hint != null) ...[
          const SizedBox(height: 4),
          Text(hint!, style: TextStyle(fontSize: 10.6, color: context.muted.withValues(alpha: 0.85), height: 1.4)),
        ],
      ],
    );
  }
}

class PercentPairField extends StatelessWidget {
  const PercentPairField({
    super.key,
    required this.label,
    required this.obtained,
    required this.total,
    this.obtainedKey,
    this.totalKey,
  });

  final String label;
  final TextEditingController obtained;
  final TextEditingController total;
  final String? obtainedKey;
  final String? totalKey;

  @override
  Widget build(BuildContext context) {
    final obtainedField = TextField(
      key: obtainedKey == null ? null : ValueKey(obtainedKey),
      controller: obtained,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: const InputDecoration(hintText: 'Obtained', isDense: true),
    );
    final totalField = TextField(
      key: totalKey == null ? null : ValueKey(totalKey),
      controller: total,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: const InputDecoration(hintText: 'Total', isDense: true),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 11.6, fontWeight: FontWeight.w600, color: context.muted)),
        const SizedBox(height: 6),
        LayoutBuilder(builder: (context, constraints) {
          if (constraints.maxWidth < 220) {
            return Column(
              children: [
                obtainedField,
                const SizedBox(height: 6),
                totalField,
              ],
            );
          }
          return Row(
            children: [
              Expanded(child: obtainedField),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text('/', style: TextStyle(color: context.muted, fontSize: 12)),
              ),
              Expanded(child: totalField),
            ],
          );
        }),
      ],
    );
  }
}

class UniversityCard extends StatelessWidget {
  const UniversityCard({super.key, required this.university});
  final University university;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final programs = Catalog.programsFor(university.id);
    final categories = programs.map((p) => p.category).toSet().take(2).toList();
    return AppCard(
      onTap: () => context.go('/university/${university.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Monogram(university),
              const Spacer(),
              InkWell(
                onTap: () => app.toggleFavorite(university.id),
                borderRadius: BorderRadius.circular(99),
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Icon(
                    app.isFavorite(university.id) ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    size: 19,
                    color: app.isFavorite(university.id) ? Brand.red : context.muted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Text(university.shortName, style: context.texts.titleLarge, maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 3),
          Text(university.name, style: context.texts.bodySmall?.copyWith(fontSize: 11.2), maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 9),
          MiniMeta(Icons.place_outlined, '${university.city} · ${university.campus}', size: 10.8),
          const SizedBox(height: 11),
          Wrap(
            spacing: 5,
            runSpacing: 5,
            children: [
              TypePill(university.type),
              ...categories.map((c) => Pill(c, color: context.muted)),
            ],
          ),
          const SizedBox(height: 13),
          Divider(color: context.line),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: Text('${programs.length} programmes', style: TextStyle(fontSize: 11.2, color: context.muted), maxLines: 1, overflow: TextOverflow.ellipsis)),
              const SizedBox(width: 8),
              Text('View profile', style: TextStyle(fontSize: 11.4, fontWeight: FontWeight.w600, color: context.scheme.primary)),
              const SizedBox(width: 3),
              Icon(Icons.arrow_forward_rounded, size: 14, color: context.scheme.primary),
            ],
          ),
        ],
      ),
    );
  }
}

class ProgramCard extends StatelessWidget {
  const ProgramCard({super.key, required this.program});
  final Program program;

  @override
  Widget build(BuildContext context) {
    final university = Catalog.university(program.universityId);
    return AppCard(
      onTap: () => context.go('/program/${program.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(program.name, style: context.texts.titleLarge, maxLines: 2, overflow: TextOverflow.ellipsis)),
              const SizedBox(width: 8),
              Pill(program.category, color: Brand.royal),
            ],
          ),
          const SizedBox(height: 3),
          Text('${university.shortName} · ${university.city}', style: context.texts.bodySmall?.copyWith(fontSize: 11.2)),
          const SizedBox(height: 11),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: [
              MiniMeta(Icons.schedule_rounded, program.duration),
              MiniMeta(Icons.school_outlined, program.degree),
              MiniMeta(Icons.adjust_rounded, 'Min ${program.minInter.toStringAsFixed(0)}%'),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 5,
            runSpacing: 5,
            children: program.tests.isEmpty
                ? [Pill('No test listed', color: context.muted)]
                : program.tests.map((id) => Pill(Catalog.test(id).short, color: Brand.teal)).toList(),
          ),
          const SizedBox(height: 13),
          Divider(color: context.line),
          const SizedBox(height: 9),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(program.closing2025 == null ? '—' : '${one(program.closing2025)}%', style: context.texts.titleLarge?.copyWith(fontSize: 15)),
                    Text('Fall 2025 closing · illustrative', style: TextStyle(fontSize: 9, color: context.muted), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Row(mainAxisSize: MainAxisSize.min, children: [
                Text('Details', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: context.scheme.primary)),
                const SizedBox(width: 3),
                Icon(Icons.arrow_forward_rounded, size: 14, color: context.scheme.primary),
              ]),
            ],
          ),
        ],
      ),
    );
  }
}

class UpdateTile extends StatelessWidget {
  const UpdateTile({super.key, required this.update, this.compact = false});
  final AdmissionUpdate update;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final university = Catalog.university(update.universityId);
    final days = Catalog.daysUntil(update.deadline);
    final date = Catalog.parseDate(update.published)!;
    const months = ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'];
    final catColor = update.category == 'Admissions'
        ? Brand.royal
        : update.category == 'Entry Test'
            ? Brand.amber
            : update.category == 'Merit List'
                ? Brand.green
                : context.muted;
    return AppCard(
      padding: const EdgeInsets.all(15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 42,
            child: Column(children: [
              Text(months[date.month - 1], style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 0.7, color: Brand.royal)),
              Text('${date.day}', style: context.texts.headlineSmall?.copyWith(fontSize: 21)),
              Text('${date.year}', style: TextStyle(fontSize: 9, color: context.muted)),
            ]),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 5,
                  runSpacing: 5,
                  children: [
                    Pill(update.category, color: catColor),
                    if (update.deadline != null)
                      Pill(days == null || days < 0 ? 'Closed' : days == 0 ? 'Due today' : '$days days left',
                          color: days == null || days < 0 ? context.muted : Brand.red),
                  ],
                ),
                const SizedBox(height: 6),
                Text(update.title, style: context.texts.titleMedium?.copyWith(fontSize: 13.2)),
                if (!compact) ...[
                  const SizedBox(height: 3),
                  Text(update.description, style: context.texts.bodySmall?.copyWith(fontSize: 11.5)),
                ],
                const SizedBox(height: 7),
                Wrap(
                  spacing: 12,
                  runSpacing: 5,
                  children: [
                    MiniMeta(Icons.school_outlined, university.shortName, size: 10.6),
                    MiniMeta(Icons.calendar_month_outlined, update.session, size: 10.6),
                    MiniMeta(Icons.verified_outlined, 'Verified ${shortDate(update.verified)}', size: 10.6),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ExternalText extends StatelessWidget {
  const ExternalText({super.key, required this.label, required this.url});
  final String label;
  final String url;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: () => launchExternal(url),
      icon: const Icon(Icons.open_in_new_rounded, size: 15),
      label: Text(label),
      style: TextButton.styleFrom(padding: EdgeInsets.zero, alignment: Alignment.centerLeft),
    );
  }
}

Future<void> launchExternal(String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null) return;
  await launchUrl(uri);
}
