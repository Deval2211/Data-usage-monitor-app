import 'dart:math';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

enum IntervalType { hourly, thirtyMin, custom }

class HourlyData {
  final DateTime timestamp;
  final int rxBytes;
  final int txBytes;
  final int totalBytes;

  HourlyData({
    required this.timestamp,
    required this.rxBytes,
    required this.txBytes,
    required this.totalBytes,
  });
}

class TodayUsageProvider extends ChangeNotifier {
  List<HourlyData> _hourlyData = [];
  List<HourlyData> get hourlyData => _hourlyData;

  int _dailyLimit = 1000000000; // 1GB in bytes, example
  int get dailyLimit => _dailyLimit;

  DateTime _lastUpdate = DateTime.now();

  void loadData() {
    // Simulate loading from DB
    DateTime now = DateTime.now();
    _hourlyData = List.generate(24, (i) {
      DateTime time = DateTime(now.year, now.month, now.day, i);
      int rx = Random().nextInt(10000000);
      int tx = Random().nextInt(10000000);
      return HourlyData(
        timestamp: time,
        rxBytes: rx,
        txBytes: tx,
        totalBytes: rx + tx,
      );
    });
    _lastUpdate = now;
    notifyListeners();
  }

  void updateData(HourlyData newData) {
    // Check if new day
    if (newData.timestamp.day != _lastUpdate.day) {
      _hourlyData.clear();
    }
    // Add or update
    int index = _hourlyData.indexWhere(
      (d) => d.timestamp.hour == newData.timestamp.hour,
    );
    if (index != -1) {
      _hourlyData[index] = newData;
    } else {
      _hourlyData.add(newData);
      _hourlyData.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    }
    _lastUpdate = newData.timestamp;
    notifyListeners();
  }

  void setDailyLimit(int limit) {
    _dailyLimit = limit;
    notifyListeners();
  }
}

class TodayUsageGraph extends StatefulWidget {
  const TodayUsageGraph({super.key});

  @override
  TodayUsageGraphState createState() => TodayUsageGraphState();
}

class TodayUsageGraphState extends State<TodayUsageGraph>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  IntervalType _intervalType = IntervalType.hourly;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(seconds: 1),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TodayUsageProvider>(
      builder: (context, provider, child) {
        List<HourlyData> data = provider.hourlyData;
        if (data.isEmpty) {
          return Center(child: Text('No data available'));
        }

        List<FlSpot> spots = _getSpots(data, _intervalType);
        double maxY = spots.isNotEmpty ? spots.map((s) => s.y).reduce(max) : 0;
        double limitY = provider.dailyLimit.toDouble();
        int currentHour = DateTime.now().hour;

        return Column(
          children: [
            // Interval selector
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _intervalButton(IntervalType.hourly),
                _intervalButton(IntervalType.thirtyMin),
                _intervalButton(IntervalType.custom),
              ],
            ),
            Expanded(
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(show: false),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: _intervalType == IntervalType.hourly ? 4 : 8,
                        getTitlesWidget: (value, meta) {
                          int hour = value.toInt();
                          if (_intervalType == IntervalType.thirtyMin) {
                            int h = hour ~/ 2;
                            int m = (hour % 2) * 30;
                            return Text(
                              '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}',
                            );
                          }
                          return Text('${hour.toString().padLeft(2, '0')}:00');
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  minX: 0,
                  maxX: _intervalType == IntervalType.hourly ? 23 : 47,
                  minY: 0,
                  maxY: max(maxY * 1.1, limitY * 1.1),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.blueAccent
                          : Theme.of(context).primaryColor,
                      barWidth: 3,
                      belowBarData: BarAreaData(
                        show: true,
                        color:
                            (Theme.of(context).brightness == Brightness.dark
                                    ? Colors.blueAccent
                                    : Theme.of(context).primaryColor)
                                .withValues(alpha: 0.1),
                      ),
                      dotData: FlDotData(show: false),
                    ),
                  ],
                  extraLinesData: ExtraLinesData(
                    horizontalLines: [
                      HorizontalLine(
                        y: limitY,
                        color: Colors.red,
                        strokeWidth: 2,
                        dashArray: [5, 5],
                        label: HorizontalLineLabel(
                          show: true,
                          alignment: Alignment.topRight,
                          labelResolver: (line) =>
                              'Limit: ${(limitY / 1000000).toStringAsFixed(1)} MB',
                          style: TextStyle(color: Colors.red, fontSize: 12),
                        ),
                      ),
                    ],
                    verticalLines: [
                      VerticalLine(
                        x: _intervalType == IntervalType.hourly
                            ? currentHour.toDouble()
                            : currentHour * 2.0,
                        color: Colors.green,
                        strokeWidth: 2,
                        label: VerticalLineLabel(
                          show: true,
                          alignment: Alignment.topCenter,
                          labelResolver: (line) => 'Now',
                          style: TextStyle(color: Colors.green, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  lineTouchData: LineTouchData(
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipItems: (touchedSpots) {
                        return touchedSpots.map((spot) {
                          double bytes = spot.y;
                          String unit = 'B';
                          if (bytes > 1000000) {
                            bytes /= 1000000;
                            unit = 'MB';
                          } else if (bytes > 1000) {
                            bytes /= 1000;
                            unit = 'KB';
                          }
                          return LineTooltipItem(
                            '${bytes.toStringAsFixed(1)} $unit',
                            TextStyle(color: Colors.white),
                          );
                        }).toList();
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _intervalButton(IntervalType type) {
    bool isSelected = _intervalType == type;
    return ElevatedButton(
      onPressed: () => setState(() => _intervalType = type),
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected ? Theme.of(context).primaryColor : null,
        foregroundColor: isSelected ? Colors.white : null,
      ),
      child: Text(type.toString().split('.').last),
    );
  }

  List<FlSpot> _getSpots(List<HourlyData> data, IntervalType type) {
    switch (type) {
      case IntervalType.hourly:
        return data
            .map(
              (d) =>
                  FlSpot(d.timestamp.hour.toDouble(), d.totalBytes.toDouble()),
            )
            .toList();
      case IntervalType.thirtyMin:
        // Aggregate to 30 min intervals
        List<FlSpot> spots = [];
        for (int i = 0; i < 48; i++) {
          double hour = i / 2.0;
          int h = i ~/ 2;
          int m = (i % 2) * 30;
          HourlyData? d = data
              .where(
                (d) =>
                    d.timestamp.hour == h &&
                    d.timestamp.minute >= m &&
                    d.timestamp.minute < m + 30,
              )
              .firstOrNull;
          double value = d?.totalBytes.toDouble() ?? 0;
          spots.add(FlSpot(hour, value));
        }
        return spots;
      case IntervalType.custom:
        // For custom, assume hourly for now
        return data
            .map(
              (d) =>
                  FlSpot(d.timestamp.hour.toDouble(), d.totalBytes.toDouble()),
            )
            .toList();
    }
  }
}
