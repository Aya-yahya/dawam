import 'package:dawam/data/day_record.dart';
import 'package:dawam/data/points.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a normal day can earn 238 points at the goals', () {
    final empty = DayRecord(dateKey: '2026-12-01');
    expect(scoreFor(empty, ramadan: false).max, 238);
    expect(scoreFor(empty, ramadan: false).points, 0);
  });

  test('an excused day keeps adhan, adhkar and Quran only (113)', () {
    final r = DayRecord(dateKey: '2026-12-01', excused: true, done: {'fajr', 'sabah'});
    final s = scoreFor(r, ramadan: false);
    expect(s.max, 113);
    expect(s.points, Pts.dhikr); // the fard tick does not count while excused
  });

  test('reading and qiyam use first + extra points', () {
    expect(readingPts(0), 0);
    expect(readingPts(1), 10);
    expect(readingPts(20), 48);
    expect(qiyamPts(8), 25);
    expect(qiyamPts(7), 20); // only full pairs of rakaat count
  });

  test('voluntary fast is a bonus outside Ramadan only', () {
    final r = DayRecord(dateKey: '2026-12-01', done: {'fast'});
    expect(scoreFor(r, ramadan: false).points, Pts.fast);
    expect(scoreFor(r, ramadan: true).points, 0);
  });

  test('day record survives a save and load', () {
    final r = DayRecord(dateKey: '2026-12-01', done: {'fajr'}, readingPages: 7)
      ..evalFor('fajr').khushoo = 'high';
    final back = DayRecord.fromJson(r.toJson());
    expect(back.done, {'fajr'});
    expect(back.readingPages, 7);
    expect(back.evalFor('fajr').khushoo, 'high');
  });
}
