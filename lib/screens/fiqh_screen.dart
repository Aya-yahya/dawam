import 'package:material_ui/material_ui.dart';

import '../services/fiqh_library.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/arabic.dart';
import '../widgets/common.dart';

/// Opens the menstruation chapter of the chosen book, or the madhhab choice
/// first if nothing is chosen yet.
Future<void> openHaydhChapter(BuildContext context) async {
  final m = AppScope.of(context).madhhab;
  final nav = Navigator.of(context);
  if (m == null) {
    await nav.push(MaterialPageRoute(builder: (_) => const _FiqhPage()));
    return;
  }
  final book = await FiqhLibrary.load(m);
  await nav.push(MaterialPageRoute(builder: (_) => FiqhChapterScreen(book: book, chapter: book.haydh)));
}

/// [FiqhScreen] as a page of its own, with a back button.
class _FiqhPage extends StatelessWidget {
  const _FiqhPage();

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(backgroundColor: DawamColors.of(context).bg, surfaceTintColor: Colors.transparent),
        body: const FiqhScreen(),
      );
}

/// Shown on every fiqh page until a qualified person has reviewed the texts.
class FiqhNotice extends StatelessWidget {
  const FiqhNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final c = DawamColors.of(context);
    return DCard(
      radius: 18,
      color: c.soft,
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(Icons.info_outline_rounded, color: c.accentInk, size: 22),
        const SizedBox(width: 10),
        const Expanded(
          child: Text(
            'نسخة تجريبية: النصوص دي لسه متراجعتش من متخصص. هي للدراسة مش للفتوى، ولو عندك سؤال يخصك اسألي أهل العلم.',
            style: TextStyle(fontSize: 13, height: 1.7),
          ),
        ),
      ]),
    );
  }
}

/// Credit and licence for the texts, required by OpenITI's licence
/// (see assets/fiqh/LICENSE.md).
class FiqhCredit extends StatelessWidget {
  const FiqhCredit({super.key});

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(fontSize: 12, height: 1.7, color: DawamColors.of(context).muted);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('النصوص من مشروع OpenITI، برخصة CC BY-NC-SA 4.0. أخدنا منها أبواب العبادات بس، وقسمناها فقرات من غير ما نغيّر الكلام.', style: style),
      SelectableText('openiti.org\ncreativecommons.org/licenses/by-nc-sa/4.0', textDirection: TextDirection.ltr, style: style),
    ]);
  }
}

/// One classical book for the chosen madhhab: purification, prayer, fasting.
class FiqhScreen extends StatefulWidget {
  const FiqhScreen({super.key});

  @override
  State<FiqhScreen> createState() => _FiqhScreenState();
}

class _FiqhScreenState extends State<FiqhScreen> {
  static const _parts = ['الطهارة', 'الصلاة', 'الصيام'];
  static const _saved = 'saved';

  final _search = TextEditingController();
  String _query = '';
  String _part = _parts.first;
  bool _choosing = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clearSearch() => setState(() {
        _search.clear();
        _query = '';
      });

  void _open(FiqhBook book, FiqhChapter chapter) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => FiqhChapterScreen(book: book, chapter: chapter)));

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final c = DawamColors.of(context);
    final m = s.madhhab;
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Text('فقه', style: displayStyle(28)),
          Text('من كتب الفقه القديمة، بنصها الأصلي', style: TextStyle(fontSize: 12, color: c.muted)),
          const SizedBox(height: 14),
          const FiqhNotice(),
          const SizedBox(height: 16),
          if (m == null || _choosing)
            ..._chooser(s, c)
          else
            FutureBuilder<FiqhBook>(
              future: FiqhLibrary.load(m),
              builder: (context, snap) {
                if (snap.hasError) return const DCard(child: Text('الكتاب مفتحش. اقفلي التطبيق وافتحيه تاني.'));
                final book = snap.data;
                if (book == null || book.madhhab != m) {
                  return Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator(color: c.accentInk)),
                  );
                }
                return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: _bookView(s, c, book));
              },
            ),
          const SizedBox(height: 12),
          const FiqhCredit(),
        ],
      ),
    );
  }

  List<Widget> _chooser(AppState s, DawamColors c) => [
        Text('اختاري مذهبك', style: displayStyle(21)),
        Text('هيظهرلك كتاب المذهب ده بس، وتقدري تغيّريه في أي وقت.', style: TextStyle(fontSize: 13, color: c.muted, height: 1.6)),
        const SizedBox(height: 10),
        for (final m in Madhhab.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _TapCard(
              title: 'المذهب ${m.label}',
              subtitle: 'كتاب ${m.bookTitle}',
              selected: s.madhhab == m,
              onTap: () {
                s.setMadhhab(m);
                _clearSearch();
                setState(() => _choosing = false);
              },
            ),
          ),
      ];

  List<Widget> _bookView(AppState s, DawamColors c, FiqhBook book) {
    final saved = [for (final ch in book.chapters) if (s.savedFiqh.contains(book.keyOf(ch))) ch];
    final shown = _part == _saved ? saved : book.chapters.where((x) => x.part == _part).toList();
    final hits = _query.isEmpty ? null : book.search(_query);
    return [
      Container(
        padding: const EdgeInsetsDirectional.fromSTEB(18, 14, 8, 10),
        decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(26)),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(book.title, style: displayStyle(22, color: c.onAccent)),
              Text('${book.author} (ت ${ar(book.died)} هـ) · المذهب ${book.madhhab.label}',
                  style: TextStyle(fontSize: 13, height: 1.6, color: c.onAccent)),
            ]),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: c.onAccent),
            onPressed: () => setState(() => _choosing = true),
            child: const Text('غيّري المذهب'),
          ),
        ]),
      ),
      const SizedBox(height: 14),
      TextField(
        controller: _search,
        textInputAction: TextInputAction.search,
        onSubmitted: (v) => setState(() => _query = v.trim()),
        decoration: InputDecoration(
          labelText: 'ابحثي في ${book.title}',
          hintText: 'مثلاً: التيمم، السهو، السفر',
          filled: true,
          fillColor: c.card,
          prefixIcon: Icon(Icons.search_rounded, color: c.accentInk),
          suffixIcon: hits == null
              ? null
              : IconButton(tooltip: 'امسحي البحث', icon: const Icon(Icons.close_rounded), onPressed: _clearSearch),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: c.ring, width: 1.5)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: c.accentInk, width: 2)),
        ),
      ),
      const SizedBox(height: 12),
      if (hits != null) ...[
        Text(hits.isEmpty ? 'مفيش نتايج لـ "$_query"' : '${ar(hits.length)}${hits.length >= 50 ? '+' : ''} نتيجة لـ "$_query"',
            style: TextStyle(fontSize: 13, color: c.muted)),
        const SizedBox(height: 8),
        for (final (ch, p) in hits)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _TapCard(title: ch.displayTitle, subtitle: ar(p), subtitleLines: 4, onTap: () => _open(book, ch)),
          ),
      ] else ...[
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final p in _parts)
            TogglePill(label: p, selected: _part == p, fillWhenOff: c.card, onTap: () => setState(() => _part = p)),
          TogglePill(
            label: 'المحفوظة (${ar(saved.length)})',
            selected: _part == _saved,
            fillWhenOff: c.card,
            onTap: () => setState(() => _part = _saved),
          ),
        ]),
        const SizedBox(height: 12),
        if (shown.isEmpty)
          DCard(
            child: Text('لسه مفيش أبواب محفوظة. افتحي أي باب ودوسي على علامة الحفظ.',
                textAlign: TextAlign.center, style: TextStyle(color: c.muted)),
          ),
        for (final ch in shown)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _TapCard(title: ch.displayTitle, onTap: () => _open(book, ch)),
          ),
      ],
    ];
  }
}

class _TapCard extends StatelessWidget {
  const _TapCard({required this.title, required this.onTap, this.subtitle, this.subtitleLines = 2, this.selected = false});
  final String title;
  final String? subtitle;
  final int subtitleLines;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = DawamColors.of(context);
    return Material(
      color: selected ? c.soft : c.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: selected ? c.accentInk : c.line, width: selected ? 1.5 : 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 10, 14),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, height: 1.6)),
                if (subtitle != null)
                  Text(subtitle!,
                      maxLines: subtitleLines,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 14, height: 1.8, color: c.muted)),
              ]),
            ),
            Icon(Icons.chevron_right_rounded, color: c.muted),
          ]),
        ),
      ),
    );
  }
}

/// One chapter, in the book's own words.
class FiqhChapterScreen extends StatelessWidget {
  const FiqhChapterScreen({super.key, required this.book, required this.chapter});
  final FiqhBook book;
  final FiqhChapter chapter;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final c = DawamColors.of(context);
    final key = book.keyOf(chapter);
    final saved = s.savedFiqh.contains(key);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: c.bg,
        surfaceTintColor: Colors.transparent,
        title: Text(book.title, style: displayStyle(20)),
        actions: [
          IconButton(
            tooltip: saved ? 'شيلي من المحفوظة' : 'احفظي الباب',
            onPressed: () => s.toggleSavedFiqh(key),
            icon: Icon(saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded, color: c.accentInk),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SelectionArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          children: [
            Text(chapter.displayTitle, style: displayStyle(24)),
            const SizedBox(height: 12),
            const FiqhNotice(),
            const SizedBox(height: 12),
            DCard(
              padding: const EdgeInsets.all(18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                for (final (i, p) in chapter.text.indexed)
                  Padding(
                    padding: EdgeInsets.only(top: i == 0 ? 0 : 14),
                    child: Text(ar(p), style: const TextStyle(fontSize: 18, height: 1.9)),
                  ),
              ]),
            ),
            const SizedBox(height: 10),
            Text('${book.title} · ${book.author} (ت ${ar(book.died)} هـ) · كتاب ${chapter.part}',
                style: TextStyle(fontSize: 13, color: c.muted, height: 1.6)),
            const SizedBox(height: 6),
            const FiqhCredit(),
          ],
        ),
      ),
    );
  }
}
