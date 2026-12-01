import 'package:material_ui/material_ui.dart';

import '../data/day_record.dart';
import '../data/muhasaba.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/arabic.dart';
import '../widgets/common.dart';

/// Private self-review: parents, dua, charity, repentance counters.
class MuhasabaScreen extends StatefulWidget {
  const MuhasabaScreen({super.key});

  @override
  State<MuhasabaScreen> createState() => _MuhasabaScreenState();
}

class _MuhasabaScreenState extends State<MuhasabaScreen> {
  final _good = TextEditingController();
  final _wrong = TextEditingController();
  final _dua = TextEditingController();
  final _section = TextEditingController();
  final _idea = TextEditingController();
  final _sin = TextEditingController();
  String _duaFilter = 'all';
  String? _newDuaCat;

  @override
  void dispose() {
    for (final c in [_good, _wrong, _dua, _section, _idea, _sin]) {
      c.dispose();
    }
    super.dispose();
  }

  InputDecoration _field(DawamColors c, String label, [String? hint]) => InputDecoration(
        labelText: label,
        hintText: hint,
        filled: true,
        fillColor: c.bg,
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: c.ring, width: 1.5)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: c.accentInk, width: 2)),
      );

  ButtonStyle _filled(DawamColors c) => FilledButton.styleFrom(
        minimumSize: const Size(64, 48),
        backgroundColor: c.accent,
        foregroundColor: c.onAccent,
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      );

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final c = DawamColors.of(context);
    final m = s.muhasaba;
    final todayKey = DayRecord.keyFor(DateTime.now());
    _newDuaCat ??= m.duaCats.isEmpty ? null : m.duaCats.first;

    Widget title(String t, [String? sub]) => Padding(
          padding: const EdgeInsets.only(top: 22, bottom: 10),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t, style: displayStyle(22)),
            if (sub != null) Text(sub, style: TextStyle(fontSize: 13, color: c.muted, height: 1.6)),
          ]),
        );

    String dayLabel(String key) {
      final d = DateTime.tryParse(key);
      if (d == null) return key;
      final h = s.hijriOf(d);
      return '${weekdays[d.weekday]} ${ar(h.day)} ${hijriMonths[h.month - 1]}';
    }

    final shownCats = _duaFilter == 'all' ? m.duaCats : [_duaFilter];

    return Scaffold(
      appBar: AppBar(backgroundColor: c.bg, surfaceTintColor: Colors.transparent, title: Text('محاسبة النفس', style: displayStyle(24))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(color: c.soft, borderRadius: BorderRadius.circular(16)),
            child: Row(children: [
              Icon(Icons.lock_outline_rounded, size: 18, color: c.accentInk),
              const SizedBox(width: 8),
              const Expanded(child: Text('دي بينك وبين نفسك، متحفوظة على موبايلك بس.', style: TextStyle(fontSize: 14))),
            ]),
          ),

          // ---- بر الوالدين ----
          title('بر الوالدين'),
          DCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              TextField(controller: _good, minLines: 1, maxLines: 4, decoration: _field(c, 'عملت إيه حلو معاهم النهارده؟', 'مثلاً: ساعدت ماما في الفطار')),
              const SizedBox(height: 10),
              TextField(controller: _wrong, minLines: 2, maxLines: 5, decoration: _field(c, 'غلطت في إيه؟ وهصلّحه إزاي؟')),
              const SizedBox(height: 10),
              FilledButton(
                style: _filled(c),
                onPressed: () {
                  if (_good.text.trim().isEmpty && _wrong.text.trim().isEmpty) return;
                  s.updateMuhasaba((m) => m.birr.insert(0, BirrEntry(todayKey, _good.text.trim(), _wrong.text.trim())));
                  _good.clear();
                  _wrong.clear();
                  FocusScope.of(context).unfocus();
                },
                child: const Text('احفظي يومك'),
              ),
            ]),
          ),
          for (final b in m.birr.take(10))
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: DCard(
                radius: 18,
                padding: const EdgeInsets.all(14),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(dayLabel(b.dateKey), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c.accentInk)),
                  if (b.good.isNotEmpty) Text.rich(TextSpan(children: [const TextSpan(text: 'الحلو: ', style: TextStyle(fontWeight: FontWeight.w700)), TextSpan(text: b.good)])),
                  if (b.wrong.isNotEmpty) Text.rich(TextSpan(children: [const TextSpan(text: 'هصلّح: ', style: TextStyle(fontWeight: FontWeight.w700)), TextSpan(text: b.wrong)])),
                ]),
              ),
            ),

          // ---- الدعاء ----
          title('الدعاء'),
          Wrap(spacing: 6, runSpacing: 6, children: [
            TogglePill(label: 'الكل', selected: _duaFilter == 'all', fillWhenOff: c.card, onTap: () => setState(() => _duaFilter = 'all')),
            for (final cat in m.duaCats)
              TogglePill(label: cat, selected: _duaFilter == cat, fillWhenOff: c.card, onTap: () => setState(() => _duaFilter = cat)),
          ]),
          for (final cat in shownCats) ...[
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: Text(cat, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: c.accentInk))),
              Text('${ar(m.duas.where((d) => d.cat == cat).length)} دعاء', style: TextStyle(fontSize: 13, color: c.muted)),
            ]),
            const SizedBox(height: 6),
            if (!m.duas.any((d) => d.cat == cat)) Text('لسه مفيش أدعية هنا', style: TextStyle(color: c.muted)),
            for (final d in m.duas.where((d) => d.cat == cat))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: DCard(
                  radius: 18,
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 4, 6),
                  child: Row(children: [
                    Expanded(child: Text(d.text, style: const TextStyle(fontSize: 16, height: 1.8))),
                    IconButton(
                      tooltip: 'امسحي الدعاء',
                      icon: Icon(Icons.close_rounded, color: c.muted),
                      onPressed: () => s.updateMuhasaba((m) => m.duas.removeWhere((x) => x.id == d.id)),
                    ),
                  ]),
                ),
              ),
          ],
          const SizedBox(height: 10),
          DCard(
            borderColor: c.ring,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              TextField(controller: _dua, minLines: 2, maxLines: 5, decoration: _field(c, 'دعاء جديد')),
              const SizedBox(height: 10),
              const Text('حطّيه في قسم:', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Wrap(spacing: 6, runSpacing: 6, children: [
                for (final cat in m.duaCats)
                  TogglePill(label: cat, selected: _newDuaCat == cat, fillWhenOff: c.card, onTap: () => setState(() => _newDuaCat = cat)),
              ]),
              const SizedBox(height: 10),
              FilledButton(
                style: _filled(c),
                onPressed: () {
                  final t = _dua.text.trim();
                  if (t.isEmpty || _newDuaCat == null) return;
                  s.updateMuhasaba((m) => m.duas.add(Dua(m.nextDuaId, _newDuaCat!, t)));
                  _dua.clear();
                  FocusScope.of(context).unfocus();
                },
                child: const Text('ضيفي الدعاء'),
              ),
              const Divider(height: 28),
              Row(children: [
                Expanded(child: TextField(controller: _section, decoration: _field(c, 'قسم جديد', 'مثلاً: لصحابي'))),
                const SizedBox(width: 8),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(minimumSize: const Size(64, 48), side: BorderSide(color: c.accentInk, width: 1.5), foregroundColor: c.accentInk),
                  onPressed: () {
                    final n = _section.text.trim();
                    if (n.isEmpty || m.duaCats.contains(n)) return;
                    s.updateMuhasaba((m) => m.duaCats.add(n));
                    setState(() => _newDuaCat = n);
                    _section.clear();
                  },
                  child: const Text('ضيفي'),
                ),
              ]),
            ]),
          ),

          // ---- الصدقة ----
          title('الصدقة', 'علّمي على اللي عملتيه النهارده'),
          DCard(
            padding: const EdgeInsetsDirectional.fromSTEB(6, 4, 14, 4),
            child: Column(children: [
              for (final idea in m.ideas)
                Row(children: [
                  CheckCircleButton(
                    checked: idea.doneKey == todayKey,
                    label: idea.text,
                    onTap: () => s.updateMuhasaba((_) => idea.doneKey = idea.doneKey == todayKey ? '' : todayKey),
                  ),
                  const SizedBox(width: 4),
                  Expanded(child: Text(idea.text, style: const TextStyle(fontSize: 15))),
                  IconButton(
                    tooltip: 'امسحي الفكرة',
                    icon: Icon(Icons.close_rounded, size: 18, color: c.muted),
                    onPressed: () => s.updateMuhasaba((m) => m.ideas.remove(idea)),
                  ),
                ]),
            ]),
          ),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: TextField(controller: _idea, decoration: _field(c, 'فكرة صدقة جديدة'))),
            const SizedBox(width: 8),
            FilledButton(
              style: _filled(c),
              onPressed: () {
                final t = _idea.text.trim();
                if (t.isEmpty) return;
                s.updateMuhasaba((m) => m.ideas.add(SadaqaIdea(t)));
                _idea.clear();
              },
              child: const Text('ضيفي'),
            ),
          ]),

          // ---- التوبة ----
          title('التوبة من ذنب', 'زوّدي العداد كل يوم بعدّي من غيره. ولو وقعتي، باب التوبة مفتوح، ابدئي من جديد.'),
          for (final sin in m.sins)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: DCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Row(children: [
                    Expanded(child: Text(sin.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700))),
                    Text('أطول مدة: ${ar(sin.best)} يوم', style: TextStyle(fontSize: 13, color: c.muted)),
                  ]),
                  Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                    Text(ar(sin.days), style: displayStyle(44, color: c.accentInk)),
                    const SizedBox(width: 8),
                    const Text('يوم من غيره', style: TextStyle(fontSize: 15)),
                  ]),
                  const SizedBox(height: 8),
                  Row(children: [
                    Expanded(
                      child: FilledButton(
                        style: _filled(c).copyWith(
                          backgroundColor: WidgetStatePropertyAll(sin.lastKey == todayKey ? c.soft : c.accent),
                          foregroundColor: WidgetStatePropertyAll(sin.lastKey == todayKey ? c.accentInk : c.onAccent),
                        ),
                        onPressed: sin.lastKey == todayKey
                            ? null
                            : () => s.updateMuhasaba((_) {
                                  sin.days++;
                                  if (sin.days > sin.best) sin.best = sin.days;
                                  sin.lastKey = todayKey;
                                }),
                        child: Text(sin.lastKey == todayKey ? 'اتسجّل النهارده' : '+ يوم النهارده'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(minimumSize: const Size(64, 48), foregroundColor: c.ink, side: BorderSide(color: c.ring, width: 1.5)),
                      onPressed: () => s.updateMuhasaba((_) {
                        sin.days = 0;
                        sin.lastKey = '';
                      }),
                      child: const Text('ابدئي من جديد'),
                    ),
                    IconButton(
                      tooltip: 'امسحي العداد',
                      icon: Icon(Icons.delete_outline_rounded, color: c.muted),
                      onPressed: () => s.updateMuhasaba((m) => m.sins.remove(sin)),
                    ),
                  ]),
                ]),
              ),
            ),
          Row(children: [
            Expanded(child: TextField(controller: _sin, decoration: _field(c, 'ذنب عايزة أبطّله'))),
            const SizedBox(width: 8),
            FilledButton(
              style: _filled(c),
              onPressed: () {
                final t = _sin.text.trim();
                if (t.isEmpty) return;
                s.updateMuhasaba((m) => m.sins.add(SinCounter(t)));
                _sin.clear();
              },
              child: const Text('ضيفي عداد'),
            ),
          ]),
        ],
      ),
    );
  }
}
