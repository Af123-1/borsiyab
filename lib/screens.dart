// Main shell (swipeable tabs + bottom navigation) and tab screens.
import 'package:material_ui/material_ui.dart';

import 'detail_wizard.dart';
import 'i18n.dart';
import 'models.dart';
import 'store.dart';
import 'verdict.dart';
import 'widgets.dart';

/// Inherited access to [AppState] for the whole tree.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found');
    return scope!.notifier!;
  }
}

void openDetail(BuildContext context, Scholarship s) {
  Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => DetailScreen(scholarshipId: s.id)),
  );
}

void openWizard(BuildContext context) {
  Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => const WizardScreen()),
  );
}

/// Five tabs in a PageView: swipe follows the finger 1:1 and snaps;
/// the bottom bar sits in normal layout flow and hides while the
/// keyboard is open so it never rides up over content.
class ShellScreen extends StatefulWidget {
  const ShellScreen({super.key});

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  final PageController _controller = PageController();
  int _index = 0;
  bool _listFocusRequested = false;

  void _goTo(int i, {bool focusSearch = false}) {
    if (focusSearch) _listFocusRequested = true;
    _controller.animateToPage(
      i,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final l = state.l;
    final keyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;
    return Scaffold(
      body: PageView(
        controller: _controller,
        onPageChanged: (i) => setState(() => _index = i),
        children: [
          HomeScreen(onSearchTap: () => _goTo(1, focusSearch: true),
              onViewAll: () => _goTo(1)),
          ListScreen(
            focusRequested: _listFocusRequested,
            onFocusConsumed: () => _listFocusRequested = false,
          ),
          const MatchesScreen(),
          const SavedScreen(),
          const MoreScreen(),
        ],
      ),
      bottomNavigationBar: keyboardOpen
          ? null
          : _BottomNav(
              index: _index,
              onTap: _goTo,
              items: [
                (Icons.home_outlined, Icons.home, l.tabHome),
                (Icons.school_outlined, Icons.school, l.tabList),
                (Icons.track_changes_outlined, Icons.track_changes,
                    l.tabMatches),
                (Icons.bookmark_border, Icons.bookmark, l.tabSaved),
                (Icons.more_horiz, Icons.more_horiz, l.tabMore),
              ],
            ),
    );
  }
}

/// Modern bottom navigation: animated pill slides behind the active tab,
/// icon scales gently, label weight/color ease over 240ms. Sits in normal
/// layout flow (never floating) and is removed while the keyboard is open.
class _BottomNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  final List<(IconData, IconData, String)> items;
  const _BottomNav(
      {required this.index, required this.onTap, required this.items});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
            top: BorderSide(color: theme.colorScheme.outline, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 66,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(child: _navItem(context, i)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(BuildContext context, int i) {
    final theme = Theme.of(context);
    final selected = i == index;
    final (icon, selectedIcon, label) = items[i];
    final color = selected
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;
    return InkWell(
      onTap: () => onTap(i),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            width: selected ? 56 : 40,
            height: 30,
            decoration: BoxDecoration(
              color: selected
                  ? theme.colorScheme.primaryContainer
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(15),
            ),
            alignment: Alignment.center,
            child: AnimatedScale(
              scale: selected ? 1.12 : 1.0,
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              child: Icon(selected ? selectedIcon : icon,
                  size: 22, color: color),
            ),
          ),
          const SizedBox(height: 3),
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 240),
            style: TextStyle(
              fontFamily: 'Vazirmatn',
              fontSize: 11.5,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              color: color,
            ),
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}

/// Sun/moon toggle with a soft rotate+fade swap. Tapping switches between
/// light and dark based on the currently effective brightness.
class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return IconButton(
      tooltip: dark ? state.l.appearanceLight : state.l.appearanceDark,
      onPressed: () => state.setThemeMode(dark ? 'light' : 'dark'),
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 280),
        transitionBuilder: (child, animation) => RotationTransition(
          turns: Tween<double>(begin: 0.35, end: 0).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
          child: FadeTransition(opacity: animation, child: child),
        ),
        child: Icon(
          dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          key: ValueKey(dark),
        ),
      ),
    );
  }
}

class _AppHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;
  const _AppHeader({required this.title, this.subtitle, this.trailing});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Row(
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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleLarge),
                if (subtitle != null)
                  Text(subtitle!, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  final VoidCallback onSearchTap;
  final VoidCallback onViewAll;
  const HomeScreen(
      {super.key, required this.onSearchTap, required this.onViewAll});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final l = state.l;
    final theme = Theme.of(context);
    final nearest = state.nearestDeadlines.take(8).toList();
    final firstCards = state.nearestDeadlines.take(5).toList();
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          _AppHeader(
              title: l.appName,
              subtitle: l.nearestDeadlines,
              trailing: const ThemeToggleButton()),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextField(
              readOnly: true,
              onTap: onSearchTap,
              decoration: InputDecoration(
                hintText: l.searchHint,
                prefixIcon: const Icon(Icons.search),
              ),
            ),
          ),
          if (nearest.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
              child: Text(l.nearestDeadlines,
                  style: theme.textTheme.titleLarge),
            ),
            SizedBox(
              height: 176,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                itemCount: nearest.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (_, i) => DeadlineRailCard(
                  scholarship: nearest[i],
                  today: state.today,
                  l: l,
                  onTap: () => openDetail(context, nearest[i]),
                ),
              ),
            ),
          ],
          if (!state.profile.isComplete)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Card(
                color: theme.colorScheme.primaryContainer,
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: Icon(Icons.track_changes,
                      color: theme.colorScheme.primary, size: 28),
                  title: Text(l.buildProfile,
                      style: theme.textTheme.titleMedium),
                  subtitle:
                      Text(l.buildProfileSub, style: theme.textTheme.bodySmall),
                  trailing: const Icon(Icons.chevron_left),
                  onTap: () => openWizard(context),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SectionHeader(
              title: l.allScholarships,
              actionLabel: l.viewAll,
              onAction: onViewAll,
            ),
          ),
          for (final s in firstCards)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: ScholarshipCard(
                scholarship: s,
                today: state.today,
                l: l,
                saved: state.isSaved(s.id),
                verdict: state.profile.isComplete
                    ? evaluate(s, state.profile, state.today)
                    : null,
                onTap: () => openDetail(context, s),
                onToggleSave: () => state.toggleSave(s.id),
              ),
            ),
        ],
      ),
    );
  }
}

class ListScreen extends StatefulWidget {
  final bool focusRequested;
  final VoidCallback onFocusConsumed;
  const ListScreen(
      {super.key, required this.focusRequested, required this.onFocusConsumed});

  @override
  State<ListScreen> createState() => _ListScreenState();
}

class _ListScreenState extends State<ListScreen> {
  final TextEditingController _search = TextEditingController();
  final FocusNode _focus = FocusNode();
  String _filter = 'all';

  @override
  void didUpdateWidget(ListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusRequested) {
      widget.onFocusConsumed();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focus.requestFocus();
      });
    }
  }

  bool _matchesSearch(Scholarship s, L l, String q) {
    if (q.isEmpty) return true;
    final hay = [
      s.nameLatin,
      s.nameFa,
      s.namePs,
      s.countryFa,
      s.countryPs,
      ...s.levels.map(l.levelName),
      ...s.fields.map(l.fieldName),
    ].join(' ').toLowerCase();
    return hay.contains(q.toLowerCase());
  }

  bool _matchesFilter(Scholarship s, AppState state) {
    switch (_filter) {
      case 'soon':
        final left = s.daysLeft(state.today);
        return left != null && left >= 0 && left <= 30;
      case 'bachelor':
      case 'master':
      case 'phd':
        return s.levels.contains(_filter);
      case 'women':
        return s.womenOnly;
      case 'online':
        return s.online;
      case 'expected':
        return s.isExpected;
      default:
        return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final l = state.l;
    final theme = Theme.of(context);
    final q = _search.text.trim();
    final results = state.openScholarships
        .where((s) => _matchesFilter(s, state) && _matchesSearch(s, l, q))
        .toList()
      ..sort((a, b) {
        final da = a.deadline, db = b.deadline;
        if (da == null && db == null) return 0;
        if (da == null) return 1;
        if (db == null) return -1;
        return da.compareTo(db);
      });
    final filters = <(String, String)>[
      ('all', l.filterAll),
      ('soon', l.filterSoon),
      ('bachelor', l.levelName('bachelor')),
      ('master', l.levelName('master')),
      ('phd', l.levelName('phd')),
      ('women', l.filterWomen),
      ('online', l.filterOnline),
      ('expected', l.filterExpected),
    ];
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _AppHeader(title: l.tabList, subtitle: l.foundCount(results.length)),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextField(
              controller: _search,
              focusNode: _focus,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: l.searchHint,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: q.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => setState(_search.clear),
                      ),
              ),
            ),
          ),
          SizedBox(
            height: 52,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              itemCount: filters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final (key, label) = filters[i];
                final selected = _filter == key;
                return ChoiceChip(
                  label: Text(label),
                  selected: selected,
                  showCheckmark: false,
                  selectedColor: theme.colorScheme.primary,
                  labelStyle: TextStyle(
                    fontFamily: 'Vazirmatn',
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: selected
                        ? theme.colorScheme.onPrimary
                        : theme.colorScheme.onSurface,
                  ),
                  onSelected: (_) => setState(() => _filter = key),
                );
              },
            ),
          ),
          Expanded(
            child: results.isEmpty
                ? EmptyState(
                    icon: Icons.search_off,
                    message: l.emptyList,
                    actionLabel: l.clearSearch,
                    onAction: () => setState(() {
                      _search.clear();
                      _filter = 'all';
                    }),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: results.length,
                    itemBuilder: (_, i) {
                      final s = results[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: ScholarshipCard(
                          scholarship: s,
                          today: state.today,
                          l: l,
                          saved: state.isSaved(s.id),
                          verdict: state.profile.isComplete
                              ? evaluate(s, state.profile, state.today)
                              : null,
                          onTap: () => openDetail(context, s),
                          onToggleSave: () => state.toggleSave(s.id),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class MatchesScreen extends StatelessWidget {
  final bool standalone;
  const MatchesScreen({super.key, this.standalone = false});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final l = state.l;
    final body = !state.profile.isComplete
        ? EmptyState(
            icon: Icons.track_changes,
            message: l.buildProfileFirst,
            actionLabel: l.buildProfile,
            onAction: () => openWizard(context),
          )
        : _groups(context, state, l);
    if (!standalone) return SafeArea(child: body);
    return Scaffold(
      appBar: AppBar(title: Text(l.tabMatches)),
      body: body,
    );
  }

  Widget _groups(BuildContext context, AppState state, L l) {
    final evaluated = state.openScholarships
        .map((s) => (s, evaluate(s, state.profile, state.today)))
        .toList();
    List<(Scholarship, Verdict)> ofKind(VerdictKind k) =>
        evaluated.where((e) => e.$2.kind == k).toList();
    Widget section(String title, List<(Scholarship, Verdict)> items,
        String nextAction) {
      if (items.isEmpty) return const SizedBox.shrink();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(title: '$title (${localNum(items.length)})'),
          for (final (s, v) in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ScholarshipCard(
                    scholarship: s,
                    today: state.today,
                    l: l,
                    saved: state.isSaved(s.id),
                    verdict: v,
                    onTap: () => openDetail(context, s),
                    onToggleSave: () => state.toggleSave(s.id),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
                    child: Text(nextAction,
                        style: Theme.of(context).textTheme.bodySmall),
                  ),
                ],
              ),
            ),
        ],
      );
    }

    final eligible = ofKind(VerdictKind.eligible);
    final maybe = ofKind(VerdictKind.maybe);
    if (eligible.isEmpty && maybe.isEmpty) {
      return EmptyState(
        icon: Icons.track_changes,
        message: l.noMatchesYet,
        actionLabel: l.editProfile,
        onAction: () => openWizard(context),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(l.matchesCount(eligible.length + maybe.length),
              style: Theme.of(context).textTheme.titleLarge),
        ),
        section(l.groupEligible, eligible, l.nextActionApply),
        section(l.groupMaybe, maybe, l.nextActionFix),
      ],
    );
  }
}

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final l = state.l;
    final saved = state.scholarships
        .where((s) => state.isSaved(s.id))
        .toList()
      ..sort((a, b) {
        final da = a.deadline, db = b.deadline;
        if (da == null && db == null) return 0;
        if (da == null) return 1;
        if (db == null) return -1;
        return da.compareTo(db);
      });
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _AppHeader(title: l.tabSaved),
          Expanded(
            child: saved.isEmpty
                ? EmptyState(icon: Icons.bookmark_border, message: l.noSaved)
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    itemCount: saved.length,
                    itemBuilder: (_, i) {
                      final s = saved[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: ScholarshipCard(
                          scholarship: s,
                          today: state.today,
                          l: l,
                          saved: true,
                          verdict: state.profile.isComplete
                              ? evaluate(s, state.profile, state.today)
                              : null,
                          onTap: () => openDetail(context, s),
                          onToggleSave: () => state.toggleSave(s.id),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
