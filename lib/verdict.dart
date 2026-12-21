// Eligibility verdict logic. Pure Dart and unit-tested (test/verdict_test.dart).
import 'models.dart';

enum VerdictKind { eligible, maybe, notEligible, closed }

/// One reason behind a verdict. [key] is localized in i18n.dart;
/// [detail] carries a value such as a required GPA or English level key.
class VerdictReason {
  final String key;
  final String? detail;
  const VerdictReason(this.key, [this.detail]);
}

class Verdict {
  final VerdictKind kind;
  final List<VerdictReason> reasons;
  const Verdict(this.kind, this.reasons);
}

/// Evaluate [profile] against scholarship [s] as of [today].
///
/// Hard blocks (wrong level/field, women-only vs male, residence rule,
/// age clearly above the limit, GPA clearly below the minimum) produce
/// [VerdictKind.notEligible]. Missing pieces the user can still fix
/// (English level, unknown GPA, age band straddling the limit) produce
/// [VerdictKind.maybe] with the missing piece named.
Verdict evaluate(Scholarship s, Profile profile, DateTime today) {
  if (s.isClosed(today)) {
    return const Verdict(VerdictKind.closed, [VerdictReason('closed')]);
  }
  final blocks = <VerdictReason>[];
  final gaps = <VerdictReason>[];

  final degree = profile.degree;
  if (degree != null && !s.levels.contains(degree)) {
    blocks.add(VerdictReason('levelMismatch', degree));
  }

  final field = profile.field;
  if (field != null &&
      !s.fields.contains('all') &&
      !s.fields.contains(field)) {
    blocks.add(VerdictReason('fieldMismatch', field));
  }

  if (s.womenOnly) {
    if (profile.gender == 'male') {
      blocks.add(const VerdictReason('womenOnly'));
    } else if (profile.gender == 'unspecified' || profile.gender == null) {
      gaps.add(const VerdictReason('womenOnlyConfirm'));
    }
  }

  switch (s.residenceRule) {
    case 'inside_af':
      if (profile.residence == 'abroad') {
        blocks.add(const VerdictReason('residenceInsideAf'));
      }
      break;
    case 'af_or_neighbours':
      // Abroad outside the neighbourhood cannot be distinguished in the
      // profile, so treat "abroad" as a confirm-gap, not a hard block.
      if (profile.residence == 'abroad') {
        gaps.add(const VerdictReason('residenceNeighbours'));
      }
      break;
  }

  // GPA: compare the band with the minimum for the chosen level.
  final minGpa = degree == null ? s.minGpa : s.minGpaFor(degree);
  if (minGpa != null && profile.gpaBand != null) {
    final floor = gpaBandFloor(profile.gpaBand!);
    final ceil = gpaBandCeil(profile.gpaBand!);
    if (floor == null) {
      gaps.add(VerdictReason('gpaUnknown', '$minGpa'));
    } else if (ceil != null && ceil < minGpa) {
      blocks.add(VerdictReason('gpaBelow', '$minGpa'));
    } else if (floor < minGpa) {
      gaps.add(VerdictReason('gpaBorderline', '$minGpa'));
    }
  }

  // Age: a band fully above the limit blocks; a straddling band is a gap.
  final maxAge = degree == null ? s.maxAge : s.maxAgeFor(degree);
  if (maxAge != null && profile.ageBand != null) {
    final floor = ageBandFloor(profile.ageBand!);
    final ceil = ageBandCeil(profile.ageBand!);
    if (floor > maxAge) {
      blocks.add(VerdictReason('ageAbove', '$maxAge'));
    } else if (ceil == null || ceil > maxAge) {
      gaps.add(VerdictReason('ageBorderline', '$maxAge'));
    }
  }

  // English: below the requirement is a fixable gap, never a hard block,
  // because a test can still be taken before most deadlines.
  if (profile.english != null &&
      englishRank(profile.english!) < englishRank(s.englishMin)) {
    gaps.add(VerdictReason('englishBelow', s.englishMin));
  }

  if (blocks.isNotEmpty) return Verdict(VerdictKind.notEligible, blocks);
  if (gaps.isNotEmpty) return Verdict(VerdictKind.maybe, gaps);
  return const Verdict(VerdictKind.eligible, [VerdictReason('eligibleOk')]);
}
