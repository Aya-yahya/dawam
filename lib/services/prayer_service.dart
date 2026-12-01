import 'dart:ui' show Locale;

import 'package:adhan/adhan.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

/// Today's prayer times (local time).
class PrayerSchedule {
  const PrayerSchedule({
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
  });

  final DateTime fajr, sunrise, dhuhr, asr, maghrib, isha;

  /// (prayer id or 'sunrise', Arabic name, time) in order.
  List<(String, String, DateTime)> get entries => [
        ('fajr', 'الفجر', fajr),
        ('sunrise', 'الشروق', sunrise),
        ('dhuhr', 'الظهر', dhuhr),
        ('asr', 'العصر', asr),
        ('maghrib', 'المغرب', maghrib),
        ('isha', 'العشاء', isha),
      ];

  DateTime timeOf(String prayerId) =>
      entries.firstWhere((e) => e.$1 == prayerId, orElse: () => entries.first).$3;
}

class Place {
  const Place(this.lat, this.lng, this.label);
  final double lat;
  final double lng;
  final String label;

  /// Used until the phone gives a location (or if the user refuses).
  static const kuwait = Place(29.3759, 47.9774, 'الكويت');
}

/// Calculation methods offered in settings. Kuwait is the default.
enum PrayerMethod { kuwait, egyptian, ummAlQura, muslimWorldLeague }

extension PrayerMethodInfo on PrayerMethod {
  String get label => switch (this) {
        PrayerMethod.kuwait => 'الكويت',
        PrayerMethod.egyptian => 'مصر',
        PrayerMethod.ummAlQura => 'أم القرى',
        PrayerMethod.muslimWorldLeague => 'رابطة العالم الإسلامي',
      };

  CalculationMethod get _calc => switch (this) {
        PrayerMethod.kuwait => CalculationMethod.kuwait,
        PrayerMethod.egyptian => CalculationMethod.egyptian,
        PrayerMethod.ummAlQura => CalculationMethod.umm_al_qura,
        PrayerMethod.muslimWorldLeague => CalculationMethod.muslim_world_league,
      };
}

class PrayerService {
  /// Times for [day] at [place] with the chosen method, Shafi Asr.
  static PrayerSchedule compute(Place place, DateTime day, PrayerMethod method) {
    final params = method._calc.getParameters()..madhab = Madhab.shafi;
    final pt = PrayerTimes(
      Coordinates(place.lat, place.lng),
      DateComponents.from(day),
      params,
    );
    return PrayerSchedule(
      fajr: pt.fajr.toLocal(),
      sunrise: pt.sunrise.toLocal(),
      dhuhr: pt.dhuhr.toLocal(),
      asr: pt.asr.toLocal(),
      maghrib: pt.maghrib.toLocal(),
      isha: pt.isha.toLocal(),
    );
  }

  /// Asks for location permission once and returns the phone's place,
  /// or null if location is off or refused.
  static Future<Place?> locate() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
        return null;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 12),
        ),
      );
      var label = 'موقعك';
      try {
        final marks = await Geocoding(locale: const Locale('ar')).placemarkFromCoordinates(pos.latitude, pos.longitude);
        if (marks.isNotEmpty) {
          final m = marks.first;
          label = (m.locality?.isNotEmpty ?? false)
              ? m.locality!
              : (m.administrativeArea?.isNotEmpty ?? false)
                  ? m.administrativeArea!
                  : label;
        }
      } catch (_) {
        // City name is only a label; times still work without it.
      }
      return Place(pos.latitude, pos.longitude, label);
    } catch (_) {
      return null;
    }
  }
}
