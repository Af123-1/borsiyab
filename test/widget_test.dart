import 'package:borsiyab/main.dart';
import 'package:borsiyab/models.dart';
import 'package:borsiyab/store.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('home shows the search field and a scholarship card',
      (tester) async {
    final state = AppState(todayOverride: DateTime(2026, 12, 21));
    state.ready = true;
    state.onboardingDone = true;
    state.scholarships = [
      const Scholarship(
        id: 'cybersure',
        nameLatin: 'Erasmus Mundus CYBERSURE',
        nameFa: 'اراسموس موندوس امنیت سایبری',
        namePs: 'اراسموس موندوس سایبري امنیت',
        countryFa: 'اروپا',
        countryPs: 'اروپا',
        tileCode: 'CY',
        levels: ['master'],
        fields: ['cs_it'],
        deadlineISO: '2027-01-04T23:59:00+01:00',
        opensISO: null,
        expectedLabelFa: null,
        expectedLabelPs: null,
        deadlineNoteFa: '',
        deadlineNotePs: '',
        fundingFa: 'بورسیه کامل',
        fundingPs: 'بشپړ بورس',
        englishMin: 'ielts_65plus',
        minGpa: null,
        maxAge: null,
        minGpaByLevel: null,
        maxAgeByLevel: null,
        residenceRule: 'any',
        womenOnly: false,
        online: false,
        status: 'open',
        officialUrl: 'https://example.org',
        checklistFa: [],
        checklistPs: [],
        honestyNoteFa: null,
        honestyNotePs: null,
        lastChecked: '2026-12-21',
      ),
    ];

    await tester.pumpWidget(BorsiyabApp(state: state));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsWidgets);
    expect(find.text('بورسیه‌یاب'), findsWidgets);
    // The deadline rail is taller now; scroll the home list to the cards.
    await tester.drag(find.byType(ListView).first, const Offset(0, -320));
    await tester.pumpAndSettle();
    expect(find.text('Erasmus Mundus CYBERSURE'), findsWidgets);
  });
}
