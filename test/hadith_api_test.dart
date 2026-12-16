import 'dart:convert';

import 'package:dawam/services/hadith_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

http.Response _json(String body, [int status = 200]) => http.Response.bytes(utf8.encode(body), status);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('loads a hadith once, then serves it from the phone', () async {
    var calls = 0;
    final client = MockClient((req) async {
      calls++;
      expect(req.url.path, endsWith('/editions/ara-nawawi/1.min.json'));
      return _json('{"hadiths":[{"hadithnumber":1,"text":" إنما الأعمال بالنيات "}]}');
    });
    final api = HadithApi(await SharedPreferences.getInstance(), client: client);
    final first = await api.get(hadithBooks.first, 1);
    final again = await api.get(hadithBooks.first, 1);
    expect(first.text, 'إنما الأعمال بالنيات');
    expect(again.text, first.text);
    expect(calls, 1);
  });

  test('a missing text comes back empty instead of failing', () async {
    final client = MockClient((_) async => _json('{"hadiths":[{"hadithnumber":8,"text":""}]}'));
    final api = HadithApi(await SharedPreferences.getInstance(), client: client);
    final e = await api.get(hadithBooks[3], 8);
    expect(e.text, isEmpty);
  });

  test('search ignores tashkeel and alef forms', () async {
    final client = MockClient((req) async {
      expect(req.url.path, endsWith('/editions/ara-qudsi.min.json'));
      return _json('{"hadiths":['
          '{"hadithnumber":1,"text":"إِنَّمَا الْأَعْمَالُ بِالنِّيَّاتِ"},'
          '{"hadithnumber":2,"text":"الصَّبْرُ ضِيَاءٌ"},'
          '{"hadithnumber":3,"text":""}]}');
    });
    final api = HadithApi(await SharedPreferences.getInstance(), client: client);
    final hits = await api.search(hadithBooks[1], 'الاعمال');
    expect(hits.map((e) => e.number), [1]);
    expect(await api.search(hadithBooks[1], 'ا'), isEmpty); // too short
  });

  test('<br> from the source becomes a line break', () async {
    final client = MockClient((req) async => _json(
        '{"hadiths":[{"hadithnumber":3,"text":"مُؤْمِنٌ بِالْكَوْكَبِ .<br>رواه البخاري"}]}'));
    final api = HadithApi(await SharedPreferences.getInstance(), client: client);
    const clean = 'مُؤْمِنٌ بِالْكَوْكَبِ .\nرواه البخاري';
    expect((await api.get(hadithBooks.first, 3)).text, clean);
    expect((await api.search(hadithBooks.first, 'الكوكب . رواه')).single.text, clean);
  });

  test('<br> in text saved by an older version is cleaned too', () async {
    SharedPreferences.setMockInitialValues({'hadith:nawawi:14': 'للجماعة .<br>رواه البخاري'});
    final client = MockClient((_) async => fail('should not use the internet'));
    final api = HadithApi(await SharedPreferences.getInstance(), client: client);
    expect((await api.get(hadithBooks.first, 14)).text, 'للجماعة .\nرواه البخاري');
  });

  test('a server error throws so the screen can say so', () async {
    final client = MockClient((_) async => _json('nope', 503));
    final api = HadithApi(await SharedPreferences.getInstance(), client: client);
    expect(() => api.get(hadithBooks.first, 2), throwsA(isA<HttpException>()));
  });
}
