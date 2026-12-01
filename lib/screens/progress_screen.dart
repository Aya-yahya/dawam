import 'package:material_ui/material_ui.dart';

import '../data/points.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/arabic.dart';
import '../widgets/common.dart';

/// Hijri month calendar with a colour per day, plus totals per habit.
class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  int _monthsBack = 0;

  static const _labels = {
    'fard': 'الفروض',
    'sunan': 'السنن الرواتب',
    'after': 'بعد الصلاة',
    'adhan': 'مع الأذان',
    'adhkar': 'الأذكار',
    'daily': 'تهليل وتسبيح',
    'quran': 'القرآن',
    'night': 'قيام الليل',
  };

  /// First Gregorian day of the Hijri month [back] months ago, and its length.
  (DateTime, int, HijriDay) _month(AppState s, int back) {
    final today = DateUtils.dateOnly(DateTime.now());
    var start = today.subtract(Duration(days: s.hijriOf(today).day - 1));
    for (var i = 0; i < back; i++) {
      final prevEnd = start.subtract(const Duration(days: 1));
      start = prevEnd.subtract(Duration(days: s.hijriOf(prevEnd).day - 1));
    }
    final h = s.hijriOf(start);
    var len = 29;
    if (s.hijriOf(start.add(const Duration(days: 29))).month == h.month) len = 30;
    return (start, len, h);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final c = DawamColors.of(context);
    final today = DateUtils.dateOnly(DateTime.now());
    final (start, len, h) = _month(s, _monthsBack);
    final ramadanMonth = h.month == 9;

    final levels = [
      c.line,
      Color.lerp(c.soft, c.accentInk, 0.22)!,
      Color.lerp(c.soft, c.accentInk, 0.45)!,
      Color.lerp(c.soft, c.accentInk, 0.8)!,
      c.accentInk,
    ];

    var monthScore = const Score(0, 0);
    final groups = <String, Score>{for (final k in _labels.keys) k: const Score(0, 0)};
    final cells = <Widget>[];
    for (var i = 0; i < len; i++) {
      final g = start.add(Duration(days: i));
      final isToday = DateUtils.isSameDay(g, today);
      final future = g.isAfter(today);
      final rec = future ? null : s.recordFor(g);
      int? level;
      if (rec != null) {
        final b = breakdown(rec, ramadan: ramadanMonth, readingGoal: s.readingGoal);
        final sc = b.values.fold(const Score(0, 0), (a, x) => a + x);
        monthScore = monthScore + sc;
        for (final k in _labels.keys) {
          groups[k] = groups[k]! + b[k]!;
        }
        final p = sc.pct;
        level = p == 0 ? 0 : p < 40 ? 1 : p < 70 ? 2 : p < 90 ? 3 : 4;
      }
      final day = i + 1;
      final marked = ramadanMonth ? (day >= 21 && day.isOdd) : (day >= 13 && day <= 15);
      final excused = rec?.excused ?? false;
      final fill = excused || level == null ? c.card : levels[level];
      final ink = level != null && level >= 3 && !excused ? Colors.white : (future ? c.muted : c.ink);
      cells.add(Semantics(
        label: 'يوم ${ar(day)}${excused ? '، عذر' : ''}${marked ? (ramadanMonth ? '، ليلة وتر' : '، من الأيام البيض') : ''}',
        excludeSemantics: true,
        child: Container(
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isToday ? c.accentInk : (excused ? c.ring : (level != null ? levels[level] : c.line)),
              width: isToday ? 2.5 : (excused ? 1.5 : 1.5),
            ),
          ),
          child: Stack(children: [
            Center(child: Text(ar(day), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: ink))),
            if (marked)
              PositionedDirectional(
                top: 5,
                end: 5,
                child: Container(width: 7, height: 7, decoration: BoxDecoration(color: c.accentInk, shape: BoxShape.circle)),
              ),
            if (excused)
              PositionedDirectional(
                bottom: 3,
                start: 0,
                end: 0,
                child: Text('عذر', textAlign: TextAlign.center, style: TextStyle(fontSize: 9, color: c.muted)),
              ),
          ]),
        ),
      ));
    }

    // Days in a row (ending today, or yesterday if today is still empty) with any adhkar done.
    var streak = 0;
    for (var d = today; streak < 400; d = d.subtract(const Duration(days: 1))) {
      final r = s.recordFor(d);
      final any = r != null && (r.done.contains('sabah') || r.done.contains('masaa') || r.done.contains('nawm'));
      if (!any) {
        if (DateUtils.isSameDay(d, today)) continue;
        break;
      }
      streak++;
    }

    Widget monthButton(IconData icon, String tip, VoidCallback? onTap) => IconButton.outlined(
          tooltip: tip,
          onPressed: onTap,
          style: IconButton.styleFrom(side: BorderSide(color: c.line), backgroundColor: c.card, minimumSize: const Size(44, 44)),
          icon: Icon(icon),
        );

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Text('تقدّمك في الشهر', style: displayStyle(28)),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(22)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('نسبتك في الشهر', style: TextStyle(fontSize: 14, color: c.onAccent)),
                  Text('${ar(monthScore.pct)}٪', style: displayStyle(28, color: c.onAccent)),
                  Text('${ar(monthScore.points)} من ${ar(monthScore.max)} نقطة', style: TextStyle(fontSize: 12, color: c.onAccent)),
                ]),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: DCard(
                radius: 22,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Icon(Icons.local_fire_department_outlined, size: 18, color: c.accentInk),
                    const SizedBox(width: 4),
                    Text('سلسلة الأذكار', style: TextStyle(fontSize: 14, color: c.muted)),
                  ]),
                  Text('${ar(streak)} يوم', style: displayStyle(28)),
                  Text('ورا بعض من غير ما تفوّتي', style: TextStyle(fontSize: 12, color: c.muted)),
                ]),
              ),
            ),
          ]),
          const SizedBox(height: 20),
          Row(children: [
            // Material chevrons mirror in RTL, so "left" shows as → (back in Arabic).
            monthButton(Icons.chevron_left_rounded, 'الشهر اللي فات', () => setState(() => _monthsBack++)),
            Expanded(child: Text('${hijriMonths[h.month - 1]} ${ar(h.year)}', textAlign: TextAlign.center, style: displayStyle(21))),
            monthButton(Icons.chevron_right_rounded, 'الشهر اللي بعده', _monthsBack == 0 ? null : () => setState(() => _monthsBack--)),
          ]),
          const SizedBox(height: 6),
          Row(children: [
            Container(width: 10, height: 10, decoration: BoxDecoration(color: c.accentInk, shape: BoxShape.circle)),
            const SizedBox(width: 6),
            Text(ramadanMonth ? 'ليالي الوتر في العشر الأواخر' : 'الأيام البيض للصيام: ١٣ و١٤ و١٥', style: TextStyle(fontSize: 13, color: c.muted)),
          ]),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 6,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
            childAspectRatio: 1.1,
            children: cells,
          ),
          const SizedBox(height: 10),
          Row(children: [
            Text('أقل', style: TextStyle(fontSize: 12, color: c.muted)),
            for (final l in levels)
              Container(width: 14, height: 14, margin: const EdgeInsets.symmetric(horizontal: 2), decoration: BoxDecoration(color: l, borderRadius: BorderRadius.circular(4))),
            Text('أكتر', style: TextStyle(fontSize: 12, color: c.muted)),
          ]),
          const SizedBox(height: 22),
          Text('نقاطك حسب العادة', style: displayStyle(21)),
          const SizedBox(height: 10),
          for (final e in _labels.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(children: [
                SizedBox(width: 108, child: Text(e.value, style: const TextStyle(fontSize: 14))),
                Expanded(child: Bar(frac: groups[e.key]!.max == 0 ? 0 : groups[e.key]!.points / groups[e.key]!.max)),
                SizedBox(
                  width: 48,
                  child: Text(ar(groups[e.key]!.points), textAlign: TextAlign.end, style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
              ]),
            ),
        ],
      ),
    );
  }
}
