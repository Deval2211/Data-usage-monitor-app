import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/bucket.dart';
import '../models/cycle.dart';
import '../services/db_service.dart';

final dataProvider = NotifierProvider<DataNotifier, Cycle?>(DataNotifier.new);

class DataNotifier extends Notifier<Cycle?> {
  @override
  Cycle? build() {
    state = DBService.getCurrentCycle();
    _ensureCycle();
    return state;
  }

  void _ensureCycle() {
    if (state == null) {
      final today = DateTime.now();
      final start = DateTime(today.year, today.month, today.day);
      final buckets = List.generate(28, (i) {
        final date = start.subtract(Duration(days: 27 - i));
        return Bucket(
          cycleDay: i + 1,
          dateStart: date,
          rxBytes: 0,
          txBytes: 0,
          totalBytes: 0,
        );
      });
      state = Cycle(
        cycleStartDate: buckets.first.dateStart,
        cycleEndDate: buckets.last.dateStart,
        buckets: buckets,
      );
      DBService.saveCurrentCycle(state!);
    }
  }

  void updateBucket(int cycleDay, int rx, int tx) {
    if (state == null) return;
    final idx = cycleDay - 1;
    if (idx < 0 || idx >= state!.buckets.length) return;
    final b = state!.buckets[idx];
    b.rxBytes = rx;
    b.txBytes = tx;
    b.totalBytes = rx + tx;
    b.updatedAt = DateTime.now();
    DBService.saveCurrentCycle(state!);
    state = state; // trigger listeners
  }

  int totalCycleBytes() => state == null
      ? 0
      : state!.buckets.fold<int>(0, (s, b) => s + b.totalBytes);

  String _fmt(DateTime d) => '${d.day} ${_monthShort(d.month)}';

  String _monthShort(int m) {
    const names = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return names[m - 1];
  }

  String cycleRangeLabel() {
    if (state == null) return '';
    return 'Cycle: ${_fmt(state!.cycleStartDate)} – ${_fmt(state!.cycleEndDate)}';
  }
}
