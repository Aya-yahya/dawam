import 'package:material_ui/material_ui.dart';

import '../services/fiqh_library.dart';
import '../services/prayer_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/arabic.dart';
import '../widgets/common.dart';
import '../widgets/mascot.dart';
import 'muhasaba_screen.dart';

/// "حسابي": name, Ramadan mode, Hijri adjustment, companion and colours.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  TextEditingController? _name;

  @override
  void dispose() {
    _name?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final c = DawamColors.of(context);
    _name ??= TextEditingController(text: s.name);
    final h = s.hijri;

    Widget sectionTitle(String t, [String? sub]) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t, style: displayStyle(21)),
            if (sub != null) Text(sub, style: TextStyle(fontSize: 13, color: c.muted, height: 1.6)),
          ]),
        );

    final modes = [
      (RamadanMode.auto, 'تلقائي', 'بيشتغل لوحده أول يوم رمضان، وبيقفل بعد العيد.'),
      (RamadanMode.on, 'شغّال', 'شغّال دايمًا، حتى برا رمضان.'),
      (RamadanMode.off, 'مقفول', 'مقفول دايمًا، والتطبيق يفضل على يومك العادي.'),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: c.bg,
        surfaceTintColor: Colors.transparent,
        title: Text('حسابي', style: displayStyle(24)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          TextField(
            controller: _name,
            onChanged: s.setName,
            decoration: InputDecoration(
              labelText: 'اسمك',
              filled: true,
              fillColor: c.card,
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: c.ring, width: 1.5)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: c.accentInk, width: 2)),
            ),
          ),
          const SizedBox(height: 16),
          Material(
            color: c.accent,
            borderRadius: BorderRadius.circular(24),
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MuhasabaScreen())),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                    child: Icon(Icons.edit_note_rounded, color: c.accentInk),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('محاسبة النفس', style: displayStyle(20, color: c.onAccent)),
                      Text('بر الوالدين · الدعاء · الصدقة · التوبة', style: TextStyle(fontSize: 13, color: c.onAccent)),
                    ]),
                  ),
                  // Mirrors in RTL, so it points left (forward in Arabic).
                  Icon(Icons.chevron_right_rounded, color: c.onAccent),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 24),
          sectionTitle('وضع رمضان', 'بيضيف الإفطار والتراويح، وبيشيل صيام التطوع'),
          DCard(
            radius: 18,
            padding: const EdgeInsets.all(4),
            child: Row(children: [
              for (final m in modes)
                Expanded(
                  child: Material(
                    color: s.ramadanMode == m.$1 ? c.accent : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => s.setRamadanMode(m.$1),
                      child: SizedBox(
                        height: 44,
                        child: Center(
                          child: Text(m.$2, style: TextStyle(fontWeight: FontWeight.w700, color: s.ramadanMode == m.$1 ? c.onAccent : c.ink)),
                        ),
                      ),
                    ),
                  ),
                ),
            ]),
          ),
          const SizedBox(height: 6),
          Text(modes.firstWhere((m) => m.$1 == s.ramadanMode).$3, style: TextStyle(fontSize: 13, color: c.muted)),
          const SizedBox(height: 14),
          DCard(
            radius: 18,
            padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 8),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('التاريخ الهجري', style: TextStyle(fontWeight: FontWeight.w700)),
                  Text('${ar(h.day)} ${hijriMonths[h.month - 1]} ${ar(h.year)} · عدّليه لو الرؤية فرقت يوم',
                      style: TextStyle(fontSize: 12, color: c.muted)),
                ]),
              ),
              IconButton(onPressed: () => s.setHijriOffset(s.hijriOffset - 1), icon: const Icon(Icons.remove_rounded), tooltip: 'يوم قبل'),
              Text(ar(s.hijriOffset), style: const TextStyle(fontWeight: FontWeight.w700)),
              IconButton(onPressed: () => s.setHijriOffset(s.hijriOffset + 1), icon: const Icon(Icons.add_rounded), tooltip: 'يوم بعد'),
            ]),
          ),
          const SizedBox(height: 24),
          sectionTitle('مواعيد الصلاة', 'طريقة الحساب'),
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final m in PrayerMethod.values)
              TogglePill(label: m.label, selected: s.prayerMethod == m, fillWhenOff: c.card, onTap: () => s.setPrayerMethod(m)),
          ]),
          const SizedBox(height: 10),
          DCard(
            radius: 18,
            padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 8),
            child: Row(children: [
              Icon(Icons.location_on_outlined, color: c.accentInk),
              const SizedBox(width: 8),
              Expanded(child: Text(s.usingDeviceLocation ? s.place.label : 'الكويت (لحد ما تسمحي بالموقع)')),
              TextButton(onPressed: s.refreshLocation, child: const Text('حدّثي موقعي')),
            ]),
          ),
          const SizedBox(height: 24),
          sectionTitle('المذهب', 'لقسم الفقه بس، ومش بيغيّر مواعيد الصلاة'),
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final m in Madhhab.values)
              TogglePill(label: m.label, selected: s.madhhab == m, fillWhenOff: c.card, onTap: () => s.setMadhhab(m)),
          ]),
          const SizedBox(height: 24),
          sectionTitle('اختاري صاحبتك', 'هتظهرلك في شاشة اليوم وتشجعك'),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.35,
            children: [
              for (final m in Mascot.values)
                _PickCard(
                  selected: s.mascot == m,
                  onTap: () => s.setMascot(m),
                  label: m.label,
                  child: MascotView(mascot: m, size: 64, animate: s.mascot == m),
                ),
            ],
          ),
          const SizedBox(height: 24),
          sectionTitle('اختاري ألوانك'),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.6,
            children: [
              for (final p in AppPalette.values)
                _PickCard(
                  selected: s.palette == p,
                  onTap: () => s.setPalette(p),
                  label: p.label,
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    for (final col in [DawamColors.forPalette(p).accent, DawamColors.forPalette(p).soft, DawamColors.forPalette(p).accentInk])
                      Container(
                        width: 26,
                        height: 26,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(color: col, shape: BoxShape.circle, border: Border.all(color: c.line)),
                      ),
                  ]),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PickCard extends StatelessWidget {
  const _PickCard({required this.selected, required this.onTap, required this.label, required this.child});
  final bool selected;
  final VoidCallback onTap;
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = DawamColors.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: selected ? c.soft : c.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: selected ? c.accentInk : c.line, width: 2),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            child,
            const SizedBox(height: 6),
            Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ]),
        ),
      ),
    );
  }
}
