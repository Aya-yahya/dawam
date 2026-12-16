import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/arabic.dart';

/// Free, open-source hadith data (public domain):
/// https://github.com/fawazahmed0/hadith-api, served by the jsDelivr CDN.
/// No key and no account are needed.
class HadithBook {
  const HadithBook(this.id, this.edition, this.name, this.count);
  final String id;
  final String edition;
  final String name;
  final int count;
}

const hadithBooks = [
  HadithBook('nawawi', 'ara-nawawi', 'الأربعون النووية', 42),
  HadithBook('qudsi', 'ara-qudsi', 'الأحاديث القدسية', 40),
  HadithBook('bukhari', 'ara-bukhari', 'صحيح البخاري', 7563),
  HadithBook('muslim', 'ara-muslim', 'صحيح مسلم', 7563),
];

HadithBook bookById(String id) => hadithBooks.firstWhere((b) => b.id == id, orElse: () => hadithBooks.first);

class HadithEntry {
  const HadithEntry(this.book, this.number, this.text);
  final HadithBook book;
  final int number;

  /// Empty when the source has no Arabic text for this number.
  final String text;

  String get key => '${book.id}:$number';
}

class HadithApi {
  HadithApi(this._prefs, {http.Client? client}) : _client = client ?? http.Client();

  static const _base = 'https://cdn.jsdelivr.net/gh/fawazahmed0/hadith-api@1/editions';
  final SharedPreferences _prefs;
  final http.Client _client;

  static final _br = RegExp(r'\s*<br\s*/?>\s*', caseSensitive: false);

  /// The source puts `<br>` before the narrator line; show a real line break.
  static String _clean(String? raw) => (raw ?? '').replaceAll(_br, '\n').trim();

  static String _cacheKey(String bookId, int n) => 'hadith:$bookId:$n';

  /// Text saved on the phone from an earlier load, if any.
  String? cached(String bookId, int n) {
    final saved = _prefs.getString(_cacheKey(bookId, n));
    return saved == null ? null : _clean(saved); // older versions saved the raw text
  }

  /// Loads one hadith, from the phone first, otherwise from the internet.
  /// Throws if it is not cached and the internet is unavailable.
  Future<HadithEntry> get(HadithBook book, int n) async {
    final hit = cached(book.id, n);
    if (hit != null) return HadithEntry(book, n, hit);
    final res = await _client
        .get(Uri.parse('$_base/${book.edition}/$n.min.json'))
        .timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) {
      throw HttpException('HTTP ${res.statusCode}');
    }
    final json = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final list = json['hadiths'] as List? ?? const [];
    final text = list.isEmpty ? '' : _clean((list.first as Map)['text'] as String?);
    if (text.isNotEmpty) await _prefs.setString(_cacheKey(book.id, n), text);
    return HadithEntry(book, n, text);
  }

  // Whole books are downloaded once per app session, only when searched.
  static final Map<String, List<(int, String, String)>> _books = {};

  /// Searches the whole book for [query] (tashkeel ignored). Up to [limit] results.
  Future<List<HadithEntry>> search(HadithBook book, String query, {int limit = 50}) async {
    final q = normalizeAr(query);
    if (q.length < 2) return const [];
    var all = _books[book.id];
    if (all == null) {
      final res = await _client
          .get(Uri.parse('$_base/${book.edition}.min.json'))
          .timeout(const Duration(seconds: 60));
      if (res.statusCode != 200) throw HttpException('HTTP ${res.statusCode}');
      final json = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
      all = [
        for (final h in (json['hadiths'] as List? ?? const []))
          if (((h as Map)['text'] as String? ?? '').trim().isNotEmpty)
            (
              (h['hadithnumber'] as num).toInt(),
              _clean(h['text'] as String),
              normalizeAr(_clean(h['text'] as String)),
            ),
      ];
      _books[book.id] = all;
    }
    final out = <HadithEntry>[];
    for (final h in all) {
      if (h.$3.contains(q)) {
        out.add(HadithEntry(book, h.$1, h.$2));
        if (out.length >= limit) break;
      }
    }
    return out;
  }
}

class HttpException implements Exception {
  HttpException(this.message);
  final String message;
  @override
  String toString() => message;
}
