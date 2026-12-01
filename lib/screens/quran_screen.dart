import 'package:material_ui/material_ui.dart';

import '../data/content.dart';
import '../data/points.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/arabic.dart';
import '../widgets/common.dart';

/// Khatma goal, today's pages and the 30 juz grid.
class QuranScreen extends StatelessWidget {
  const QuranScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final c = DawamColors.of(context);
    final goal = s.readingGoal;
    final read = s.khatmaPagesRead.clamp(0, mushafPages);
    final juzDone = (read ~/ pagesPerJuz).clamp(0, 30);
    final current = juzDone >= 30 ? 30 : juzDone + 1;
    final today = s.today.readingPages;

    Widget pills<T>(List<(T, String)> opts, T value, ValueChanged<T> onPick, {bool soft = false}) => Row(children: [
          for (final o in opts)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: TogglePill(
                  label: o.$2,
                  selected: o.$1 == value,
                  onTap: () => onPick(o.$1),
                  fillWhenOff: c.card,
                ),
              ),
            ),
        ]);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Text('ورد القرآن', style: displayStyle(28)),
          const SizedBox(height: 16),
          DCard(
            radius: 24,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text('هدف الختمة', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.muted)),
              const SizedBox(height: 10),
              pills<int>(const [(1, 'ختمة'), (2, 'ختمتين'), (3, '٣ ختمات')], s.khatmaPlan, s.setKhatmaPlan),
              const SizedBox(height: 8),
              pills<int>(const [(1, 'في شهر'), (2, 'في شهرين'), (3, 'في ٣ شهور')], s.khatmaMonths, s.setKhatmaMonths),
              const SizedBox(height: 14),
              Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('ورد اليوم', style: TextStyle(fontSize: 13, color: c.muted)),
                    Text('${ar(goal)} صفحة', style: displayStyle(30)),
                  ]),
                ),
                Text('حوالي ${ar((goal / 5).ceil())} صفحات بعد كل صلاة',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.accentInk)),
              ]),
              const SizedBox(height: 12),
              Row(children: [
                CounterField(value: today, step: 1, onChanged: s.setReading, label: 'صفحة'),
                const SizedBox(width: 10),
                Expanded(child: Bar(frac: today / goal)),
              ]),
              const SizedBox(height: 8),
              Text('النهارده: ${ar(today)} من ${ar(goal)} صفحة · +${ar(readingPts(today))} نقطة',
                  style: TextStyle(fontSize: 13, color: c.muted)),
            ]),
          ),
          const SizedBox(height: 20),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Expanded(child: Text('الأجزاء', style: displayStyle(21))),
            Text('قريتي ${ar(read)} صفحة من ${ar(mushafPages)}', style: TextStyle(fontSize: 13, color: c.muted)),
          ]),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 6,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1.15,
            children: [
              for (var j = 1; j <= 30; j++)
                Semantics(
                  label: 'الجزء ${ar(j)}${j <= juzDone ? '، تمّ' : j == current ? '، الحالي' : ''}',
                  excludeSemantics: true,
                  child: Container(
                    decoration: BoxDecoration(
                      color: j <= juzDone ? c.accent : c.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: j <= juzDone ? c.accent : (j == current ? c.accentInk : c.line), width: 2),
                    ),
                    alignment: Alignment.center,
                    child: Text(ar(j),
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: j <= juzDone ? c.onAccent : (j == current ? c.accentInk : c.muted),
                        )),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          DCard(
            radius: 24,
            padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 12, 12),
            child: Row(children: [
              Icon(Icons.bookmark_border_rounded, color: c.accentInk),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('كمّلي من', style: TextStyle(fontSize: 13, color: c.muted)),
                  Text(read >= mushafPages ? 'ختمتي! ما شاء الله' : 'صفحة ${ar(read + 1)} · الجزء ${ar(current)}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                ]),
              ),
              TextButton(
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('ختمة جديدة؟'),
                      content: const Text('العدّاد هيبدأ من الصفحة الأولى من بكرة. صفحاتك القديمة هتفضل في التقدّم.'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('لأ')),
                        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('أيوه، ابدئي')),
                      ],
                    ),
                  );
                  if (ok == true) s.startNewKhatma();
                },
                child: const Text('ختمة جديدة'),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}
