import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../utils/arabic.dart';

/// The four madhhabs, each with one classical book in assets/fiqh
/// (built by tool/build_fiqh.py).
enum Madhhab { hanafi, maliki, shafii, hanbali }

extension MadhhabInfo on Madhhab {
  String get label => switch (this) {
        Madhhab.hanafi => 'الحنفي',
        Madhhab.maliki => 'المالكي',
        Madhhab.shafii => 'الشافعي',
        Madhhab.hanbali => 'الحنبلي',
      };

  String get bookTitle => switch (this) {
        Madhhab.hanafi => 'مختصر القدوري',
        Madhhab.maliki => 'الرسالة',
        Madhhab.shafii => 'سفينة النجاة',
        Madhhab.hanbali => 'عمدة الفقه',
      };
}

class FiqhChapter {
  const FiqhChapter(this.id, this.part, this.title, this.text);
  final int id;

  /// 'الطهارة' | 'الصلاة' | 'الصيام'
  final String part;
  final String title;
  final List<String> text;

  /// Some books call the opening chapter just "مدخل" (introduction).
  String get displayTitle => title == 'مدخل' ? 'مدخل كتاب $part' : title;
}

class FiqhBook {
  const FiqhBook(this.madhhab, this.title, this.author, this.died, this.haydhId, this.chapters);
  final Madhhab madhhab;
  final String title;
  final String author;

  /// Year the author died (Hijri).
  final int died;
  final int haydhId;
  final List<FiqhChapter> chapters;

  FiqhChapter? chapter(int id) => chapters.where((c) => c.id == id).firstOrNull;

  /// The chapter that covers menstruation.
  FiqhChapter get haydh => chapter(haydhId)!;

  String keyOf(FiqhChapter c) => '${madhhab.name}:${c.id}';

  /// Paragraphs containing [query], ignoring tashkeel and letter forms.
  List<(FiqhChapter, String)> search(String query, {int limit = 50}) {
    final q = normalizeAr(query);
    if (q.length < 2) return const [];
    return [
      for (final c in chapters)
        for (final p in c.text)
          if (normalizeAr(p).contains(q)) (c, p),
    ].take(limit).toList();
  }

  factory FiqhBook.fromJson(Map<String, dynamic> j) => FiqhBook(
        Madhhab.values.byName(j['id'] as String),
        j['title'] as String,
        j['author'] as String,
        j['died'] as int,
        j['haydh'] as int,
        [
          for (final c in (j['chapters'] as List).cast<Map<String, dynamic>>())
            FiqhChapter(c['id'] as int, c['part'] as String, c['title'] as String, (c['text'] as List).cast<String>()),
        ],
      );
}

class FiqhLibrary {
  static final Map<Madhhab, Future<FiqhBook>> _books = {};

  /// Reads a book that ships inside the app (no internet needed).
  static Future<FiqhBook> load(Madhhab m) => _books[m] ??= () async {
        final data = await rootBundle.load('assets/fiqh/${m.name}.json');
        final text = utf8.decode(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes));
        return FiqhBook.fromJson(jsonDecode(text) as Map<String, dynamic>);
      }();
}
