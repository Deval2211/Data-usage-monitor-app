import 'package:flutter_test/flutter_test.dart';
import 'package:data_usage_monitor/models/bucket.dart';

void main() {
  test('Bucket model stores data correctly', () {
    final bucket = Bucket(
      cycleDay: 1,
      dateStart: DateTime.now(),
      rxBytes: 100,
      txBytes: 50,
      totalBytes: 150,
    );
    expect(bucket.totalBytes, 150);
    expect(bucket.rxBytes, 100);
    expect(bucket.txBytes, 50);
  });
}
