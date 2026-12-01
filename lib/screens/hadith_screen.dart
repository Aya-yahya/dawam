import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../services/hadith_api.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/arabic.dart';
import '../widgets/common.dart';

/// Hadiths loaded from the open-source hadith-api, cached on the phone.
class HadithScreen extends StatefulWidget {
  const HadithScreen({super.key});

  @override
  State<HadithScreen> createState() => _HadithScreenState();
}

class _HadithScreenState extends State<HadithScreen> {
  HadithApi? _api;
  late Future<HadithEntry> _daily;
  HadithBook _book = hadithBooks.first;
  final Map<String, int> _numbers = {for (final b in hadithBooks) b.id: 1};
  late Future<HadithEntry> _current;
  bool _showSaved = false;
  final _jump = TextEditingController();
  final _search = TextEditingController();
  final _rand = math.Random();
  Future<List<HadithEntry>>? _results;
  String _resultsFor = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_api != null) return;
    _api = HadithApi(AppScope.of(context).prefs);
    final now = DateTime.now();
    final dayOfYear = now.difference(DateTime(now.year)).inDays;
    _daily = _api!.get(hadithBooks.first, dayOfYear % hadithBooks.first.count + 1);
    _current = _api!.get(_book, _numbers[_book.id]!);
  }

  @override
  void dispose() {
    _jump.dispose();
    _search.dispose();
    super.dispose();
  }

  void _runSearch() {
    final q = _search.text.trim();
    FocusScope.of(context).unfocus();
    setState(() {
      _resultsFor = q;
      _results = q.length < 2 ? null : _api!.search(_book, q);
    });
  }

  void _go(int n) {
    final clamped = n < 1 ? _book.count : (n > _book.count ? 1 : n);
    setState(() {
      _numbers[_book.id] = clamped;
      _current = _api!.get(_book, clamped);
    });
  }

  void _pickBook(HadithBook b) => setState(() {
        _showSaved = false;
        _book = b;
        _current = _api!.get(b, _numbers[b.id]!);
        _results = null;
      });

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final c = DawamColors.of(context);

    Widget saveButton(HadithEntry e, {bool onAccent = false}) {
      final saved = s.savedHadith.contains(e.key);
      return IconButton(
        tooltip: saved ? 'شيلي من المحفوظة' : 'احفظي الحديث',
        onPressed: e.text.isEmpty ? null : () => s.toggleSavedHadith(e.key),
        icon: Icon(saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded, color: onAccent ? c.onAccent : c.accentInk),
      );
    }

    Widget loader(Future<HadithEntry> future, Widget Function(HadithEntry) done, {Color? ink, VoidCallback? retry}) =>
        FutureBuilder<HadithEntry>(
          future: future,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return Padding(
                padding: const EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator(color: ink ?? c.accentInk)),
              );
            }
            if (snap.hasError) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(children: [
                  Text('محتاجة إنترنت عشان الحديث ده يتحمّل أول مرة. بعد كده هيفضل متحفوظ على موبايلك.',
                      textAlign: TextAlign.center, style: TextStyle(color: ink ?? c.muted)),
                  if (retry != null) TextButton(onPressed: retry, child: const Text('جرّبي تاني')),
                ]),
              );
            }
            return done(snap.data!);
          },
        );

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Text('أحاديث', style: displayStyle(28)),
          Text('من مصدر مفتوح ومجاني (hadith-api)', style: TextStyle(fontSize: 12, color: c.muted)),
          const SizedBox(height: 14),

          // ---- Hadith of the day ----
          Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 12, 10),
            decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(26)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('حديث اليوم', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.onAccent)),
              const SizedBox(height: 8),
              loader(
                _daily,
                (e) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(e.text, style: TextStyle(fontSize: 18, height: 1.9, fontWeight: FontWeight.w500, color: c.onAccent)),
                  Row(children: [
                    Expanded(child: Text('${e.book.name} · ${ar(e.number)}', style: TextStyle(fontSize: 14, color: c.onAccent))),
                    saveButton(e, onAccent: true),
                  ]),
                ]),
                ink: c.onAccent,
              ),
            ]),
          ),
          const SizedBox(height: 16),

          // ---- Books ----
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final b in hadithBooks)
              TogglePill(label: b.name, selected: !_showSaved && _book.id == b.id, fillWhenOff: c.card, onTap: () => _pickBook(b)),
            TogglePill(
              label: 'المحفوظة (${ar(s.savedHadith.length)})',
              selected: _showSaved,
              fillWhenOff: c.card,
              onTap: () => setState(() => _showSaved = true),
            ),
          ]),
          const SizedBox(height: 14),

          if (!_showSaved) ...[
            TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _runSearch(),
              decoration: InputDecoration(
                labelText: 'ابحثي في ${_book.name}',
                hintText: 'مثلاً: الصبر، الصلاة، الوالدين',
                filled: true,
                fillColor: c.card,
                prefixIcon: Icon(Icons.search_rounded, color: c.accentInk),
                suffixIcon: _results == null
                    ? null
                    : IconButton(
                        tooltip: 'امسحي البحث',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => setState(() {
                          _search.clear();
                          _results = null;
                        }),
                      ),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: c.ring, width: 1.5)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: c.accentInk, width: 2)),
              ),
            ),
            const SizedBox(height: 12),
          ],

          if (!_showSaved && _results != null)
            FutureBuilder<List<HadithEntry>>(
              future: _results,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(children: [
                      CircularProgressIndicator(color: c.accentInk),
                      const SizedBox(height: 8),
                      Text('بنحمّل ${_book.name} عشان ندوّر فيه، أول مرة بس…', style: TextStyle(color: c.muted)),
                    ]),
                  );
                }
                if (snap.hasError) {
                  return DCard(child: Text('البحث محتاج إنترنت. جرّبي تاني.', textAlign: TextAlign.center, style: TextStyle(color: c.muted)));
                }
                final list = snap.data!;
                return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text(
                    list.isEmpty
                        ? 'مفيش نتايج لـ "$_resultsFor" في ${_book.name}'
                        : '${ar(list.length)}${list.length >= 50 ? '+' : ''} نتيجة لـ "$_resultsFor"',
                    style: TextStyle(fontSize: 13, color: c.muted),
                  ),
                  const SizedBox(height: 8),
                  for (final e in list)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Material(
                        color: c.card,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: c.line)),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () {
                            _results = null;
                            _go(e.number); // calls setState
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text('حديث ${ar(e.number)}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c.accentInk)),
                              Text(e.text, maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, height: 1.8)),
                            ]),
                          ),
                        ),
                      ),
                    ),
                ]);
              },
            ),

          if (!_showSaved && _results == null) ...[
            DCard(
              padding: const EdgeInsetsDirectional.fromSTEB(18, 16, 8, 8),
              child: loader(
                _current,
                (e) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${e.book.name} · حديث ${ar(e.number)} من ${ar(e.book.count)}',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c.accentInk)),
                  const SizedBox(height: 8),
                  Text(
                    e.text.isEmpty ? 'الرقم ده مالوش نص عربي في المصدر. جرّبي اللي بعده.' : e.text,
                    style: TextStyle(fontSize: 18, height: 1.9, color: e.text.isEmpty ? c.muted : c.ink),
                  ),
                  Row(children: [
                    IconButton(tooltip: 'الحديث اللي قبله', onPressed: () => _go(e.number - 1), icon: const Icon(Icons.chevron_right_rounded)),
                    IconButton(tooltip: 'الحديث اللي بعده', onPressed: () => _go(e.number + 1), icon: const Icon(Icons.chevron_left_rounded)),
                    TextButton.icon(
                      onPressed: () => _go(_rand.nextInt(_book.count) + 1),
                      icon: const Icon(Icons.shuffle_rounded, size: 18),
                      label: const Text('حديث عشوائي'),
                    ),
                    const Spacer(),
                    saveButton(e),
                  ]),
                ]),
                retry: () => _go(_numbers[_book.id]!),
              ),
            ),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(
                child: TextField(
                  controller: _jump,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'روحي لحديث رقم',
                    filled: true,
                    fillColor: c.card,
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: c.ring, width: 1.5)),
                  ),
                  onSubmitted: (v) => _go(parseNum(v)),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(64, 52), backgroundColor: c.accent, foregroundColor: c.onAccent),
                onPressed: () {
                  _go(parseNum(_jump.text));
                  FocusScope.of(context).unfocus();
                },
                child: const Text('روحي'),
              ),
            ]),
          ],

          if (_showSaved) ...[
            if (s.savedHadith.isEmpty)
              DCard(
                child: Text('لسه مفيش أحاديث محفوظة. دوسي على علامة الحفظ جنب أي حديث.',
                    textAlign: TextAlign.center, style: TextStyle(color: c.muted)),
              ),
            for (final key in s.savedHadith)
              Builder(builder: (context) {
                final parts = key.split(':');
                final book = bookById(parts.first);
                final n = int.tryParse(parts.last) ?? 1;
                final text = _api!.cached(book.id, n) ?? '';
                final entry = HadithEntry(book, n, text);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: DCard(
                    padding: const EdgeInsetsDirectional.fromSTEB(18, 14, 8, 6),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(text, style: const TextStyle(fontSize: 17, height: 1.9)),
                      Row(children: [
                        Expanded(child: Text('${book.name} · ${ar(n)}', style: TextStyle(fontSize: 13, color: c.muted))),
                        saveButton(entry),
                      ]),
                    ]),
                  ),
                );
              }),
          ],
        ],
      ),
    );
  }
}
