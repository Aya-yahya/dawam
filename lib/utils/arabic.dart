// Small helpers for Arabic display: Arabic-Indic digits, times, Hijri names.

const _digits = '٠١٢٣٤٥٦٧٨٩';

/// Converts Western digits in [value] to Arabic-Indic digits.
String ar(Object value) => value
    .toString()
    .replaceAllMapped(RegExp(r'\d'), (m) => _digits[int.parse(m[0]!)]);

/// Parses a number typed with Arabic-Indic or Western digits. Invalid → 0.
int parseNum(String input) {
  final western = input.replaceAllMapped(
    RegExp('[٠-٩]'),
    (m) => _digits.indexOf(m[0]!).toString(),
  );
  final n = int.tryParse(western.trim()) ?? 0;
  return n < 0 ? 0 : (n > 999 ? 999 : n);
}

/// 12-hour clock in Arabic digits, e.g. "٣:١٦ م".
String timeAr(DateTime t, {bool suffix = true}) {
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final m = t.minute.toString().padLeft(2, '0');
  final s = suffix ? (t.hour < 12 ? ' ص' : ' م') : '';
  return '${ar('$h:$m')}$s';
}

/// Countdown like "١:١٢:٠٥".
String durationAr(Duration d) {
  if (d.isNegative) d = Duration.zero;
  final h = d.inHours;
  final m = (d.inMinutes % 60).toString().padLeft(2, '0');
  final s = (d.inSeconds % 60).toString().padLeft(2, '0');
  return ar('$h:$m:$s');
}

/// For searching: drops tashkeel and tatweel and unifies alef/ya/ta-marbuta
/// forms, so "الأعمال" matches "الْأَعْمَالُ".
String normalizeAr(String s) => s
    .replaceAll(RegExp('[ً-ٰٟـۖ-ۭ]'), '')
    .replaceAll(RegExp('[أإآٱ]'), 'ا')
    .replaceAll('ى', 'ي')
    .replaceAll('ة', 'ه')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

const hijriMonths = [
  'محرم', 'صفر', 'ربيع الأول', 'ربيع الآخر', 'جمادى الأولى', 'جمادى الآخرة',
  'رجب', 'شعبان', 'رمضان', 'شوال', 'ذو القعدة', 'ذو الحجة',
];

/// Index with DateTime.weekday (1 = Monday).
const weekdays = ['', 'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];

const dayOrdinals = [
  '', 'الأول', 'الثاني', 'الثالث', 'الرابع', 'الخامس', 'السادس', 'السابع',
  'الثامن', 'التاسع', 'العاشر', 'الحادي عشر', 'الثاني عشر', 'الثالث عشر',
  'الرابع عشر', 'الخامس عشر', 'السادس عشر', 'السابع عشر', 'الثامن عشر',
  'التاسع عشر', 'العشرون', 'الحادي والعشرون', 'الثاني والعشرون',
  'الثالث والعشرون', 'الرابع والعشرون', 'الخامس والعشرون',
  'السادس والعشرون', 'السابع والعشرون', 'الثامن والعشرون',
  'التاسع والعشرون', 'الثلاثون',
];
