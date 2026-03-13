class PrayerTime {
  final String name;
  final DateTime time;

  const PrayerTime({
    required this.name,
    required this.time,
  });
}

class PrayerTimesModel {
  final DateTime date;
  final PrayerTime fajr;
  final PrayerTime dhuhr;
  final PrayerTime asr;
  final PrayerTime maghrib;
  final PrayerTime isha;

  const PrayerTimesModel({
    required this.date,
    required this.fajr,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
  });

  List<PrayerTime> get all => [fajr, dhuhr, asr, maghrib, isha];

  /// Returns the next prayer after [now], or null if all have passed.
  PrayerTime? nextPrayer({DateTime? now}) {
    final reference = now ?? DateTime.now();
    for (final prayer in all) {
      if (prayer.time.isAfter(reference)) {
        return prayer;
      }
    }
    return null;
  }
}
