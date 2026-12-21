// Verifies the bundled scholarships.json asset parses and is complete.
import 'dart:convert';

import 'package:borsiyab/models.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('bundled scholarships.json parses with 21 complete entries', () async {
    final raw = await rootBundle.loadString('assets/scholarships.json');
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final items = (decoded['scholarships'] as List)
        .map((e) => Scholarship.fromJson(e as Map<String, dynamic>))
        .toList();

    expect(items.length, 21);

    final ids = items.map((s) => s.id).toSet();
    expect(ids.length, 21, reason: 'ids must be unique');

    for (final s in items) {
      expect(s.nameFa, isNotEmpty, reason: s.id);
      expect(s.namePs, isNotEmpty, reason: s.id);
      expect(s.tileCode, isNotEmpty, reason: s.id);
      expect(s.levels, isNotEmpty, reason: s.id);
      expect(s.officialUrl, startsWith('https://'), reason: s.id);
      expect(s.checklistFa.length, greaterThanOrEqualTo(5), reason: s.id);
      expect(s.checklistPs.length, s.checklistFa.length, reason: s.id);
      expect(s.lastChecked, '2026-12-21', reason: s.id);
      // Open scholarships must carry a real deadline; expected/rolling ones
      // carry a label instead.
      if (s.status == 'open') {
        expect(s.deadline, isNotNull, reason: s.id);
      } else {
        expect(s.expectedLabelFa, isNotNull, reason: s.id);
      }
    }

    // Spot checks on the entries Fahim cares about most.
    final cybersure = items.firstWhere((s) => s.id == 'cybersure');
    expect(cybersure.deadline, DateTime.parse('2027-01-04T23:59:00+01:00'));
    final turkiye = items.firstWhere((s) => s.id == 'turkiye');
    expect(turkiye.deadline!.year, 2027);
    expect(turkiye.deadline!.month, 2);
    expect(turkiye.deadline!.day, 20);
  });
}
