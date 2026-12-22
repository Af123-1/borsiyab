// Shared widgets built to the approved design standard.
import 'package:material_ui/material_ui.dart';

import 'i18n.dart';
import 'models.dart';
import 'theme.dart';
import 'verdict.dart';

/// Identity tile: 2-letter code on a teal-family tint, distinct per
/// scholarship but always within the one brand hue family.
class TileAvatar extends StatelessWidget {
  final Scholarship scholarship;
  final double size;
  const TileAvatar({super.key, required this.scholarship, this.size = 48});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final variants = dark
        ? const [
            (Palette.tealDarkContainer, Palette.darkInk),
            (Color(0xFF1E4A41), Palette.darkInk),
            (Palette.tealDark, Color(0xFF06231F)),
            (Color(0xFF2A6B5E), Colors.white),
          ]
        : const [
            (Palette.tealTint, Palette.tealPressed),
            (Palette.tealTint2, Palette.tealPressed),
            (Palette.teal, Colors.white),
            (Palette.tealPressed, Colors.white),
          ];
    final v = variants[scholarship.id.hashCode.abs() % variants.length];
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: v.$1,
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      alignment: Alignment.center,
      child: Text(
        scholarship.tileCode,
        style: TextStyle(
          fontFamily: 'Vazirmatn',
          fontSize: size * 0.36,
          fontWeight: FontWeight.w800,
          color: v.$2,
        ),
      ),
    );
  }
}

/// Small labelled semantic pill (color is never the only signal).
class DeadlinePill extends StatelessWidget {
  final Scholarship scholarship;
  final DateTime today;
  final L l;
  const DeadlinePill(
      {super.key, required this.scholarship, required this.today, required this.l});

  @override
  Widget build(BuildContext context) {
    final s = scholarship;
    final left = s.daysLeft(today);
    final String label;
    final Urgency urgency;
    if (s.isClosed(today)) {
      label = l.closed;
      urgency = Urgency.neutral;
    } else if (left != null) {
      label = l.daysLeft(left);
      urgency = urgencyFor(left, expectedOrRolling: false);
    } else if (s.isExpected) {
      label = l.expected;
      urgency = Urgency.neutral;
    } else {
      label = l.rolling;
      urgency = Urgency.open;
    }
    final colors = pillColors(context, urgency);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: colors.bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.schedule, size: 13, color: colors.fg),
          const SizedBox(width: 4),
          Text(label,
              style: TextStyle(
                  fontFamily: 'Vazirmatn',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: colors.fg)),
        ],
      ),
    );
  }
}

/// Verdict banner: icon + label + first reason, never a bare color chip.
class VerdictBanner extends StatelessWidget {
  final Verdict verdict;
  final L l;
  const VerdictBanner({super.key, required this.verdict, required this.l});

  @override
  Widget build(BuildContext context) {
    final (Urgency urgency, IconData icon, String label) = switch (verdict.kind) {
      VerdictKind.eligible => (Urgency.open, Icons.check_circle, l.verdictEligible),
      VerdictKind.maybe => (Urgency.soon, Icons.help, l.verdictMaybe),
      VerdictKind.notEligible => (Urgency.neutral, Icons.block, l.verdictNot),
      VerdictKind.closed => (Urgency.neutral, Icons.schedule, l.closed),
    };
    final colors = pillColors(context, urgency);
    final reason =
        verdict.reasons.isEmpty ? '' : l.reasonText(verdict.reasons.first);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colors.bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: colors.fg),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(
                        fontFamily: 'Vazirmatn',
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: colors.fg)),
                if (reason.isNotEmpty)
                  Text(reason,
                      style: TextStyle(
                          fontFamily: 'Vazirmatn',
                          fontSize: 12.5,
                          color: colors.fg)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Deadline-first scholarship card.
class ScholarshipCard extends StatelessWidget {
  final Scholarship scholarship;
  final DateTime today;
  final L l;
  final bool saved;
  final Verdict? verdict;
  final VoidCallback onTap;
  final VoidCallback onToggleSave;

  const ScholarshipCard({
    super.key,
    required this.scholarship,
    required this.today,
    required this.l,
    required this.saved,
    required this.verdict,
    required this.onTap,
    required this.onToggleSave,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = scholarship;
    final name = l.isFa ? s.nameFa : s.namePs;
    final country = l.isFa ? s.countryFa : s.countryPs;
    final funding = l.isFa ? s.fundingFa : s.fundingPs;
    final dateLabel = s.deadline == null
        ? (l.isFa ? (s.expectedLabelFa ?? '') : (s.expectedLabelPs ?? ''))
        : formatDate(s.deadline!);
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TileAvatar(scholarship: s),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.nameLatin,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: onToggleSave,
                    icon: Icon(
                      saved ? Icons.bookmark : Icons.bookmark_border,
                      color: saved
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                    tooltip: saved ? l.savedLabel : l.save,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  DeadlinePill(scholarship: s, today: today, l: l),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      dateLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.place_outlined,
                      size: 15, color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(country,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall),
                  ),
                  const SizedBox(width: 10),
                  Icon(Icons.payments_outlined,
                      size: 15, color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(funding,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall),
                  ),
                ],
              ),
              if (verdict != null) ...[
                const SizedBox(height: 12),
                VerdictBanner(verdict: verdict!, l: l),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Format a date as e.g. ۴ جنوری ۲۰۲۷ using localized digits + month names.
String formatDate(DateTime d) {
  const months = [
    'جنوری', 'فبروری', 'مارچ', 'اپریل', 'می', 'جون',
    'جولای', 'اگست', 'سپتمبر', 'اکتوبر', 'نومبر', 'دسمبر'
  ];
  return '${localNum(d.day)} ${months[d.month - 1]} ${localNum(d.year)}';
}

/// One card of the home "nearest deadlines" rail: modern deadline-first
/// card with a soft teal-family gradient, big days-left number and a thin
/// progress line. Gradient stays inside the one brand hue family.
class DeadlineRailCard extends StatelessWidget {
  final Scholarship scholarship;
  final DateTime today;
  final L l;
  final VoidCallback onTap;
  const DeadlineRailCard(
      {super.key,
      required this.scholarship,
      required this.today,
      required this.l,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final s = scholarship;
    final left = s.daysLeft(today) ?? 90;
    final progress = (1 - (left.clamp(0, 90) / 90)).toDouble();
    final urgency = urgencyFor(left, expectedOrRolling: false);
    final colors = pillColors(context, urgency);
    final name = l.isFa ? s.nameFa : s.namePs;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          width: 156,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: dark
                  ? const [Palette.darkSurface3, Palette.tealDarkContainer]
                  : const [Palette.tealTint, Palette.lightSurface],
            ),
            border: Border.all(color: theme.colorScheme.outline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  TileAvatar(scholarship: s, size: 36),
                  const Spacer(),
                  Icon(Icons.schedule, size: 16, color: colors.fg),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontSize: 14, height: 1.45),
              ),
              const Spacer(),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    localNum(left),
                    style: TextStyle(
                      fontFamily: 'Vazirmatn',
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                      color: colors.fg,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      l.daysLeftLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress <= 0 ? 0.03 : progress,
                  minHeight: 4,
                  color: colors.fg,
                  backgroundColor: colors.bg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  const SectionHeader(
      {super.key, required this.title, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 12),
      child: Row(
        children: [
          Expanded(child: Text(title, style: theme.textTheme.titleLarge)),
          if (actionLabel != null)
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  const EmptyState(
      {super.key,
      required this.icon,
      required this.message,
      this.actionLabel,
      this.onAction});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(icon, size: 34, color: theme.colorScheme.primary),
            ),
            const SizedBox(height: 16),
            Text(message,
                textAlign: TextAlign.center, style: theme.textTheme.bodyLarge),
            if (actionLabel != null) ...[
              const SizedBox(height: 16),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
