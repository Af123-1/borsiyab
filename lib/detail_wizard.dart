// Detail, wizard, reminders, share card, onboarding and settings screens.
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'i18n.dart';
import 'models.dart';
import 'screens.dart';
import 'store.dart';
import 'theme.dart';
import 'verdict.dart';
import 'widgets.dart';

// ---------------------------------------------------------------- onboarding
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final l = state.l;
    final theme = Theme.of(context);
    final slides = <(IconData, String, String)>[
      (Icons.track_changes, l.ob1Title, l.ob1Body),
      (Icons.schedule, l.ob2Title, l.ob2Body),
      (Icons.verified_user, l.ob3Title, l.ob3Body),
    ];
    final preview = state.nearestDeadlines.isNotEmpty
        ? state.nearestDeadlines.first
        : null;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: () => state.completeOnboarding(),
                child: Text(l.skip),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                onPageChanged: (i) => setState(() => _page = i),
                itemCount: slides.length,
                itemBuilder: (_, i) {
                  final (icon, title, body) = slides[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(32),
                          ),
                          child: Icon(icon,
                              size: 46, color: theme.colorScheme.primary),
                        ),
                        const SizedBox(height: 24),
                        Text(title,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.displaySmall),
                        const SizedBox(height: 12),
                        Text(body,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyLarge),
                        if (i == 0 && preview != null) ...[
                          const SizedBox(height: 24),
                          ScholarshipCard(
                            scholarship: preview,
                            today: state.today,
                            l: l,
                            saved: false,
                            verdict: null,
                            onTap: () {},
                            onToggleSave: () {},
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (int i = 0; i < slides.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _page == i ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _page == i
                          ? theme.colorScheme.primary
                          : theme.colorScheme.outline,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    if (_page == slides.length - 1) {
                      state.completeOnboarding();
                    } else {
                      _controller.nextPage(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOutCubic,
                      );
                    }
                  },
                  child: Text(_page == slides.length - 1 ? l.start : l.next),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------- detail
class DetailScreen extends StatelessWidget {
  final String scholarshipId;
  const DetailScreen({super.key, required this.scholarshipId});

  double _progress(Scholarship s, DateTime today) {
    final d = s.deadline;
    if (d == null) return 0;
    final start = s.opens ??
        DateTime(d.year, d.month, d.day).subtract(const Duration(days: 90));
    final total = d.difference(start).inDays;
    if (total <= 0) return 1;
    final elapsed = today.difference(start).inDays;
    return (elapsed / total).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final l = state.l;
    final theme = Theme.of(context);
    final s = state.byId(scholarshipId);
    if (s == null) {
      return Scaffold(
          appBar: AppBar(title: Text(l.detailTitle)),
          body: EmptyState(icon: Icons.search_off, message: l.emptyList));
    }
    final name = l.isFa ? s.nameFa : s.namePs;
    final country = l.isFa ? s.countryFa : s.countryPs;
    final funding = l.isFa ? s.fundingFa : s.fundingPs;
    final note = l.isFa ? s.deadlineNoteFa : s.deadlineNotePs;
    final honesty = l.isFa ? s.honestyNoteFa : s.honestyNotePs;
    final checklist = l.isFa ? s.checklistFa : s.checklistPs;
    final ticks = state.ticksFor(s.id);
    final left = s.daysLeft(state.today);
    final verdict = state.profile.isComplete
        ? evaluate(s, state.profile, state.today)
        : null;
    final reminder = state.reminderFor(s.id);
    final keyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;

    return Scaffold(
      appBar: AppBar(title: Text(l.detailTitle)),
      // One contextual bottom bar in layout flow; the tab bar is replaced.
      bottomNavigationBar: keyboardOpen
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: FilledButton.icon(
                  onPressed: () => _openOfficial(context, s),
                  icon: const Icon(Icons.open_in_new),
                  label: Text(l.applyOfficial),
                ),
              ),
            ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          // Header card with integrated countdown.
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TileAvatar(scholarship: s, size: 56),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.nameLatin,
                                style: theme.textTheme.titleLarge),
                            const SizedBox(height: 2),
                            Text(name, style: theme.textTheme.bodyMedium),
                            const SizedBox(height: 4),
                            Text('$country • $funding',
                                style: theme.textTheme.bodySmall),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (left != null && !s.isClosed(state.today)) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(localNum(left),
                            style: theme.textTheme.displaySmall
                                ?.copyWith(fontSize: 40)),
                        const SizedBox(width: 8),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text(l.daysLeft(left),
                              style: theme.textTheme.titleMedium),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: _progress(s, state.today),
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(4),
                      backgroundColor: theme.colorScheme.primaryContainer,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${l.deadline}: ${formatDate(s.deadline!)}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ] else
                    DeadlinePill(scholarship: s, today: state.today, l: l),
                  if (note.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(note, style: theme.textTheme.bodySmall),
                  ],
                  if (s.opens != null) ...[
                    const SizedBox(height: 4),
                    Text('${l.opensOn}: ${formatDate(s.opens!)}',
                        style: theme.textTheme.bodySmall),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (verdict != null)
            VerdictBanner(verdict: verdict, l: l)
          else
            Card(
              color: theme.colorScheme.primaryContainer,
              child: ListTile(
                leading: Icon(Icons.track_changes,
                    color: theme.colorScheme.primary),
                title: Text(l.checkEligibility,
                    style: theme.textTheme.titleMedium),
                subtitle: Text(l.buildProfileSub,
                    style: theme.textTheme.bodySmall),
                trailing: const Icon(Icons.chevron_left),
                onTap: () => openWizard(context),
              ),
            ),
          const SizedBox(height: 12),
          // Save / remind / share row.
          Row(
            children: [
              Expanded(
                child: _ActionTile(
                  icon: state.isSaved(s.id)
                      ? Icons.bookmark
                      : Icons.bookmark_border,
                  label: state.isSaved(s.id) ? l.savedLabel : l.save,
                  active: state.isSaved(s.id),
                  onTap: () => state.toggleSave(s.id),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ActionTile(
                  icon: reminder.any
                      ? Icons.notifications_active
                      : Icons.notifications_none,
                  label: l.remind,
                  active: reminder.any,
                  onTap: () => _toggleReminder(context, state, s),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ActionTile(
                  icon: Icons.share_outlined,
                  label: l.share,
                  active: false,
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => ShareCardScreen(scholarshipId: s.id))),
                ),
              ),
            ],
          ),
          SectionHeader(title: l.eligibility),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _InfoRow(
                      icon: Icons.school_outlined,
                      text: s.levels.map(l.levelName).join('، ')),
                  _InfoRow(
                      icon: Icons.category_outlined,
                      text: s.fields.map(l.fieldName).join('، ')),
                  _InfoRow(
                      icon: Icons.language,
                      text: l.englishName(s.englishMin)),
                  if (s.minGpaFor(state.profile.degree ?? 'master') != null)
                    _InfoRow(
                        icon: Icons.grade_outlined,
                        text:
                            '${localNum(s.minGpaFor(state.profile.degree ?? 'master')!)}٪'),
                  if (s.maxAgeFor(state.profile.degree ?? 'master') != null)
                    _InfoRow(
                        icon: Icons.cake_outlined,
                        text: localNum(
                            s.maxAgeFor(state.profile.degree ?? 'master')!)),
                  if (s.womenOnly)
                    _InfoRow(icon: Icons.female, text: l.filterWomen),
                  if (s.online)
                    _InfoRow(icon: Icons.wifi, text: l.filterOnline),
                  _InfoRow(
                      icon: Icons.payments_outlined, text: funding),
                ],
              ),
            ),
          ),
          if (honesty != null) ...[
            const SizedBox(height: 12),
            Card(
              color: pillColors(context, Urgency.soon).bg,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline,
                        color: pillColors(context, Urgency.soon).fg),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(honesty,
                          style: theme.textTheme.bodyMedium?.copyWith(
                              color: pillColors(context, Urgency.soon).fg)),
                    ),
                  ],
                ),
              ),
            ),
          ],
          SectionHeader(
            title: l.documents,
            actionLabel: l.documentsProgress(ticks.length, checklist.length),
          ),
          Card(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: LinearProgressIndicator(
                    value: checklist.isEmpty
                        ? 0
                        : ticks.length / checklist.length,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                    backgroundColor: theme.colorScheme.primaryContainer,
                    color: theme.colorScheme.primary,
                  ),
                ),
                for (int i = 0; i < checklist.length; i++)
                  CheckboxListTile(
                    value: ticks.contains(i),
                    onChanged: (_) => state.toggleTick(s.id, i),
                    title: Text(checklist[i],
                        style: theme.textTheme.bodyMedium),
                    controlAffinity: ListTileControlAffinity.leading,
                    activeColor: theme.colorScheme.primary,
                  ),
                const SizedBox(height: 8),
              ],
            ),
          ),
          SectionHeader(title: l.howToApply),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.howToApplyBody, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => _openOfficial(context, s),
                    icon: const Icon(Icons.open_in_new),
                    label: Text(l.applyOfficial),
                  ),
                  const SizedBox(height: 12),
                  Text('${l.lastChecked}: ${s.lastChecked}',
                      style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            color: pillColors(context, Urgency.urgent).bg,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.shield_outlined,
                      color: pillColors(context, Urgency.urgent).fg),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.antiFraudTitle,
                            style: theme.textTheme.titleMedium?.copyWith(
                                color: pillColors(context, Urgency.urgent).fg)),
                        const SizedBox(height: 4),
                        Text(l.antiFraudBody,
                            style: theme.textTheme.bodyMedium?.copyWith(
                                color: pillColors(context, Urgency.urgent).fg)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openOfficial(BuildContext context, Scholarship s) async {
    final uri = Uri.tryParse(s.officialUrl);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _toggleReminder(
      BuildContext context, AppState state, Scholarship s) async {
    final r = state.reminderFor(s.id);
    if (r.any) {
      await state.setReminder(s.id, d7: false, d2: false);
      return;
    }
    final granted = await state.requestNotificationPermission();
    if (!context.mounted) return;
    if (!granted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(state.l.notifDenied)));
    }
    await state.setReminder(s.id, d7: true, d2: true);
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _ActionTile(
      {required this.icon,
      required this.label,
      required this.active,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: active ? theme.colorScheme.primaryContainer : null,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            children: [
              Icon(icon,
                  color: active
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurfaceVariant),
              const SizedBox(height: 6),
              Text(label, style: theme.textTheme.labelMedium),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 19, color: theme.colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------- wizard
class _Question {
  final String title;
  final List<(String, String)> options; // (key, label)
  const _Question(this.title, this.options);
}

class WizardScreen extends StatefulWidget {
  const WizardScreen({super.key});

  @override
  State<WizardScreen> createState() => _WizardScreenState();
}

class _WizardScreenState extends State<WizardScreen> {
  int _step = 0;
  late Profile _draft;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _draft = Profile.fromJson(AppScope.of(context).profile.toJson());
  }

  List<_Question> _questions(L l) => [
        _Question(l.qDegree, [
          ('bachelor', l.levelName('bachelor')),
          ('master', l.levelName('master')),
          ('phd', l.levelName('phd')),
        ]),
        _Question(l.qField, [
          for (final f in fieldGroups) (f, l.fieldName(f)),
        ]),
        _Question(l.qGpa, [
          ('lt60', l.gpaName('lt60')),
          ('60_70', l.gpaName('60_70')),
          ('70_80', l.gpaName('70_80')),
          ('80plus', l.gpaName('80plus')),
          ('unknown', l.gpaName('unknown')),
        ]),
        _Question(l.qEnglish, [
          ('none', l.englishName('none')),
          ('basic', l.englishName('basic')),
          ('ielts_lt6', l.englishName('ielts_lt6')),
          ('ielts_6_65', l.englishName('ielts_6_65')),
          ('ielts_65plus', l.englishName('ielts_65plus')),
        ]),
        _Question(l.qAge, [
          ('lt21', l.ageName('lt21')),
          ('21_24', l.ageName('21_24')),
          ('25_30', l.ageName('25_30')),
          ('31_35', l.ageName('31_35')),
          ('gt35', l.ageName('gt35')),
        ]),
        _Question(l.qResidence, [
          ('afghanistan', l.residenceName('afghanistan')),
          ('abroad', l.residenceName('abroad')),
        ]),
        _Question(l.qGender, [
          ('female', l.genderName('female')),
          ('male', l.genderName('male')),
          ('unspecified', l.genderName('unspecified')),
        ]),
      ];

  String? _value(int step) => switch (step) {
        0 => _draft.degree,
        1 => _draft.field,
        2 => _draft.gpaBand,
        3 => _draft.english,
        4 => _draft.ageBand,
        5 => _draft.residence,
        _ => _draft.gender,
      };

  void _setValue(int step, String v) {
    setState(() {
      switch (step) {
        case 0:
          _draft.degree = v;
        case 1:
          _draft.field = v;
        case 2:
          _draft.gpaBand = v;
        case 3:
          _draft.english = v;
        case 4:
          _draft.ageBand = v;
        case 5:
          _draft.residence = v;
        default:
          _draft.gender = v;
      }
    });
  }

  Future<void> _finish(AppState state) async {
    await state.saveProfile(_draft);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const MatchesScreen(standalone: true)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final l = state.l;
    final theme = Theme.of(context);
    final questions = _questions(l);
    final q = questions[_step];
    final selected = _value(_step);
    final keyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;
    return Scaffold(
      appBar: AppBar(title: Text(l.buildProfile)),
      bottomNavigationBar: keyboardOpen
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(
                  children: [
                    if (_step > 0) ...[
                      OutlinedButton(
                        onPressed: () => setState(() => _step--),
                        child: Text(l.back),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: FilledButton(
                        // Disabled state stays readable: tonal surface with
                        // secondary text, not white-on-white.
                        style: FilledButton.styleFrom(
                          disabledBackgroundColor:
                              theme.colorScheme.primaryContainer,
                          disabledForegroundColor:
                              theme.colorScheme.onSurfaceVariant,
                        ),
                        onPressed: selected == null
                            ? null
                            : () {
                                if (_step == questions.length - 1) {
                                  _finish(state);
                                } else {
                                  setState(() => _step++);
                                }
                              },
                        child: Text(l.continueLabel),
                      ),
                    ),
                  ],
                ),
              ),
            ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text(l.wizardStep(_step + 1, questions.length),
              style: theme.textTheme.bodySmall),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: (_step + 1) / questions.length,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
            backgroundColor: theme.colorScheme.primaryContainer,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 20),
          Text(q.title, style: theme.textTheme.displaySmall),
          const SizedBox(height: 16),
          for (final (key, label) in q.options)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                color: selected == key
                    ? theme.colorScheme.primaryContainer
                    : null,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(
                    color: selected == key
                        ? theme.colorScheme.primary
                        : theme.colorScheme.outline,
                    width: selected == key ? 2 : 1,
                  ),
                ),
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  leading: Icon(
                    selected == key
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: selected == key
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                  title: Text(label, style: theme.textTheme.bodyLarge),
                  onTap: () => _setValue(_step, key),
                ),
              ),
            ),
          if (selected == null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(l.chooseOne, style: theme.textTheme.bodySmall),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- reminders
class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final l = state.l;
    final theme = Theme.of(context);
    final items = state.nearestDeadlines;
    return Scaffold(
      appBar: AppBar(title: Text(l.remindersTitle)),
      body: items.isEmpty
          ? EmptyState(icon: Icons.notifications_none, message: l.noReminders)
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              itemCount: items.length,
              itemBuilder: (_, i) {
                final s = items[i];
                final r = state.reminderFor(s.id);
                final name = l.isFa ? s.nameFa : s.namePs;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              TileAvatar(scholarship: s, size: 40),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(name,
                                        style: theme.textTheme.titleMedium,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis),
                                    Text(
                                      '${l.deadline}: ${formatDate(s.deadline!)}',
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              DeadlinePill(
                                  scholarship: s, today: state.today, l: l),
                            ],
                          ),
                          const SizedBox(height: 8),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(l.remind7),
                            value: r.d7,
                            onChanged: (v) =>
                                _set(context, state, s.id, d7: v),
                          ),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(l.remind2),
                            value: r.d2,
                            onChanged: (v) =>
                                _set(context, state, s.id, d2: v),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  Future<void> _set(BuildContext context, AppState state, String id,
      {bool? d7, bool? d2}) async {
    final turningOn = (d7 ?? false) || (d2 ?? false);
    if (turningOn) {
      final granted = await state.requestNotificationPermission();
      if (!context.mounted) return;
      if (!granted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(state.l.notifDenied)));
      }
    }
    await state.setReminder(id, d7: d7, d2: d2);
  }
}

// --------------------------------------------------------------- share card
class ShareCardScreen extends StatelessWidget {
  final String scholarshipId;
  const ShareCardScreen({super.key, required this.scholarshipId});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final l = state.l;
    final theme = Theme.of(context);
    final s = state.byId(scholarshipId);
    if (s == null) {
      return Scaffold(
          appBar: AppBar(title: Text(l.shareCardTitle)),
          body: EmptyState(icon: Icons.search_off, message: l.emptyList));
    }
    final name = l.isFa ? s.nameFa : s.namePs;
    final left = s.daysLeft(state.today);
    final daysText = left != null
        ? l.daysLeft(left)
        : (l.isFa ? (s.expectedLabelFa ?? '') : (s.expectedLabelPs ?? ''));
    final text = l.shareText(name, daysText, s.officialUrl);
    return Scaffold(
      appBar: AppBar(title: Text(l.shareCardTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Rendered share card preview.
          Card(
            color: theme.colorScheme.primary,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.school,
                          color: theme.colorScheme.onPrimary, size: 28),
                      const SizedBox(width: 8),
                      Text(l.appName,
                          style: theme.textTheme.titleMedium?.copyWith(
                              color: theme.colorScheme.onPrimary)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(s.nameLatin,
                      style: theme.textTheme.titleLarge
                          ?.copyWith(color: theme.colorScheme.onPrimary)),
                  const SizedBox(height: 4),
                  Text(name,
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: theme.colorScheme.onPrimary)),
                  const SizedBox(height: 16),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.onPrimary,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      daysText,
                      style: TextStyle(
                          fontFamily: 'Vazirmatn',
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: theme.colorScheme.primary),
                    ),
                  ),
                  if (s.deadline != null) ...[
                    const SizedBox(height: 10),
                    Text('${l.deadline}: ${formatDate(s.deadline!)}',
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(color: theme.colorScheme.onPrimary)),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SelectableText(text, style: theme.textTheme.bodyMedium),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: text));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text(l.copied)));
                    }
                  },
                  icon: const Icon(Icons.copy),
                  label: Text(l.copyText),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () =>
                      SharePlus.instance.share(ShareParams(text: text)),
                  icon: const Icon(Icons.share),
                  label: Text(l.share),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------------- more
/// "More" as a proper settings screen: grouped sections with headers,
/// consistent icon rows, chevrons only where a row navigates.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final l = state.l;
    final theme = Theme.of(context);
    final p = state.profile;
    final urgent = pillColors(context, Urgency.urgent);
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 4),
            child: Row(
              children: [
                Expanded(
                    child: Text(l.tabMore,
                        style: theme.textTheme.displaySmall)),
                const ThemeToggleButton(),
              ],
            ),
          ),
          _SettingsHeader(title: l.myProfile),
          Card(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Icon(Icons.person_outline,
                            size: 28, color: theme.colorScheme.primary),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.isComplete
                                  ? l.profileReady
                                  : l.buildProfile,
                              style: theme.textTheme.titleMedium,
                            ),
                            Text(
                              p.isComplete
                                  ? '${l.levelName(p.degree!)} · ${l.fieldName(p.field!)}'
                                  : l.buildProfileSub,
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (p.isComplete)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                    child: Column(
                      children: [
                        _InfoRow(
                            icon: Icons.grade_outlined,
                            text: l.gpaName(p.gpaBand!)),
                        _InfoRow(
                            icon: Icons.language,
                            text: l.englishName(p.english!)),
                        _InfoRow(
                            icon: Icons.cake_outlined,
                            text: l.ageName(p.ageBand!)),
                        _InfoRow(
                            icon: Icons.place_outlined,
                            text: l.residenceName(p.residence!)),
                      ],
                    ),
                  ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                _SettingsRow(
                  icon: Icons.edit_outlined,
                  title: p.isComplete ? l.editProfile : l.buildProfile,
                  onTap: () => openWizard(context),
                ),
                _SettingsRow(
                  icon: Icons.notifications_none,
                  title: l.remindersTitle,
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => const RemindersScreen())),
                ),
              ],
            ),
          ),
          _SettingsHeader(title: l.settings),
          Card(
            child: Column(
              children: [
                _SettingsChoiceRow(
                  icon: Icons.translate,
                  title: l.language,
                  child: SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'fa', label: Text('دری')),
                      ButtonSegment(value: 'ps', label: Text('پښتو')),
                    ],
                    selected: {state.lang},
                    onSelectionChanged: (v) => state.setLang(v.first),
                  ),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                _SettingsChoiceRow(
                  icon: Icons.brightness_6_outlined,
                  title: l.appearance,
                  child: SegmentedButton<String>(
                    segments: [
                      ButtonSegment(
                          value: 'auto', label: Text(l.appearanceAuto)),
                      ButtonSegment(
                          value: 'light', label: Text(l.appearanceLight)),
                      ButtonSegment(
                          value: 'dark', label: Text(l.appearanceDark)),
                    ],
                    selected: {state.themeModeName},
                    onSelectionChanged: (v) => state.setThemeMode(v.first),
                  ),
                ),
              ],
            ),
          ),
          _SettingsHeader(title: l.about),
          Card(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(Icons.school,
                                color: theme.colorScheme.onPrimary, size: 24),
                          ),
                          const SizedBox(width: 12),
                          Text(l.appName, style: theme.textTheme.titleLarge),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(l.aboutBody, style: theme.textTheme.bodyMedium),
                      const SizedBox(height: 12),
                      Text('${l.dataCheckedOn}: ${state.dataCheckedAt}',
                          style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            color: urgent.bg,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.shield_outlined, color: urgent.fg),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.antiFraudTitle,
                            style: theme.textTheme.titleMedium
                                ?.copyWith(color: urgent.fg)),
                        const SizedBox(height: 4),
                        Text(l.antiFraudBody,
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(color: urgent.fg)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsHeader extends StatelessWidget {
  final String title;
  const _SettingsHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 24, 4, 10),
      child: Text(
        title,
        style: TextStyle(
          fontFamily: 'Vazirmatn',
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}

/// Navigating settings row: tinted icon square, title, chevron.
class _SettingsRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  const _SettingsRow(
      {required this.icon, required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: theme.colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, size: 20, color: theme.colorScheme.primary),
      ),
      title: Text(title, style: theme.textTheme.bodyLarge),
      trailing: Icon(Icons.chevron_left,
          color: theme.colorScheme.onSurfaceVariant),
      onTap: onTap,
    );
  }
}

/// Inline-choice settings row: icon + title, control below full width.
class _SettingsChoiceRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget child;
  const _SettingsChoiceRow(
      {required this.icon, required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 20, color: theme.colorScheme.primary),
              ),
              const SizedBox(width: 12),
              Text(title, style: theme.textTheme.titleMedium),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(width: double.infinity, child: child),
        ],
      ),
    );
  }
}
