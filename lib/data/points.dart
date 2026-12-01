import 'day_record.dart';

/// All point values live here so they are easy to change.
class Pts {
  static const fard = 10;
  static const sunna = 5;
  static const afterPrayer = 3;
  static const adhanRepeat = 2;
  static const adhanDua = 2;
  static const dhikr = 5;
  static const shafa = 5;
  static const witr = 5;
  static const listening = 10;
  static const fast = 10; // bonus: not part of the daily maximum

  // Reading: first page 10, each extra page +2. Goal 20 pages.
  static const readingFirst = 10, readingExtra = 2, readingGoal = 20;
  // Qiyam: first 2 rakaat 10, each extra 2 rakaat +5. Goal 8 rakaat.
  static const qiyamFirst = 10, qiyamExtra = 5, qiyamGoal = 8;
  // Tahlil / tasbeeh: 10 points per full 100.
  static const dailyPer = 100, dailyPts = 10, dailyGoal = 100;
}

int tiered(int n, int first, int extra) => n <= 0 ? 0 : first + (n - 1) * extra;

class SunnaDef {
  const SunnaDef(this.id, this.label);
  final String id;
  final String label;
}

class PrayerDef {
  const PrayerDef(this.id, this.name, this.sunan);
  final String id;
  final String name;
  final List<SunnaDef> sunan;

  String get repeatId => '${id}_r';
  String get duaId => '${id}_d';
  String get afterId => '${id}_a';
}

const prayerDefs = [
  PrayerDef('fajr', 'الفجر', [SunnaDef('fajr_q', 'سنة ركعتين قبلها')]),
  PrayerDef('dhuhr', 'الظهر', [SunnaDef('dhuhr_q', 'سنة ٤ قبلها'), SunnaDef('dhuhr_b', 'سنة ٢ بعدها')]),
  PrayerDef('asr', 'العصر', []),
  PrayerDef('maghrib', 'المغرب', [SunnaDef('maghrib_b', 'سنة ٢ بعدها')]),
  PrayerDef('isha', 'العشاء', [SunnaDef('isha_b', 'سنة ٢ بعدها')]),
];

class SimpleItem {
  const SimpleItem(this.id, this.name, this.hint, this.pts);
  final String id, name, hint;
  final int pts;
}

const adhkarItems = [
  SimpleItem('sabah', 'أذكار الصباح', 'بعد الفجر حتى الشروق', Pts.dhikr),
  SimpleItem('masaa', 'أذكار المساء', 'بعد العصر حتى المغرب', Pts.dhikr),
  SimpleItem('nawm', 'أذكار النوم', 'قبل النوم', Pts.dhikr),
];

const nightItems = [
  SimpleItem('shafa', 'الشفع', 'ركعتان', Pts.shafa),
  SimpleItem('witr', 'الوتر', 'ركعة واحدة أو ثلاث', Pts.witr),
];

int readingPts(int pages) => tiered(pages, Pts.readingFirst, Pts.readingExtra);
int qiyamPts(int rakaat) => tiered(rakaat ~/ 2, Pts.qiyamFirst, Pts.qiyamExtra);
int dailyPts(int count) => (count ~/ Pts.dailyPer) * Pts.dailyPts;

class Score {
  const Score(this.points, this.max);
  final int points;
  final int max;
  int get pct => max == 0 ? 0 : ((points / max) * 100).round().clamp(0, 100);
  Score operator +(Score o) => Score(points + o.points, max + o.max);
}

/// Points earned today and points available today.
/// On excused days prayer, sunan, after-prayer adhkar and night prayer are paused;
/// adhan, adhkar and Quran keep counting.
Score scoreFor(DayRecord r, {required bool ramadan, int readingGoal = Pts.readingGoal}) {
  var points = 0, max = 0;
  for (final s in breakdown(r, ramadan: ramadan, readingGoal: readingGoal).values) {
    points += s.points;
    max += s.max;
  }
  return Score(points, max);
}

/// Points per habit group, used by the progress screen bars.
/// Keys: fard, sunan, after, adhan, adhkar, daily, quran, night, fast.
Map<String, Score> breakdown(DayRecord r, {required bool ramadan, int readingGoal = Pts.readingGoal}) {
  bool on(String id) => r.done.contains(id);
  final ex = r.excused;
  var fard = 0, fardMax = 0, sunan = 0, sunanMax = 0, after = 0, afterMax = 0, adhan = 0, adhanMax = 0;
  for (final p in prayerDefs) {
    adhan += (on(p.repeatId) ? Pts.adhanRepeat : 0) + (on(p.duaId) ? Pts.adhanDua : 0);
    adhanMax += Pts.adhanRepeat + Pts.adhanDua;
    if (!ex) {
      fard += on(p.id) ? Pts.fard : 0;
      fardMax += Pts.fard;
      after += on(p.afterId) ? Pts.afterPrayer : 0;
      afterMax += Pts.afterPrayer;
      sunan += p.sunan.where((s) => on(s.id)).length * Pts.sunna;
      sunanMax += p.sunan.length * Pts.sunna;
    }
  }
  var adhkar = 0, adhkarMax = 0;
  for (final a in adhkarItems) {
    adhkar += on(a.id) ? a.pts : 0;
    adhkarMax += a.pts;
  }
  var night = 0, nightMax = 0;
  if (!ex) {
    for (final n in nightItems) {
      night += on(n.id) ? n.pts : 0;
      nightMax += n.pts;
    }
    night += qiyamPts(r.qiyamRakaat);
    nightMax += qiyamPts(Pts.qiyamGoal);
  }
  return {
    'fard': Score(fard, fardMax),
    'sunan': Score(sunan, sunanMax),
    'after': Score(after, afterMax),
    'adhan': Score(adhan, adhanMax),
    'adhkar': Score(adhkar, adhkarMax),
    'daily': Score(dailyPts(r.tahlil) + dailyPts(r.tasbeeh), dailyPts(Pts.dailyGoal) * 2),
    'quran': Score(readingPts(r.readingPages) + (on('listening') ? Pts.listening : 0),
        readingPts(readingGoal) + Pts.listening),
    'night': Score(night, nightMax),
    'fast': Score(!ramadan && on('fast') ? Pts.fast : 0, 0),
  };
}
