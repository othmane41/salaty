import 'package:hive_flutter/hive_flutter.dart';

part 'rakaat_session.g.dart';

@HiveType(typeId: 0)
class RakaatSession extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String prayerName;

  @HiveField(2)
  final int rakaatCount;

  @HiveField(3)
  final DateTime startTime;

  @HiveField(4)
  final DateTime? endTime;

  RakaatSession({
    required this.id,
    required this.prayerName,
    required this.rakaatCount,
    required this.startTime,
    this.endTime,
  });

  Duration? get duration {
    if (endTime == null) return null;
    return endTime!.difference(startTime);
  }

  RakaatSession copyWith({
    String? id,
    String? prayerName,
    int? rakaatCount,
    DateTime? startTime,
    DateTime? endTime,
  }) {
    return RakaatSession(
      id: id ?? this.id,
      prayerName: prayerName ?? this.prayerName,
      rakaatCount: rakaatCount ?? this.rakaatCount,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
    );
  }
}
