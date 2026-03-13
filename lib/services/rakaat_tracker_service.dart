import 'dart:async';
import 'dart:math';

import 'package:sensors_plus/sensors_plus.dart';
import 'package:vibration/vibration.dart';

/// États de la séquence d'un Rakaat.
enum _PrayerPosition {
  standing, // debout
  ruku, // inclinaison ~45°
  standingAfterRuku, // retour debout après ruku
  sujood, // prosternation ~90°
  sitting, // assis entre deux sujood / après sujood
}

class RakaatTrackerService {
  // ── État courant ──────────────────────────────────────────────────────────
  int rakaatCount = 0;
  _PrayerPosition _currentPosition = _PrayerPosition.standing;

  StreamSubscription<AccelerometerEvent>? _subscription;
  Function(int)? _onRakaatUpdate;

  // ── Seuils de détection ───────────────────────────────────────────────────
  /// Axe Y > seuil → ruku (téléphone s'incline vers l'avant).
  static const double _rukuThreshold = 0.5;

  /// |axe Z| < seuil → sujood (téléphone quasi horizontal, face vers le bas).
  static const double _sujoodZThreshold = 3.0;

  /// |axe Z| > seuil → position verticale (debout / assis).
  static const double _standingZThreshold = 7.0;

  /// Accélération totale > seuil → shake détecté.
  static const double _shakeThreshold = 25.0;

  /// Durée minimale dans une position avant de valider la transition (ms).
  static const int _debounceDurationMs = 400;

  DateTime _lastTransitionTime = DateTime.now();

  // ── API publique ──────────────────────────────────────────────────────────

  /// Démarre le suivi des rakaats.
  /// [onRakaatUpdate] est appelé à chaque fois qu'un rakaat complet est détecté.
  void startTracking(Function(int) onRakaatUpdate) {
    _onRakaatUpdate = onRakaatUpdate;
    rakaatCount = 0;
    _currentPosition = _PrayerPosition.standing;
    _lastTransitionTime = DateTime.now();

    _subscription = accelerometerEventStream(
      samplingPeriod: SensorInterval.normalInterval,
    ).listen(_handleAccelerometer);
  }

  /// Arrête le suivi et libère les ressources.
  void stopTracking() {
    _subscription?.cancel();
    _subscription = null;
    _onRakaatUpdate = null;
  }

  /// Remet le compteur à zéro sans arrêter le suivi.
  void resetCount() {
    rakaatCount = 0;
    _currentPosition = _PrayerPosition.standing;
  }

  // ── Détection shake ───────────────────────────────────────────────────────

  /// Retourne true si l'événement correspond à un shake (secousse forte).
  bool detectShake(AccelerometerEvent event) {
    final total = sqrt(
      event.x * event.x + event.y * event.y + event.z * event.z,
    );
    return total > _shakeThreshold;
  }

  // ── Feedback haptique ─────────────────────────────────────────────────────

  /// Vibre [rakaatCount] fois pour indiquer le nombre de rakaats effectués.
  Future<void> vibrateRakaatCount() async {
    final hasVibrator = (await Vibration.hasVibrator()) == true;
    if (!hasVibrator) return;

    for (int i = 0; i < rakaatCount; i++) {
      await Vibration.vibrate(duration: 200);
      if (i < rakaatCount - 1) {
        await Future.delayed(const Duration(milliseconds: 300));
      }
    }
  }

  /// Vibre une fois brièvement pour confirmer une transition de position.
  Future<void> _vibrateShort() async {
    final hasVibrator = (await Vibration.hasVibrator()) == true;
    if (hasVibrator) {
      await Vibration.vibrate(duration: 80);
    }
  }

  // ── Traitement des capteurs ───────────────────────────────────────────────

  void _handleAccelerometer(AccelerometerEvent event) {
    // Détection shake en priorité.
    if (detectShake(event)) {
      _vibrateShort();
      return;
    }

    // Anti-rebond : ignorer les transitions trop rapides.
    final now = DateTime.now();
    if (now.difference(_lastTransitionTime).inMilliseconds < _debounceDurationMs) {
      return;
    }

    // Axe Z : valeur proche de ±9.8 = téléphone vertical (debout/assis).
    // Axe Z proche de 0 = téléphone horizontal (sujood).
    // Axe Y positif important = téléphone incliné vers l'avant (ruku).
    final absZ = event.z.abs();
    final y = event.y;

    _PrayerPosition? newPosition;

    if (absZ < _sujoodZThreshold && _currentPosition == _PrayerPosition.standingAfterRuku) {
      // Z faible + on était debout après ruku → sujood
      newPosition = _PrayerPosition.sujood;
    } else if (absZ >= _standingZThreshold && _currentPosition == _PrayerPosition.sujood) {
      // Retour vertical après sujood → assis
      newPosition = _PrayerPosition.sitting;
    } else if (absZ >= _standingZThreshold && _currentPosition == _PrayerPosition.sitting) {
      // Retour vertical après assis → debout = fin d'un rakaat complet
      newPosition = _PrayerPosition.standing;
      _onRakaatCompleted();
    } else if (y > _rukuThreshold && _currentPosition == _PrayerPosition.standing) {
      // Inclinaison avant depuis position debout → ruku
      newPosition = _PrayerPosition.ruku;
    } else if (absZ >= _standingZThreshold && _currentPosition == _PrayerPosition.ruku) {
      // Retour vertical après ruku → debout entre ruku et sujood
      newPosition = _PrayerPosition.standingAfterRuku;
    }

    if (newPosition != null && newPosition != _currentPosition) {
      _currentPosition = newPosition;
      _lastTransitionTime = now;
    }
  }

  void _onRakaatCompleted() {
    rakaatCount++;
    _vibrateShort();
    _onRakaatUpdate?.call(rakaatCount);
  }
}
