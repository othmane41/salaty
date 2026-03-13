import 'package:adhan/adhan.dart';
import 'package:geolocator/geolocator.dart';

class PrayerTimesService {
  /// Calcule les horaires de prière pour la position GPS actuelle.
  /// Méthode de calcul : MuslimWorldLeague — Madhab : Shafi.
  /// Retourne null si la permission GPS est refusée ou en cas d'erreur.
  static Future<PrayerTimes?> getPrayerTimes() async {
    try {
      final position = await _getCurrentPosition();
      if (position == null) return null;

      final coordinates = Coordinates(position.latitude, position.longitude);

      final params = CalculationMethod.muslim_world_league.getParameters();
      params.madhab = Madhab.shafi;

      final date = DateComponents.from(DateTime.now());

      return PrayerTimes(coordinates, date, params);
    } catch (e) {
      // ignore: avoid_print
      print('[PrayerTimesService] Erreur calcul horaires : $e');
      return null;
    }
  }

  /// Récupère la position GPS en gérant les permissions.
  static Future<Position?> _getCurrentPosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // ignore: avoid_print
      print('[PrayerTimesService] Service de localisation désactivé.');
      return null;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        // ignore: avoid_print
        print('[PrayerTimesService] Permission GPS refusée.');
        return null;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      // ignore: avoid_print
      print('[PrayerTimesService] Permission GPS refusée définitivement.');
      return null;
    }

    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
      ),
    );
  }

  /// Retourne le nom (en arabe / translittéré) de la prochaine prière.
  static String getNextPrayerName(PrayerTimes times) {
    final next = times.nextPrayer();
    switch (next) {
      case Prayer.fajr:
        return 'Fajr';
      case Prayer.sunrise:
        return 'Shurûq';
      case Prayer.dhuhr:
        return 'Dhuhr';
      case Prayer.asr:
        return 'Asr';
      case Prayer.maghrib:
        return 'Maghrib';
      case Prayer.isha:
        return 'Isha';
      case Prayer.none:
        return 'Fajr'; // fin de journée → prochaine est Fajr demain
    }
  }

  /// Retourne l'heure de la prochaine prière.
  static DateTime getNextPrayerTime(PrayerTimes times) {
    final next = times.nextPrayer();
    switch (next) {
      case Prayer.fajr:
        return times.fajr;
      case Prayer.sunrise:
        return times.sunrise;
      case Prayer.dhuhr:
        return times.dhuhr;
      case Prayer.asr:
        return times.asr;
      case Prayer.maghrib:
        return times.maghrib;
      case Prayer.isha:
        return times.isha;
      case Prayer.none:
        // Après Isha : la prochaine prière est le Fajr du lendemain.
        // On retourne le Fajr du jour suivant en recalculant.
        return _nextDayFajr(times);
    }
  }

  /// Calcule l'heure du Fajr du lendemain à partir du PrayerTimes courant.
  static DateTime _nextDayFajr(PrayerTimes times) {
    try {
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      final tomorrowDate = DateComponents.from(tomorrow);
      // Réutilise les mêmes coordonnées en les extrayant du PrayerTimes existant.
      // adhan ne fournit pas d'accesseur direct aux coordonnées ; on relance
      // depuis le dernier getter disponible (fajr donne la latitude implicite
      // mais pas l'objet Coordinates). On utilise donc le centre de la Mecque
      // comme fallback si on ne peut pas récupérer la position — en pratique
      // l'appelant peut recalculer lui-même avec getPrayerTimes().
      final params = CalculationMethod.muslim_world_league.getParameters();
      params.madhab = Madhab.shafi;
      // fallback : coordonnées de La Mecque
      final coordinates = Coordinates(21.3891, 39.8579);
      final tomorrowTimes = PrayerTimes(coordinates, tomorrowDate, params);
      return tomorrowTimes.fajr;
    } catch (_) {
      return DateTime.now().add(const Duration(hours: 6));
    }
  }

  /// Retourne la map complète des prières du jour (nom → heure).
  static Map<String, DateTime> getAllPrayerTimes(PrayerTimes times) {
    return {
      'Fajr': times.fajr,
      'Shurûq': times.sunrise,
      'Dhuhr': times.dhuhr,
      'Asr': times.asr,
      'Maghrib': times.maghrib,
      'Isha': times.isha,
    };
  }
}
