import 'package:borsiyab/models.dart';
import 'package:borsiyab/verdict.dart';
import 'package:flutter_test/flutter_test.dart';

Scholarship make({
  String id = 'x',
  List<String> levels = const ['master'],
  List<String> fields = const ['all'],
  String? deadlineISO = '2027-06-01',
  String englishMin = 'none',
  Map<String, int>? minGpaByLevel,
  Map<String, int>? maxAgeByLevel,
  bool womenOnly = false,
  String residenceRule = 'any',
  String status = 'open',
}) {
  return Scholarship(
    id: id,
    nameLatin: 'Test',
    nameFa: 'تست',
    namePs: 'ټېسټ',
    countryFa: 'کشور',
    countryPs: 'هېواد',
    tileCode: 'TS',
    levels: levels,
    fields: fields,
    deadlineISO: deadlineISO,
    opensISO: null,
    expectedLabelFa: null,
    expectedLabelPs: null,
    deadlineNoteFa: '',
    deadlineNotePs: '',
    fundingFa: '',
    fundingPs: '',
    englishMin: englishMin,
    minGpa: null,
    maxAge: null,
    minGpaByLevel: minGpaByLevel,
    maxAgeByLevel: maxAgeByLevel,
    residenceRule: residenceRule,
    womenOnly: womenOnly,
    online: false,
    status: status,
    officialUrl: 'https://example.org',
    checklistFa: const [],
    checklistPs: const [],
    honestyNoteFa: null,
    honestyNotePs: null,
    lastChecked: '2026-12-21',
  );
}

Profile csMaster({String english = 'ielts_65plus', String gender = 'male'}) {
  return Profile(
    degree: 'master',
    field: 'cs_it',
    gpaBand: '80plus',
    english: english,
    ageBand: '25_30',
    residence: 'afghanistan',
    gender: gender,
  );
}

void main() {
  final today = DateTime(2026, 12, 21);

  final cybersure = make(
    id: 'cybersure',
    fields: const ['cs_it'],
    deadlineISO: '2027-01-04T23:59:00+01:00',
    englishMin: 'ielts_65plus',
  );

  test('CS master with IELTS 6.5+ is eligible for CYBERSURE', () {
    final v = evaluate(cybersure, csMaster(), today);
    expect(v.kind, VerdictKind.eligible);
  });

  test('missing English is a maybe with the gap named', () {
    final v = evaluate(cybersure, csMaster(english: 'none'), today);
    expect(v.kind, VerdictKind.maybe);
    expect(v.reasons.first.key, 'englishBelow');
    expect(v.reasons.first.detail, 'ielts_65plus');
  });

  test('bachelor profile is blocked by level', () {
    final p = csMaster()..degree = 'bachelor';
    final v = evaluate(cybersure, p, today);
    expect(v.kind, VerdictKind.notEligible);
    expect(v.reasons.first.key, 'levelMismatch');
  });

  test('male profile is blocked from a women-only scholarship', () {
    final auw = make(id: 'auw', levels: const ['bachelor'], womenOnly: true);
    final p = csMaster()
      ..degree = 'bachelor'
      ..gender = 'male';
    final v = evaluate(auw, p, today);
    expect(v.kind, VerdictKind.notEligible);
    expect(v.reasons.first.key, 'womenOnly');
  });

  test('past deadline renders closed', () {
    final v = evaluate(cybersure, csMaster(), DateTime(2027, 2, 1));
    expect(v.kind, VerdictKind.closed);
  });

  test('GPA band below the minimum blocks (Turkiye master 75)', () {
    final turkiye = make(
      id: 'turkiye',
      levels: const ['bachelor', 'master', 'phd'],
      minGpaByLevel: const {'bachelor': 70, 'master': 75, 'phd': 75},
      maxAgeByLevel: const {'bachelor': 21, 'master': 30, 'phd': 35},
    );
    final p = csMaster()..gpaBand = '60_70';
    final v = evaluate(turkiye, p, today);
    expect(v.kind, VerdictKind.notEligible);
    expect(v.reasons.first.key, 'gpaBelow');
  });

  test('age band above the limit blocks (IsDB master 30)', () {
    final isdb = make(
      id: 'isdb',
      levels: const ['bachelor', 'master'],
      maxAgeByLevel: const {'bachelor': 24, 'master': 30},
    );
    final p = csMaster()..ageBand = '31_35';
    final v = evaluate(isdb, p, today);
    expect(v.kind, VerdictKind.notEligible);
    expect(v.reasons.first.key, 'ageAbove');
  });

  test('residence abroad blocks an inside-Afghanistan scholarship', () {
    final mext = make(
      id: 'mext',
      levels: const ['bachelor', 'master', 'phd'],
      residenceRule: 'inside_af',
      status: 'expected',
      deadlineISO: null,
    );
    final p = csMaster()..residence = 'abroad';
    final v = evaluate(mext, p, today);
    expect(v.kind, VerdictKind.notEligible);
    expect(v.reasons.first.key, 'residenceInsideAf');
  });

  test('unknown GPA with a minimum is a maybe', () {
    final turkiye = make(
      id: 'turkiye',
      levels: const ['bachelor', 'master', 'phd'],
      minGpaByLevel: const {'bachelor': 70, 'master': 75, 'phd': 75},
    );
    final p = csMaster()..gpaBand = 'unknown';
    final v = evaluate(turkiye, p, today);
    expect(v.kind, VerdictKind.maybe);
    expect(v.reasons.first.key, 'gpaUnknown');
  });
}
