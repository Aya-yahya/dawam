import 'dart:convert';

import 'package:hijri/hijri_calendar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/content.dart';
import '../data/day_record.dart';
import '../data/muhasaba.dart';
import '../data/points.dart';
import '../services/fiqh_library.dart';
import '../services/prayer_service.dart';
import '../theme/app_theme.dart';

enum RamadanMode { auto, on, off }

enum Mascot { duck, cat, bunny, lantern }

extension MascotLabel on Mascot {
  String get label => switch (this) {
        Mascot.duck => 'بطة',
        Mascot.cat => 'قطة',
        Mascot.bunny => 'أرنوبة',
        Mascot.lantern => 'فانوس',
      };
}

class HijriDay {
  const HijriDay(this.day, this.month, this.year);
  final int day, month, year;
}

/// The whole app's state. Everything is saved on the phone (no server).
class AppState extends ChangeNotifier {
  late SharedPreferences _prefs;

  String name = '';
  AppPalette palette = AppPalette.sky;
  Mascot mascot = Mascot.duck;
  RamadanMode ramadanMode = RamadanMode.auto;

  /// Shift the Hijri date by ±1–2 days to match local moon sighting.
  int hijriOffset = 0;

  Place place = Place.kuwait;
  PrayerMethod prayerMethod = PrayerMethod.kuwait;
  bool usingDeviceLocation = false;
  late PrayerSchedule schedule;
  late PrayerSchedule tomorrowSchedule;

  DayRecord today = DayRecord(dateKey: DayRecord.keyFor(DateTime.now()));
  int msgIndex = 0;

  // Quran khatma plan
  int khatmaPlan = 1; // number of khatmas
  int khatmaMonths = 1; // over how many months
  String khatmaStart = DayRecord.keyFor(DateTime.now());

  /// Saved hadiths as 'bookId:number' (text is cached by HadithApi).
  Set<String> savedHadith = {};

  /// Chosen madhhab for the fiqh section (null until picked).
  Madhhab? madhhab;

  /// Saved fiqh chapters as 'madhhab:chapterId'.
  Set<String> savedFiqh = {};

  SharedPreferences get prefs => _prefs;
  Muhasaba muhasaba = Muhasaba();

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    name = _prefs.getString('name') ?? '';
    palette = AppPalette.values.asNameMap()[_prefs.getString('palette')] ?? AppPalette.sky;
    mascot = Mascot.values.asNameMap()[_prefs.getString('mascot')] ?? Mascot.duck;
    ramadanMode = RamadanMode.values.asNameMap()[_prefs.getString('ramadanMode')] ?? RamadanMode.auto;
    hijriOffset = _prefs.getInt('hijriOffset') ?? 0;
    prayerMethod = PrayerMethod.values.asNameMap()[_prefs.getString('prayerMethod')] ?? PrayerMethod.kuwait;
    final lat = _prefs.getDouble('lat');
    final lng = _prefs.getDouble('lng');
    if (lat != null && lng != null) {
      place = Place(lat, lng, _prefs.getString('placeLabel') ?? 'موقعك');
      usingDeviceLocation = true;
    }
    khatmaPlan = _prefs.getInt('khatmaPlan') ?? 1;
    khatmaMonths = _prefs.getInt('khatmaMonths') ?? 1;
    khatmaStart = _prefs.getString('khatmaStart') ?? DayRecord.keyFor(DateTime.now());
    savedHadith = {...(_prefs.getStringList('savedHadithKeys') ?? const [])};
    madhhab = Madhhab.values.asNameMap()[_prefs.getString('madhhab')];
    savedFiqh = {...(_prefs.getStringList('savedFiqh') ?? const [])};
    final m = _prefs.getString('muhasaba');
    if (m != null) muhasaba = Muhasaba.fromJson(jsonDecode(m) as Map<String, dynamic>);
    _computeSchedule();
    _loadDay(DateTime.now());
  }

  // ---------- Day ----------

  void _loadDay(DateTime now) {
    final key = DayRecord.keyFor(now);
    final raw = _prefs.getString('day:$key');
    today = raw == null
        ? DayRecord(dateKey: key)
        : DayRecord.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  /// Call often (e.g. every second): switches to a fresh record after midnight.
  void ensureToday() {
    final now = DateTime.now();
    if (DayRecord.keyFor(now) != today.dateKey) {
      _loadDay(now);
      _computeSchedule();
      notifyListeners();
    }
  }

  void _saveDay() => _prefs.setString('day:${today.dateKey}', jsonEncode(today.toJson()));

  void _changed() {
    _saveDay();
    notifyListeners();
  }

  bool isDone(String id) => today.done.contains(id);

  void toggle(String id) {
    if (!today.done.remove(id)) today.done.add(id);
    _changed();
  }

  void setExcused(bool v) {
    today.excused = v;
    _changed();
  }

  void setReading(int v) {
    today.readingPages = v.clamp(0, 999);
    _changed();
  }

  void setQiyam(int v) {
    today.qiyamRakaat = v.clamp(0, 99);
    _changed();
  }

  void setTahlil(int v) {
    today.tahlil = v.clamp(0, 9999);
    _changed();
  }

  void setTasbeeh(int v) {
    today.tasbeeh = v.clamp(0, 9999);
    _changed();
  }

  void setEval(String prayerId, {String? khushoo, String? time, String? note}) {
    final e = today.evalFor(prayerId);
    if (khushoo != null) e.khushoo = e.khushoo == khushoo ? '' : khushoo;
    if (time != null) e.time = e.time == time ? '' : time;
    if (note != null) e.note = note;
    _changed();
  }

  Score get score => scoreFor(today, ramadan: isRamadan, readingGoal: readingGoal);

  /// The saved record for any date (null if nothing was saved that day).
  DayRecord? recordFor(DateTime d) {
    final key = DayRecord.keyFor(d);
    if (key == today.dateKey) return today;
    final raw = _prefs.getString('day:$key');
    return raw == null ? null : DayRecord.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  // ---------- Quran plan ----------

  /// Pages a day: one khatma in a month ≈ 20 pages.
  int get readingGoal => ((pagesPerJuz * khatmaPlan) / khatmaMonths).ceil();

  void setKhatmaPlan(int v) {
    khatmaPlan = v;
    _prefs.setInt('khatmaPlan', v);
    notifyListeners();
  }

  void setKhatmaMonths(int v) {
    khatmaMonths = v;
    _prefs.setInt('khatmaMonths', v);
    notifyListeners();
  }

  /// Pages read since the current khatma started (today included).
  int get khatmaPagesRead {
    final start = DateTime.tryParse(khatmaStart) ?? DateTime.now();
    final now = DateTime.now();
    var total = 0;
    var d = DateTime(start.year, start.month, start.day);
    for (var i = 0; i < 400 && !d.isAfter(now); i++) {
      total += recordFor(d)?.readingPages ?? 0;
      d = d.add(const Duration(days: 1));
    }
    return total;
  }

  void startNewKhatma() {
    khatmaStart = DayRecord.keyFor(DateTime.now().add(const Duration(days: 1)));
    _prefs.setString('khatmaStart', khatmaStart);
    notifyListeners();
  }

  // ---------- Adhkar counter ----------

  List<int> adhkarCounts(AdhkarCategory cat) {
    if (cat.id == 'daily') return [today.tahlil, today.tasbeeh];
    final saved = today.adhkarCounts[cat.id] ?? const <int>[];
    return List.generate(cat.items.length, (i) => i < saved.length ? saved[i] : 0);
  }

  void setAdhkarCounts(AdhkarCategory cat, List<int> counts) {
    if (cat.id == 'daily') {
      today.tahlil = counts[0];
      today.tasbeeh = counts[1];
    } else {
      today.adhkarCounts[cat.id] = counts;
      final complete = List.generate(cat.items.length, (i) => counts[i] >= cat.items[i].target).every((x) => x);
      if (complete) {
        if (const {'sabah', 'masaa', 'nawm'}.contains(cat.id)) {
          today.done.add(cat.id);
        } else if (cat.id == 'salah') {
          final last = lastPrayerId(DateTime.now());
          if (last != null) today.done.add('${last}_a');
        }
      }
    }
    _changed();
  }

  /// The prayer whose time most recently passed today.
  String? lastPrayerId(DateTime now) {
    String? last;
    for (final e in schedule.entries) {
      if (e.$1 != 'sunrise' && !e.$3.isAfter(now)) last = e.$1;
    }
    return last;
  }

  // ---------- Hadith ----------

  void toggleSavedHadith(String key) {
    if (!savedHadith.remove(key)) savedHadith.add(key);
    _prefs.setStringList('savedHadithKeys', savedHadith.toList());
    notifyListeners();
  }

  // ---------- Fiqh ----------

  void setMadhhab(Madhhab m) {
    madhhab = m;
    _prefs.setString('madhhab', m.name);
    notifyListeners();
  }

  void toggleSavedFiqh(String key) {
    if (!savedFiqh.remove(key)) savedFiqh.add(key);
    _prefs.setStringList('savedFiqh', savedFiqh.toList());
    notifyListeners();
  }

  // ---------- Self-review ----------

  void updateMuhasaba(void Function(Muhasaba m) change) {
    change(muhasaba);
    _prefs.setString('muhasaba', jsonEncode(muhasaba.toJson()));
    notifyListeners();
  }

  // ---------- Dates & Ramadan ----------

  HijriDay get hijri => hijriOf(DateTime.now());

  /// Hijri date of a Gregorian day, with the user's ± adjustment.
  HijriDay hijriOf(DateTime g) {
    final h = HijriCalendar.fromDate(g.add(Duration(days: hijriOffset)));
    return HijriDay(h.hDay, h.hMonth, h.hYear);
  }

  bool get isRamadan => switch (ramadanMode) {
        RamadanMode.on => true,
        RamadanMode.off => false,
        RamadanMode.auto => hijri.month == 9,
      };

  /// Quick switch from the moon button on the Today screen.
  void toggleRamadanQuick() => setRamadanMode(isRamadan ? RamadanMode.off : RamadanMode.on);

  void setRamadanMode(RamadanMode m) {
    ramadanMode = m;
    _prefs.setString('ramadanMode', m.name);
    notifyListeners();
  }

  void setHijriOffset(int v) {
    hijriOffset = v.clamp(-2, 2);
    _prefs.setInt('hijriOffset', hijriOffset);
    notifyListeners();
  }

  // ---------- Prayer times ----------

  void _computeSchedule() {
    final now = DateTime.now();
    schedule = PrayerService.compute(place, now, prayerMethod);
    tomorrowSchedule = PrayerService.compute(place, now.add(const Duration(days: 1)), prayerMethod);
  }

  void setPrayerMethod(PrayerMethod m) {
    prayerMethod = m;
    _prefs.setString('prayerMethod', m.name);
    _computeSchedule();
    notifyListeners();
  }

  /// Next of the five prayers (sunrise skipped): (id, name, time).
  (String, String, DateTime) nextPrayer(DateTime now) {
    for (final e in schedule.entries) {
      if (e.$1 == 'sunrise') continue;
      if (e.$3.isAfter(now)) return e;
    }
    return ('fajr', 'الفجر', tomorrowSchedule.fajr);
  }

  Future<void> refreshLocation() async {
    final p = await PrayerService.locate();
    if (p == null) return;
    place = p;
    usingDeviceLocation = true;
    await _prefs.setDouble('lat', p.lat);
    await _prefs.setDouble('lng', p.lng);
    await _prefs.setString('placeLabel', p.label);
    _computeSchedule();
    notifyListeners();
  }

  // ---------- Look ----------

  void setPalette(AppPalette p) {
    palette = p;
    _prefs.setString('palette', p.name);
    notifyListeners();
  }

  void setMascot(Mascot m) {
    mascot = m;
    _prefs.setString('mascot', m.name);
    notifyListeners();
  }

  void setName(String v) {
    name = v;
    _prefs.setString('name', v);
    notifyListeners();
  }

  void nextMessage() {
    msgIndex++;
    notifyListeners();
  }
}

/// Gives every widget below it access to [AppState] and rebuilds on change.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
