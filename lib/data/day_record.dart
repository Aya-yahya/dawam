/// Everything the user ticked or typed for one day. Saved as JSON per date.
class PrayerEval {
  PrayerEval({this.khushoo = '', this.time = '', this.note = ''});

  /// 'high' | 'mid' | 'low' | ''
  String khushoo;

  /// 'early' | 'on' | 'late' | ''
  String time;
  String note;

  bool get isEmpty => khushoo.isEmpty && time.isEmpty && note.isEmpty;

  Map<String, dynamic> toJson() => {'k': khushoo, 't': time, 'n': note};

  factory PrayerEval.fromJson(Map<String, dynamic> j) => PrayerEval(
        khushoo: j['k'] as String? ?? '',
        time: j['t'] as String? ?? '',
        note: j['n'] as String? ?? '',
      );
}

class DayRecord {
  DayRecord({
    required this.dateKey,
    Set<String>? done,
    this.excused = false,
    this.readingPages = 0,
    this.qiyamRakaat = 0,
    this.tahlil = 0,
    this.tasbeeh = 0,
    Map<String, PrayerEval>? evals,
    Map<String, List<int>>? adhkarCounts,
  })  : done = done ?? <String>{},
        evals = evals ?? <String, PrayerEval>{},
        adhkarCounts = adhkarCounts ?? <String, List<int>>{};

  /// Tap counts in the adhkar counter, per category ('sabah', 'masaa', …).
  final Map<String, List<int>> adhkarCounts;

  /// yyyy-mm-dd (Gregorian, local).
  final String dateKey;

  /// Ids of ticked items, e.g. 'fajr', 'fajr_q', 'sabah', 'witr'.
  final Set<String> done;
  bool excused;
  int readingPages;
  int qiyamRakaat;
  int tahlil;
  int tasbeeh;
  final Map<String, PrayerEval> evals;

  PrayerEval evalFor(String prayerId) => evals.putIfAbsent(prayerId, PrayerEval.new);

  static String keyFor(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Map<String, dynamic> toJson() => {
        'date': dateKey,
        'done': done.toList(),
        'excused': excused,
        'reading': readingPages,
        'qiyam': qiyamRakaat,
        'tahlil': tahlil,
        'tasbeeh': tasbeeh,
        'evals': {
          for (final e in evals.entries)
            if (!e.value.isEmpty) e.key: e.value.toJson(),
        },
        'ak': adhkarCounts,
      };

  factory DayRecord.fromJson(Map<String, dynamic> j) => DayRecord(
        dateKey: j['date'] as String,
        done: {...(j['done'] as List? ?? const []).cast<String>()},
        excused: j['excused'] as bool? ?? false,
        readingPages: j['reading'] as int? ?? 0,
        qiyamRakaat: j['qiyam'] as int? ?? 0,
        tahlil: j['tahlil'] as int? ?? 0,
        tasbeeh: j['tasbeeh'] as int? ?? 0,
        evals: {
          for (final e in (j['evals'] as Map? ?? const {}).entries)
            e.key as String: PrayerEval.fromJson((e.value as Map).cast<String, dynamic>()),
        },
        adhkarCounts: {
          for (final e in (j['ak'] as Map? ?? const {}).entries)
            e.key as String: (e.value as List).cast<int>().toList(),
        },
      );
}
