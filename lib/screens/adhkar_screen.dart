import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/content.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/arabic.dart';
import '../widgets/common.dart';

/// Tasbeeh counter for morning, evening, sleep, after-prayer and daily adhkar.
class AdhkarScreen extends StatefulWidget {
  const AdhkarScreen({super.key});

  @override
  State<AdhkarScreen> createState() => _AdhkarScreenState();
}

class _AdhkarScreenState extends State<AdhkarScreen> {
  int _catIndex = 0;
  int? _item; // selected dhikr; null = first unfinished

  AdhkarCategory get _cat => adhkarCategories[_catIndex];

  int _firstOpen(List<int> counts) {
    for (var i = 0; i < counts.length; i++) {
      if (counts[i] < _cat.items[i].target) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final c = DawamColors.of(context);
    final counts = s.adhkarCounts(_cat);
    final idx = _item ?? _firstOpen(counts);
    final cur = _cat.items[idx];
    final allDone = List.generate(counts.length, (i) => counts[i] >= _cat.items[i].target).every((x) => x);

    void tap() {
      if (counts[idx] >= cur.target) return;
      HapticFeedback.selectionClick();
      final next = [...counts]..[idx] = counts[idx] + 1;
      s.setAdhkarCounts(_cat, next);
      if (next[idx] >= cur.target) {
        HapticFeedback.mediumImpact();
        setState(() => _item = null);
      }
    }

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Row(children: [
            Expanded(child: Text('الأذكار', style: displayStyle(28))),
            OutlinedButton(
              onPressed: () {
                s.setAdhkarCounts(_cat, List.filled(_cat.items.length, 0));
                setState(() => _item = 0);
              },
              style: OutlinedButton.styleFrom(minimumSize: const Size(44, 44), foregroundColor: c.ink, side: BorderSide(color: c.ring, width: 1.5)),
              child: const Text('إعادة'),
            ),
          ]),
          const SizedBox(height: 14),
          DCard(
            radius: 18,
            padding: const EdgeInsets.all(4),
            child: Wrap(spacing: 4, runSpacing: 4, children: [
              for (var i = 0; i < adhkarCategories.length; i++)
                TogglePill(
                  label: adhkarCategories[i].label,
                  selected: i == _catIndex,
                  onTap: () => setState(() {
                    _catIndex = i;
                    _item = null;
                  }),
                ),
            ]),
          ),
          const SizedBox(height: 14),
          DCard(
            radius: 26,
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 20),
            child: Column(children: [
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 64),
                child: Center(
                  child: Text(cur.text, textAlign: TextAlign.center, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w500, height: 1.75)),
                ),
              ),
              const SizedBox(height: 16),
              Semantics(
                button: true,
                label: 'تسبيحة، ${ar(counts[idx])} من ${ar(cur.target)}',
                excludeSemantics: true,
                child: Material(
                  color: c.soft,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: tap,
                    child: SizedBox(
                      width: 170,
                      height: 170,
                      child: Stack(alignment: Alignment.center, children: [
                        SizedBox(
                          width: 160,
                          height: 160,
                          child: CircularProgressIndicator(
                            value: (counts[idx] / cur.target).clamp(0, 1),
                            strokeWidth: 9,
                            strokeCap: StrokeCap.round,
                            backgroundColor: c.line,
                            valueColor: AlwaysStoppedAnimation(c.accentInk),
                          ),
                        ),
                        Column(mainAxisSize: MainAxisSize.min, children: [
                          Text(ar(counts[idx]), style: displayStyle(46)),
                          Text('من ${ar(cur.target)}', style: TextStyle(fontSize: 14, color: c.muted)),
                        ]),
                      ]),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(allDone ? 'خلّصتي أذكار ${_cat.label} · تقبّل الله' : 'اضغطي على الدايرة مع كل ذكر',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: c.accentInk)),
            ]),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: allDone ? null : () => s.setAdhkarCounts(_cat, [for (final d in _cat.items) d.target]),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              backgroundColor: c.accent,
              foregroundColor: c.onAccent,
              textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            ),
            icon: const Icon(Icons.check_rounded),
            label: Text(allDone ? 'تمّت أذكار ${_cat.label}' : 'قلتها كلها · سجّلي أذكار ${_cat.label}'),
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < _cat.items.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Material(
                color: c.card,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: i == idx ? c.accentInk : c.line, width: 1.5),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => setState(() => _item = i),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: Row(children: [
                        Icon(
                          counts[i] >= _cat.items[i].target ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                          size: 22,
                          color: counts[i] >= _cat.items[i].target ? c.accentInk : c.ring,
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: Text(_cat.items[i].text, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14))),
                        Text('${ar(counts[i])} / ${ar(_cat.items[i].target)}', style: TextStyle(fontSize: 13, color: c.muted)),
                      ]),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
