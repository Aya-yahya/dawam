/// Private self-review data (never part of points or any competition).
class BirrEntry {
  BirrEntry(this.dateKey, this.good, this.wrong);
  final String dateKey;
  String good;
  String wrong;
  Map<String, dynamic> toJson() => {'d': dateKey, 'g': good, 'w': wrong};
  factory BirrEntry.fromJson(Map<String, dynamic> j) =>
      BirrEntry(j['d'] as String, j['g'] as String? ?? '', j['w'] as String? ?? '');
}

class Dua {
  Dua(this.id, this.cat, this.text);
  final int id;
  String cat;
  final String text;
  Map<String, dynamic> toJson() => {'i': id, 'c': cat, 't': text};
  factory Dua.fromJson(Map<String, dynamic> j) => Dua(j['i'] as int, j['c'] as String, j['t'] as String);
}

class SadaqaIdea {
  SadaqaIdea(this.text, [this.doneKey = '']);
  final String text;

  /// Date key of the last day it was ticked.
  String doneKey;
  Map<String, dynamic> toJson() => {'t': text, 'd': doneKey};
  factory SadaqaIdea.fromJson(Map<String, dynamic> j) => SadaqaIdea(j['t'] as String, j['d'] as String? ?? '');
}

class SinCounter {
  SinCounter(this.name, {this.days = 0, this.best = 0, this.lastKey = ''});
  final String name;
  int days;
  int best;

  /// Date key of the last "+ يوم" so it counts once a day.
  String lastKey;
  Map<String, dynamic> toJson() => {'n': name, 'd': days, 'b': best, 'l': lastKey};
  factory SinCounter.fromJson(Map<String, dynamic> j) => SinCounter(j['n'] as String,
      days: j['d'] as int? ?? 0, best: j['b'] as int? ?? 0, lastKey: j['l'] as String? ?? '');
}

class Muhasaba {
  Muhasaba({
    List<BirrEntry>? birr,
    List<String>? duaCats,
    List<Dua>? duas,
    List<SadaqaIdea>? ideas,
    List<SinCounter>? sins,
  })  : birr = birr ?? [],
        duaCats = duaCats ?? ['لنفسي', 'لأهلي', 'ليلة القدر'],
        duas = duas ??
            [
              Dua(1, 'لنفسي', 'رب اشرح لي صدري ويسر لي أمري'),
              Dua(2, 'لنفسي', 'ربنا آتنا في الدنيا حسنة وفي الآخرة حسنة وقنا عذاب النار'),
              Dua(3, 'لأهلي', 'رب ارحمهما كما ربياني صغيرا'),
              Dua(4, 'ليلة القدر', 'اللهم إنك عفو تحب العفو فاعف عني'),
            ],
        ideas = ideas ??
            [
              SadaqaIdea('إفطار صائم'),
              SadaqaIdea('ابتسامة وكلمة حلوة'),
              SadaqaIdea('هدوم مش بلبسها لحد محتاجها'),
              SadaqaIdea('مية للطيور والقطط في الشارع'),
            ],
        sins = sins ?? [];

  final List<BirrEntry> birr;
  final List<String> duaCats;
  final List<Dua> duas;
  final List<SadaqaIdea> ideas;
  final List<SinCounter> sins;

  int get nextDuaId => duas.fold<int>(0, (m, d) => d.id > m ? d.id : m) + 1;

  Map<String, dynamic> toJson() => {
        'birr': birr.map((e) => e.toJson()).toList(),
        'cats': duaCats,
        'duas': duas.map((e) => e.toJson()).toList(),
        'ideas': ideas.map((e) => e.toJson()).toList(),
        'sins': sins.map((e) => e.toJson()).toList(),
      };

  factory Muhasaba.fromJson(Map<String, dynamic> j) {
    List<Map<String, dynamic>> list(String k) =>
        (j[k] as List? ?? const []).map((e) => (e as Map).cast<String, dynamic>()).toList();
    return Muhasaba(
      birr: list('birr').map(BirrEntry.fromJson).toList(),
      duaCats: (j['cats'] as List?)?.cast<String>(),
      duas: j['duas'] == null ? null : list('duas').map(Dua.fromJson).toList(),
      ideas: j['ideas'] == null ? null : list('ideas').map(SadaqaIdea.fromJson).toList(),
      sins: list('sins').map(SinCounter.fromJson).toList(),
    );
  }
}
