// Fixed religious content. Have a qualified person review the texts and
// sources before publishing the app.

class Dhikr {
  const Dhikr(this.text, this.target);
  final String text;
  final int target;
}

class AdhkarCategory {
  const AdhkarCategory(this.id, this.label, this.items);
  final String id;
  final String label;
  final List<Dhikr> items;
}

const _tahlil = 'لا إله إلا الله وحده لا شريك له، له الملك وله الحمد، وهو على كل شيء قدير';
const _bismillah = 'بسم الله الذي لا يضر مع اسمه شيء في الأرض ولا في السماء وهو السميع العليم';

const adhkarCategories = [
  AdhkarCategory('sabah', 'الصباح', [
    Dhikr('اللهم بك أصبحنا، وبك أمسينا، وبك نحيا، وبك نموت، وإليك النشور', 1),
    Dhikr('سبحان الله وبحمده', 100),
    Dhikr(_tahlil, 10),
    Dhikr(_bismillah, 3),
  ]),
  AdhkarCategory('masaa', 'المساء', [
    Dhikr('اللهم بك أمسينا، وبك أصبحنا، وبك نحيا، وبك نموت، وإليك المصير', 1),
    Dhikr('أعوذ بكلمات الله التامات من شر ما خلق', 3),
    Dhikr(_bismillah, 3),
    Dhikr('سبحان الله وبحمده', 100),
  ]),
  AdhkarCategory('nawm', 'النوم', [
    Dhikr('باسمك اللهم أموت وأحيا', 1),
    Dhikr('سبحان الله', 33),
    Dhikr('الحمد لله', 33),
    Dhikr('الله أكبر', 34),
  ]),
  AdhkarCategory('salah', 'بعد الصلاة', [
    Dhikr('أستغفر الله', 3),
    Dhikr('اللهم أنت السلام ومنك السلام، تباركت يا ذا الجلال والإكرام', 1),
    Dhikr('سبحان الله', 33),
    Dhikr('الحمد لله', 33),
    Dhikr('الله أكبر', 33),
    Dhikr(_tahlil, 1),
  ]),
  AdhkarCategory('daily', 'اليوم', [
    Dhikr(_tahlil, 100),
    Dhikr('سبحان الله وبحمده، سبحان الله العظيم', 100),
  ]),
];

/// Madinah mushaf.
const mushafPages = 604;
const pagesPerJuz = 20;
