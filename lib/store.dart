// App state: persistence, scholarship data loading, deadline notifications.
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'i18n.dart';
import 'models.dart';

/// Where updated scholarship data will be published. Replace REPLACE_ME with
/// the real GitHub account/repo after creating the data repository.
const remoteDataUrl =
    'https://raw.githubusercontent.com/REPLACE_ME/borsiyab-data/main/scholarships.json';

class ReminderSetting {
  bool d7;
  bool d2;
  ReminderSetting({this.d7 = false, this.d2 = false});
  bool get any => d7 || d2;
  Map<String, dynamic> toJson() => {'d7': d7, 'd2': d2};
  factory ReminderSetting.fromJson(Map<String, dynamic> j) =>
      ReminderSetting(d7: j['d7'] == true, d2: j['d2'] == true);
}

class AppState extends ChangeNotifier {
  AppState({this._todayOverride});

  final DateTime? _todayOverride;
  DateTime get today => _todayOverride ?? DateTime.now();

  bool ready = false;
  String lang = 'fa';
  String themeModeName = 'auto'; // auto | light | dark
  bool onboardingDone = false;
  Profile profile = Profile();
  List<Scholarship> scholarships = [];
  String dataCheckedAt = '';
  bool dataFromRemote = false;

  final Set<String> savedIds = {};
  final Map<String, Set<int>> checklistTicks = {};
  final Map<String, ReminderSetting> reminders = {};

  L get l => L(lang);
  bool get isFa => lang == 'fa';

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  bool _notificationsReady = false;

  Scholarship? byId(String id) {
    for (final s in scholarships) {
      if (s.id == id) return s;
    }
    return null;
  }

  List<Scholarship> get openScholarships =>
      scholarships.where((s) => !s.isClosed(today)).toList();

  /// Open scholarships with a real deadline, nearest first.
  List<Scholarship> get nearestDeadlines {
    final list = openScholarships.where((s) => s.deadline != null).toList()
      ..sort((a, b) => a.deadline!.compareTo(b.deadline!));
    return list;
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    lang = prefs.getString('lang') ?? 'fa';
    themeModeName = prefs.getString('themeMode') ?? 'auto';
    onboardingDone = prefs.getBool('onboardingDone') ?? false;
    final profileJson = prefs.getString('profile');
    if (profileJson != null) {
      profile = Profile.fromJson(jsonDecode(profileJson) as Map<String, dynamic>);
    }
    savedIds.addAll(prefs.getStringList('savedIds') ?? const []);
    final ticksJson = prefs.getString('checklistTicks');
    if (ticksJson != null) {
      (jsonDecode(ticksJson) as Map<String, dynamic>).forEach((k, v) {
        checklistTicks[k] =
            (v as List).map((e) => (e as num).toInt()).toSet();
      });
    }
    final remJson = prefs.getString('reminders');
    if (remJson != null) {
      (jsonDecode(remJson) as Map<String, dynamic>).forEach((k, v) {
        reminders[k] = ReminderSetting.fromJson(v as Map<String, dynamic>);
      });
    }

    // Data: bundled first (instant), then cache, then remote refresh.
    final bundled = await rootBundle.loadString('assets/scholarships.json');
    _applyData(bundled);
    final cached = prefs.getString('cachedData');
    if (cached != null) _applyData(cached);

    await _initNotifications();
    ready = true;
    notifyListeners();
    _refreshRemote(prefs);
  }

  void _applyData(String raw) {
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final list = (decoded['scholarships'] as List)
          .map((e) => Scholarship.fromJson(e as Map<String, dynamic>))
          .toList();
      if (list.isNotEmpty) {
        scholarships = list;
        dataCheckedAt = decoded['checkedAt']?.toString() ?? '';
      }
    } catch (_) {
      // Keep previous data on malformed payloads.
    }
  }

  Future<void> _refreshRemote(SharedPreferences prefs) async {
    try {
      final res = await http
          .get(Uri.parse(remoteDataUrl))
          .timeout(const Duration(seconds: 6));
      if (res.statusCode == 200) {
        final before = scholarships.length;
        _applyData(res.body);
        if (scholarships.isNotEmpty) {
          await prefs.setString('cachedData', res.body);
          dataFromRemote = true;
          if (scholarships.length != before) notifyListeners();
          await _rescheduleAll();
          notifyListeners();
        }
      }
    } catch (_) {
      // Offline or placeholder URL: bundled/cached data stays in use.
    }
  }

  // ---- persistence helpers ----
  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<void> setLang(String value) async {
    lang = value;
    (await _prefs).setString('lang', value);
    notifyListeners();
  }

  Future<void> setThemeMode(String value) async {
    themeModeName = value;
    (await _prefs).setString('themeMode', value);
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    onboardingDone = true;
    (await _prefs).setBool('onboardingDone', true);
    notifyListeners();
  }

  Future<void> saveProfile(Profile p) async {
    profile = p;
    (await _prefs).setString('profile', jsonEncode(p.toJson()));
    notifyListeners();
  }

  bool isSaved(String id) => savedIds.contains(id);

  Future<void> toggleSave(String id) async {
    if (savedIds.contains(id)) {
      savedIds.remove(id);
    } else {
      savedIds.add(id);
    }
    (await _prefs).setStringList('savedIds', savedIds.toList());
    notifyListeners();
  }

  Set<int> ticksFor(String id) => checklistTicks[id] ?? const {};

  Future<void> toggleTick(String id, int index) async {
    final set = checklistTicks.putIfAbsent(id, () => <int>{});
    if (set.contains(index)) {
      set.remove(index);
    } else {
      set.add(index);
    }
    final encoded = checklistTicks.map(
        (k, v) => MapEntry(k, v.toList()));
    (await _prefs).setString('checklistTicks', jsonEncode(encoded));
    notifyListeners();
  }

  ReminderSetting reminderFor(String id) =>
      reminders[id] ?? ReminderSetting();

  Future<void> setReminder(String id, {bool? d7, bool? d2}) async {
    final r = reminders.putIfAbsent(id, () => ReminderSetting());
    if (d7 != null) r.d7 = d7;
    if (d2 != null) r.d2 = d2;
    final encoded = reminders.map((k, v) => MapEntry(k, v.toJson()));
    (await _prefs).setString('reminders', jsonEncode(encoded));
    await _scheduleFor(id);
    notifyListeners();
  }

  // ---- notifications ----
  Future<void> _initNotifications() async {
    try {
      tzdata.initializeTimeZones();
      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      await _notifications.initialize(
          settings: const InitializationSettings(android: android));
      _notificationsReady = true;
    } catch (_) {
      _notificationsReady = false;
    }
  }

  /// Ask for the Android 13+ notification permission. Returns true if granted.
  Future<bool> requestNotificationPermission() async {
    if (!_notificationsReady) return false;
    final android = _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return false;
    final granted = await android.requestNotificationsPermission();
    return granted ?? false;
  }

  int _notifId(String scholarshipId, int daysBefore) =>
      (scholarshipId.hashCode & 0x3FFFFFFF) * 2 + (daysBefore == 7 ? 0 : 1);

  Future<void> _scheduleFor(String id) async {
    if (!_notificationsReady) return;
    final s = byId(id);
    if (s == null) return;
    final r = reminderFor(id);
    for (final days in [7, 2]) {
      final nid = _notifId(id, days);
      await _notifications.cancel(id: nid);
      final enabled = days == 7 ? r.d7 : r.d2;
      final deadline = s.deadline;
      if (!enabled || deadline == null) continue;
      final when = DateTime(deadline.year, deadline.month, deadline.day)
          .subtract(Duration(days: days))
          .add(const Duration(hours: 9));
      if (when.isBefore(today)) continue;
      final tzWhen = tz.TZDateTime.from(when, tz.local);
      final name = isFa ? s.nameFa : s.namePs;
      await _notifications.zonedSchedule(
        id: nid,
        title: l.notifTitle(name),
        body: l.notifBody(name, days),
        scheduledDate: tzWhen,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'deadline_reminders',
            l.notifChannelName,
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        // Inexact scheduling avoids the Android 12+ exact-alarm permission;
        // the reminder still fires on the right morning.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  Future<void> _rescheduleAll() async {
    for (final id in reminders.keys) {
      await _scheduleFor(id);
    }
  }
}
