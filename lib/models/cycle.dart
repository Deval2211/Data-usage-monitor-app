import 'package:hive/hive.dart';
import 'bucket.dart';

part 'cycle.g.dart';

@HiveType(typeId: 1)
class Cycle extends HiveObject {
  @HiveField(0)
  DateTime cycleStartDate;

  @HiveField(1)
  DateTime cycleEndDate;

  @HiveField(2)
  List<Bucket> buckets;

  Cycle({
    required this.cycleStartDate,
    required this.cycleEndDate,
    required this.buckets,
  });
}
