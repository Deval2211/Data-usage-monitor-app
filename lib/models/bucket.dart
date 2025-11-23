import 'package:hive/hive.dart';

part 'bucket.g.dart';

@HiveType(typeId: 0)
class Bucket extends HiveObject {
  @HiveField(0)
  int cycleDay;

  @HiveField(1)
  DateTime dateStart;

  @HiveField(2)
  int rxBytes;

  @HiveField(3)
  int txBytes;

  @HiveField(4)
  int totalBytes;

  @HiveField(5)
  int? peakHourBytes;

  @HiveField(6)
  DateTime updatedAt;

  Bucket({
    required this.cycleDay,
    required this.dateStart,
    required this.rxBytes,
    required this.txBytes,
    required this.totalBytes,
    this.peakHourBytes,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();
}
