import 'package:dawam/screens/fiqh_screen.dart';
import 'package:dawam/services/fiqh_library.dart';
import 'package:dawam/state/app_state.dart';
import 'package:dawam/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final m in Madhhab.values) {
    test('${m.name}: complete, clean text', () async {
      final book = await FiqhLibrary.load(m);
      expect(book.madhhab, m);
      expect(book.title, m.bookTitle);
      expect({for (final c in book.chapters) c.part}, {'الطهارة', 'الصلاة', 'الصيام'});
      expect({for (final c in book.chapters) c.id}.length, book.chapters.length);
      expect(book.haydh.text.join(), contains('الحيض'));
      for (final c in book.chapters) {
        expect(c.text, isNotEmpty, reason: c.title);
        // No page markers, Latin letters or footnote signs left from the source.
        expect(c.text.join(), isNot(matches(RegExp('[A-Za-z@#~%|]'))), reason: c.title);
      }
    });
  }

  test('search ignores letter forms and finds the right chapter', () async {
    final book = await FiqhLibrary.load(Madhhab.hanafi);
    final hits = book.search('اقل الحيض');
    expect(hits.first.$1.title, 'باب الحيض');
    expect(book.search('ا'), isEmpty);
  });

  test('madhhab and saved chapters survive a restart', () async {
    final a = AppState();
    await a.load();
    expect(a.madhhab, isNull);
    a.setMadhhab(Madhhab.maliki);
    a.toggleSavedFiqh('maliki:4');
    final b = AppState();
    await b.load();
    expect(b.madhhab, Madhhab.maliki);
    expect(b.savedFiqh, {'maliki:4'});
  });

  testWidgets('pick a madhhab, open a chapter, save it', (tester) async {
    late AppState s;
    await tester.runAsync(() async {
      s = AppState();
      await s.load();
      await FiqhLibrary.load(Madhhab.shafii);
    });
    tester.view.physicalSize = const Size(1080, 3200);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(AppScope(
      state: s,
      child: MaterialApp(
        theme: buildTheme(AppPalette.sky),
        builder: (_, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
        home: const Scaffold(body: FiqhScreen()),
      ),
    ));
    expect(find.byType(FiqhNotice), findsOneWidget);
    expect(find.textContaining('CC BY-NC-SA 4.0'), findsOneWidget);
    await tester.tap(find.text('المذهب الشافعي'));
    await tester.pump();
    // The book loads in real time, outside the test's fake clock.
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    expect(s.madhhab, Madhhab.shafii);

    await tester.tap(find.text('التيمم'));
    await tester.pumpAndSettle();
    expect(find.textContaining('أسباب التيمم ثلاثة'), findsOneWidget);
    expect(find.byType(FiqhNotice), findsOneWidget);
    await tester.tap(find.byTooltip('احفظي الباب'));
    await tester.pumpAndSettle();
    expect(s.savedFiqh, {'shafii:6'});
  });
}
