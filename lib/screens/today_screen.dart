import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/points.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/arabic.dart';
import '../widgets/common.dart';
import '../widgets/mascot.dart';
import 'fiqh_screen.dart';
import 'settings_screen.dart';

enum _Tab { prayer, adhkar, quran, night }

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  _Tab _tab = _Tab.prayer;
  String? _expanded; // prayer card that is open
  final Set<String> _evalOpen = {};
  late Timer _ticker;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      AppScope.of(context).ensureToday();
      setState(() => _now = DateTime.now());
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _expanded = AppScope.of(context).nextPrayer(_now).$1);
    });
  }

  @override
  void dispose() {
    _ticker.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final c = DawamColors.of(context);
    final score = s.score;
    final ramadan = s.isRamadan;
    final h = s.hijri;
    final dateLine = '${ar(h.day)} ${hijriMonths[h.month - 1]} ${ar(h.year)}';
    final headline = ramadan && h.month == 9 ? 'اليوم ${dayOrdinals[h.day]}' : '${weekdays[_now.weekday]}، ${ar(h.day)} ${hijriMonths[h.month - 1]}';

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          _header(context, s, c, dateLine, headline, ramadan),
          const SizedBox(height: 18),
          _pointsCard(context, s, c, score),
          const SizedBox(height: 14),
          if (!ramadan) ...[
            _timesCard(context, s, c),
            const SizedBox(height: 14),
          ],
          _quickRow(context, s, c, ramadan),
          if (s.today.excused)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton.icon(
                onPressed: () => openHaydhChapter(context),
                icon: const Icon(Icons.menu_book_outlined, size: 18),
                label: const Text('أحكام الحيض والنفاس'),
              ),
            ),
          const SizedBox(height: 18),
          _tabBar(context, s, c),
          const SizedBox(height: 14),
          switch (_tab) {
            _Tab.prayer => _prayerTab(context, s, c),
            _Tab.adhkar => _adhkarTab(context, s, c),
            _Tab.quran => _quranTab(context, s, c),
            _Tab.night => _nightTab(context, s, c, ramadan),
          },
        ],
      ),
    );
  }

  // ---------------- top ----------------

  Widget _header(BuildContext context, AppState s, DawamColors c, String dateLine, String headline, bool ramadan) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const AppMark(size: 28),
            const SizedBox(width: 8),
            Text('دَوَّام', style: displayStyle(17, color: c.accentInk)),
            const SizedBox(width: 6),
            Flexible(child: Text('· $dateLine', style: TextStyle(fontSize: 15, color: c.muted), overflow: TextOverflow.ellipsis)),
          ]),
          const SizedBox(height: 2),
          Text(headline, style: displayStyle(28)),
        ]),
      ),
      _squareButton(
        context,
        icon: Icons.nightlight_round,
        label: ramadan ? 'وضع رمضان شغّال، دوسي عشان تقفليه' : 'وضع رمضان مقفول، دوسي عشان تشغّليه',
        selected: ramadan,
        onTap: s.toggleRamadanQuick,
      ),
      const SizedBox(width: 8),
      _squareButton(
        context,
        icon: Icons.palette_outlined,
        label: 'حسابي والألوان',
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen())),
      ),
    ]);
  }

  Widget _squareButton(BuildContext context, {required IconData icon, required String label, required VoidCallback onTap, bool selected = false}) {
    final c = DawamColors.of(context);
    return Tooltip(
      message: label,
      child: Material(
        color: selected ? c.soft : c.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: selected ? c.accentInk : c.line, width: selected ? 1.5 : 1),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: SizedBox(width: 48, height: 48, child: Icon(icon, color: selected ? c.accentInk : c.muted, semanticLabel: label)),
        ),
      ),
    );
  }

  Widget _pointsCard(BuildContext context, AppState s, DawamColors c, Score score) {
    final pct = score.pct;
    final status = pct >= 100
        ? 'يوم كامل! تقبّل الله منك'
        : pct >= 70
            ? 'قربتي تخلّصي يومك، كمّلي!'
            : pct >= 30
                ? 'شغل حلو، يلا نكمّل'
                : 'يلا نبدأ، أول خطوة أهم خطوة';
    final msgs = s.isRamadan
        ? [status, 'متنسيش أذكار المساء قبل المغرب', 'ادعي قبل الفطار، ربنا قريب', 'اشربي مية كفاية بعد الفطار']
        : [status, 'متنسيش أذكار المساء قبل المغرب', 'ادعي بين الأذان والإقامة', 'صيام الاثنين والخميس سنة، لو تقدري'];
    final bubble = msgs[s.msgIndex % msgs.length];
    final glass = Colors.white.withValues(alpha: 0.55);

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 16, 14),
      decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(28)),
      child: Column(children: [
        Row(children: [
          ProgressRing(pct: pct, size: 72, color: c.onAccent, track: Colors.white.withValues(alpha: 0.6)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('نقاطك اليوم', style: TextStyle(fontSize: 14, color: c.onAccent)),
              Text.rich(TextSpan(children: [
                TextSpan(text: ar(score.points), style: displayStyle(30, color: c.onAccent)),
                TextSpan(text: '  من ${ar(score.max)}', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: c.onAccent)),
              ])),
            ]),
          ),
          Semantics(
            button: true,
            label: 'صاحبتك، دوسي عليها',
            child: InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: s.nextMessage,
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(color: glass, borderRadius: BorderRadius.circular(22)),
                alignment: Alignment.center,
                child: MascotView(mascot: s.mascot, size: 54),
              ),
            ),
          ),
        ]),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(color: glass, borderRadius: BorderRadius.circular(14)),
          child: Text(bubble, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: c.onAccent, height: 1.6)),
        ),
      ]),
    );
  }

  Widget _timesCard(BuildContext context, AppState s, DawamColors c) {
    final next = s.nextPrayer(_now);
    final left = next.$3.difference(_now);
    final entries = s.schedule.entries;
    return DCard(
      radius: 24,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text.rich(
                TextSpan(style: TextStyle(fontSize: 14, color: c.muted), children: [
                  const TextSpan(text: 'الصلاة الجاية: '),
                  TextSpan(text: next.$2, style: TextStyle(fontWeight: FontWeight.w700, color: c.accentInk)),
                  TextSpan(text: ' ${timeAr(next.$3)}'),
                ]),
              ),
              Text('باقي ${durationAr(left)}', style: displayStyle(30)),
            ]),
          ),
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: s.refreshLocation,
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.location_on_outlined, size: 16, color: c.muted),
                const SizedBox(width: 2),
                Text(s.place.label, style: TextStyle(fontSize: 12, color: c.muted)),
              ]),
            ),
          ),
        ]),
        const SizedBox(height: 12),
        Row(
          children: [
            for (final e in entries)
              Expanded(child: _timeCell(c, e, next.$1, _now)),
          ],
        ),
      ]),
    );
  }

  Widget _timeCell(DawamColors c, (String, String, DateTime) e, String nextId, DateTime now) {
    final isNext = e.$1 == nextId && e.$3.isAfter(now);
    final passed = !isNext && e.$3.isBefore(now);
    final bg = isNext ? c.accent : (passed ? Colors.transparent : c.soft);
    final ink = isNext ? c.onAccent : (passed ? c.muted : c.ink);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
      child: Column(children: [
        Text(e.$2, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: ink)),
        Text(timeAr(e.$3, suffix: false), style: TextStyle(fontSize: 13, color: ink)),
        Text(isNext ? 'الجاية' : (passed ? 'عدّت' : ' '), style: TextStyle(fontSize: 11, color: ink)),
      ]),
    );
  }

  Widget _quickRow(BuildContext context, AppState s, DawamColors c, bool ramadan) {
    final excused = s.today.excused;
    final Widget first = ramadan
        ? DCard(
            radius: 20,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('باقي على الإفطار', style: TextStyle(fontSize: 13, color: c.muted)),
              Text(durationAr(s.schedule.maghrib.difference(_now)), style: displayStyle(22)),
              Text('الفجر ${timeAr(s.schedule.fajr, suffix: false)} · المغرب ${timeAr(s.schedule.maghrib, suffix: false)}',
                  style: TextStyle(fontSize: 12, color: c.muted)),
            ]),
          )
        : DCard(
            radius: 20,
            color: s.isDone('fast') ? c.soft : null,
            padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 4, 6),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('صيام تطوع', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  Text('+${ar(Pts.fast)} نقاط زيادة', style: TextStyle(fontSize: 12, color: c.muted)),
                ]),
              ),
              CheckCircleButton(checked: s.isDone('fast'), onTap: () => s.toggle('fast'), label: 'صيام تطوع'),
            ]),
          );
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Expanded(child: first),
        const SizedBox(width: 10),
        Expanded(
          child: DCard(
            radius: 20,
            color: excused ? c.soft : null,
            padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 4, 6),
            child: Row(children: [
              Expanded(
                child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('معذورة اليوم', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  Text(excused ? 'الصلاة متوقفة' : 'لأيام العذر', style: TextStyle(fontSize: 12, color: c.muted)),
                ]),
              ),
              SoftSwitch(value: excused, onChanged: s.setExcused, label: 'معذورة اليوم'),
            ]),
          ),
        ),
      ]),
    );
  }

  // ---------------- tabs ----------------

  Widget _tabBar(BuildContext context, AppState s, DawamColors c) {
    final r = s.today;
    final ex = r.excused;
    final fard = prayerDefs.where((p) => s.isDone(p.id)).length;
    final adhkarDone = adhkarItems.where((a) => s.isDone(a.id)).length +
        (r.tahlil >= Pts.dailyGoal ? 1 : 0) +
        (r.tasbeeh >= Pts.dailyGoal ? 1 : 0);
    final nightDone = (r.qiyamRakaat > 0 ? 1 : 0) + nightItems.where((n) => s.isDone(n.id)).length;
    final tabs = [
      (_Tab.prayer, 'الصلاة', ex ? 'متوقفة' : '${ar(fard)} من ٥'),
      (_Tab.adhkar, 'الأذكار', '${ar(adhkarDone)} من ٥'),
      (_Tab.quran, 'القرآن', '${ar(r.readingPages)} صفحة'),
      (_Tab.night, 'الليل', ex ? 'متوقف' : '${ar(nightDone)} من ٣'),
    ];
    return DCard(
      radius: 20,
      padding: const EdgeInsets.all(4),
      child: Row(children: [
        for (final t in tabs)
          Expanded(
            child: Semantics(
              selected: _tab == t.$1,
              button: true,
              child: Material(
                color: _tab == t.$1 ? c.accent : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => setState(() => _tab = t.$1),
                  child: SizedBox(
                    height: 56,
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(t.$2, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: _tab == t.$1 ? c.onAccent : c.ink)),
                      Text(t.$3, style: TextStyle(fontSize: 12, color: _tab == t.$1 ? c.onAccent : c.muted)),
                    ]),
                  ),
                ),
              ),
            ),
          ),
      ]),
    );
  }

  Widget _prayerTab(BuildContext context, AppState s, DawamColors c) {
    final ex = s.today.excused;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(
        ex ? 'الفروض والسنن متوقفة اليوم · الترديد والدعاء شغالين' : 'دوسي على الدايرة للفرض، وعلى العدد عشان تشوفي السنن والأذكار',
        style: TextStyle(fontSize: 13, color: c.muted),
      ),
      const SizedBox(height: 10),
      for (final p in prayerDefs) ...[
        _prayerCard(context, s, c, p, ex),
        const SizedBox(height: 10),
      ],
    ]);
  }

  Widget _prayerCard(BuildContext context, AppState s, DawamColors c, PrayerDef p, bool ex) {
    final chips = <(String, String, int, bool)>[
      (p.repeatId, 'ترديد الأذان', Pts.adhanRepeat, false),
      (p.duaId, 'دعاء بعد الأذان', Pts.adhanDua, false),
      for (final sn in p.sunan) (sn.id, sn.label, Pts.sunna, ex),
      (p.afterId, 'أذكار بعد الصلاة', Pts.afterPrayer, ex),
    ];
    final active = chips.where((x) => !x.$4).toList();
    final doneCount = active.where((x) => s.isDone(x.$1)).length;
    final open = _expanded == p.id;
    final time = s.schedule.timeOf(p.id);

    return DCard(
      radius: 22,
      borderColor: open ? c.accent : null,
      padding: const EdgeInsetsDirectional.fromSTEB(6, 6, 8, 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          CheckCircleButton(checked: s.isDone(p.id), onTap: () => s.toggle(p.id), label: 'صلاة ${p.name}', enabled: !ex),
          const SizedBox(width: 4),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
              Text('الأذان ${timeAr(time)}', style: TextStyle(fontSize: 13, color: c.muted)),
            ]),
          ),
          Material(
            color: c.soft,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => setState(() => _expanded = open ? null : p.id),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text('${ar(doneCount)} من ${ar(active.length)}',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c.accentInk)),
                    Icon(open ? Icons.expand_less_rounded : Icons.expand_more_rounded, color: c.accentInk,
                        semanticLabel: open ? 'اقفلي التفاصيل' : 'افتحي التفاصيل'),
                  ]),
                ),
              ),
            ),
          ),
        ]),
        if (open) ...[
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 6),
            child: Wrap(spacing: 8, runSpacing: 8, children: [
              for (final x in chips)
                TogglePill(
                  label: x.$2,
                  trailing: '+${ar(x.$3)}',
                  selected: s.isDone(x.$1),
                  enabled: !x.$4,
                  onTap: () => s.toggle(x.$1),
                ),
            ]),
          ),
          if (!ex) ...[
            const SizedBox(height: 10),
            _evalSection(context, s, c, p),
          ],
        ],
      ]),
    );
  }

  static const _kh = [('high', 'بخشوع'), ('mid', 'نص نص'), ('low', 'سرحت كتير')];
  static const _tm = [('early', 'أول الوقت'), ('on', 'في وقتها'), ('late', 'اتأخرت')];

  Widget _evalSection(BuildContext context, AppState s, DawamColors c, PrayerDef p) {
    final ev = s.today.evalFor(p.id);
    final open = _evalOpen.contains(p.id);
    final summary = [
      for (final o in _kh) if (o.$1 == ev.khushoo) o.$2,
      for (final o in _tm) if (o.$1 == ev.time) o.$2,
    ].join(' · ');
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 6),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(44),
            side: BorderSide(color: c.ring, width: 1.5),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            foregroundColor: c.ink,
            padding: const EdgeInsets.symmetric(horizontal: 12),
          ),
          onPressed: () => setState(() => open ? _evalOpen.remove(p.id) : _evalOpen.add(p.id)),
          child: Row(children: [
            Icon(Icons.star_border_rounded, size: 20, color: c.accentInk),
            const SizedBox(width: 8),
            const Expanded(child: Text('تقييم الصلاة', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700))),
            Text(summary.isEmpty ? 'لسه' : summary, style: TextStyle(fontSize: 13, color: c.muted)),
            Icon(open ? Icons.expand_less_rounded : Icons.expand_more_rounded, size: 20),
          ]),
        ),
        if (open) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: c.soft, borderRadius: BorderRadius.circular(18)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('الخشوع', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Wrap(spacing: 6, runSpacing: 6, children: [
                for (final o in _kh)
                  TogglePill(label: o.$2, selected: ev.khushoo == o.$1, fillWhenOff: c.card, onTap: () => s.setEval(p.id, khushoo: o.$1)),
              ]),
              const SizedBox(height: 10),
              const Text('صليتيها إمتى؟', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Wrap(spacing: 6, runSpacing: 6, children: [
                for (final o in _tm)
                  TogglePill(label: o.$2, selected: ev.time == o.$1, fillWhenOff: c.card, onTap: () => s.setEval(p.id, time: o.$1)),
              ]),
              const SizedBox(height: 10),
              _NoteField(
                key: ValueKey('note-${s.today.dateKey}-${p.id}'),
                initial: ev.note,
                onChanged: (v) => s.setEval(p.id, note: v),
              ),
            ]),
          ),
        ],
      ]),
    );
  }

  Widget _simpleList(BuildContext context, AppState s, DawamColors c, List<SimpleItem> items, {bool locked = false}) {
    return DCard(
      padding: const EdgeInsetsDirectional.fromSTEB(6, 4, 14, 4),
      child: Column(children: [
        for (var i = 0; i < items.length; i++)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              border: i == items.length - 1 ? null : Border(bottom: BorderSide(color: c.line)),
            ),
            child: Row(children: [
              CheckCircleButton(checked: s.isDone(items[i].id), onTap: () => s.toggle(items[i].id), label: items[i].name, enabled: !locked),
              const SizedBox(width: 4),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(items[i].name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  Text(items[i].hint, style: TextStyle(fontSize: 13, color: c.muted)),
                ]),
              ),
              PtsBadge(items[i].pts, dim: locked),
            ]),
          ),
      ]),
    );
  }

  Widget _counterCard(DawamColors c, {required String title, required String rule, required int value, required int step, required int pts, required double frac, required ValueChanged<int> onChanged, required String unit, bool enabled = true}) {
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: DCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, height: 1.7)),
                Text(rule, style: TextStyle(fontSize: 13, color: c.muted)),
              ]),
            ),
            PtsBadge(pts),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            CounterField(value: value, step: step, onChanged: onChanged, label: unit, enabled: enabled),
            const SizedBox(width: 10),
            Expanded(child: Bar(frac: frac)),
          ]),
        ]),
      ),
    );
  }

  Widget _adhkarTab(BuildContext context, AppState s, DawamColors c) {
    final r = s.today;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _simpleList(context, s, c, adhkarItems),
      const SizedBox(height: 10),
      _counterCard(c,
          title: 'لا إله إلا الله وحده لا شريك له، له الملك وله الحمد، وهو على كل شيء قدير ×١٠٠',
          rule: 'كل ١٠٠ مرة = ${ar(Pts.dailyPts)} نقاط',
          value: r.tahlil,
          step: 10,
          pts: dailyPts(r.tahlil),
          frac: r.tahlil / Pts.dailyGoal,
          onChanged: s.setTahlil,
          unit: 'مرة'),
      const SizedBox(height: 10),
      _counterCard(c,
          title: 'سبحان الله وبحمده، سبحان الله العظيم ×١٠٠',
          rule: 'كل ١٠٠ مرة = ${ar(Pts.dailyPts)} نقاط',
          value: r.tasbeeh,
          step: 10,
          pts: dailyPts(r.tasbeeh),
          frac: r.tasbeeh / Pts.dailyGoal,
          onChanged: s.setTasbeeh,
          unit: 'مرة'),
    ]);
  }

  Widget _quranTab(BuildContext context, AppState s, DawamColors c) {
    final r = s.today;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _counterCard(c,
          title: 'ورد القراءة',
          rule: 'أول صفحة ${ar(Pts.readingFirst)} · كل صفحة زيادة +${ar(Pts.readingExtra)} · الهدف ${ar(s.readingGoal)}',
          value: r.readingPages,
          step: 1,
          pts: readingPts(r.readingPages),
          frac: r.readingPages / s.readingGoal,
          onChanged: s.setReading,
          unit: 'صفحة'),
      const SizedBox(height: 10),
      _simpleList(context, s, c, const [SimpleItem('listening', 'ورد الاستماع', 'دوسة واحدة لما تسمعيه', Pts.listening)]),
    ]);
  }

  Widget _nightTab(BuildContext context, AppState s, DawamColors c, bool ramadan) {
    final r = s.today;
    final ex = r.excused;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _counterCard(c,
          title: ramadan ? 'التراويح / القيام' : 'قيام الليل',
          rule: 'أول ركعتين ${ar(Pts.qiyamFirst)} · كل ركعتين زيادة +${ar(Pts.qiyamExtra)} · الهدف ${ar(Pts.qiyamGoal)}',
          value: r.qiyamRakaat,
          step: 2,
          pts: ex ? 0 : qiyamPts(r.qiyamRakaat),
          frac: r.qiyamRakaat / Pts.qiyamGoal,
          onChanged: s.setQiyam,
          unit: 'ركعة',
          enabled: !ex),
      const SizedBox(height: 10),
      _simpleList(context, s, c, nightItems, locked: ex),
    ]);
  }
}

/// Note box that keeps its own text while typing.
class _NoteField extends StatefulWidget {
  const _NoteField({super.key, required this.initial, required this.onChanged});
  final String initial;
  final ValueChanged<String> onChanged;

  @override
  State<_NoteField> createState() => _NoteFieldState();
}

class _NoteFieldState extends State<_NoteField> {
  late final TextEditingController _ctrl = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = DawamColors.of(context);
    return TextField(
      controller: _ctrl,
      minLines: 2,
      maxLines: 5,
      onChanged: widget.onChanged,
      decoration: InputDecoration(
        labelText: 'اكتبي لنفسك: إيه اللي شتّتك أو ساعدك؟',
        hintText: 'مثلاً: كنت مستعجلة، أو الموبايل كان جنبي',
        filled: true,
        fillColor: c.card,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: c.ring, width: 1.5)),
      ),
    );
  }
}
