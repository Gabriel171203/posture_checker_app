import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../services/stats_service.dart';
import '../services/export_service.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final StatsService _statsService = StatsService();
  final ExportService _exportService = ExportService();
  List<Map<String, dynamic>> _historyData = [];
  Map<int, double> _hourlyData = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final history = await _statsService.getWeeklyHistory();
    final hourly = await _statsService.getHourlyData();
    if (mounted) {
      setState(() {
        _historyData = history;
        _hourlyData = hourly;
        _isLoading = false;
      });
    }
  }

  Future<void> _handleExport() async {
    try {
      await _exportService.exportWeeklyCSV();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Export failed: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Your Progress"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download_outlined),
            onPressed: _handleExport,
            tooltip: "Export CSV Report",
          ),
        ],
      ),
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSummarySection(),
                  const SizedBox(height: 32),
                  const Text(
                    "Achievements",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 16),
                  _buildBadgesSection(),
                  const SizedBox(height: 40),
                  const Text(
                    "Weekly Activity",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 24),
                  _buildBarChart(),
                  const SizedBox(height: 40),
                  const Text(
                    "Today's Hourly Pulse",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 24),
                  _buildHourlyHeatmap(),
                  const SizedBox(height: 40),
                  const Text(
                    "Daily Logs",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 16),
                  _buildDailyList(),
                ],
              ),
            ),
    );
  }

  Widget _buildSummarySection() {
    double totalGoodMinutes = _historyData.fold(0.0, (sum, item) => sum + (item['good'] as double)) / 60;
    
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6366F1), Color(0xFF818CF8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6366F1).withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.history_toggle_off, color: Colors.white, size: 40),
          const SizedBox(width: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Weekly Good Posture", style: TextStyle(color: Colors.white70, fontSize: 14)),
              Text(
                "${totalGoodMinutes.toStringAsFixed(0)} Minutes",
                style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBadgesSection() {
    // Calculate badges
    int activeDays = _historyData.where((d) => (d['good'] as double) > 0).length;
    bool hasPerfectDay = _historyData.any((d) {
       double g = d['good'] as double;
       double b = d['bad'] as double;
       return (g + b) > 60 && (g / (g + b)) > 0.95;
    });

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildBadgeCard("First Link", "Started tracking", Icons.link, activeDays >= 1),
          _buildBadgeCard("3-Day Streak", "Consistent efforts", Icons.flash_on, activeDays >= 3),
          _buildBadgeCard("Posture Pro", "7 active days", Icons.verified, activeDays >= 7),
          _buildBadgeCard("Perfect Day", "95%+ good posture", Icons.star, hasPerfectDay),
        ],
      ),
    );
  }

  Widget _buildBadgeCard(String title, String desc, IconData icon, bool unlocked) {
    return Container(
      width: 140,
      margin: const EdgeInsets.only(right: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: unlocked ? const Color(0xFF1E293B) : Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: unlocked ? Colors.indigoAccent.withValues(alpha: 0.3) : Colors.transparent,
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: unlocked ? Colors.amberAccent : Colors.white24, size: 32),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: unlocked ? Colors.white : Colors.white24,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            desc,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white24, fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _buildBarChart() {
    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: _getMaxValue() * 1.2,
          barTouchData: BarTouchData(enabled: true),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  int index = value.toInt();
                  if (index >= 0 && index < _historyData.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        _historyData[index]['dayName'],
                        style: const TextStyle(color: Colors.white54, fontSize: 10),
                      ),
                    );
                  }
                  return const Text('');
                },
              ),
            ),
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barGroups: List.generate(_historyData.length, (i) {
            double total = (_historyData[i]['good'] as double) + (_historyData[i]['bad'] as double);
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: (_historyData[i]['good'] as double) / 60,
                  color: const Color(0xFF10B981),
                  width: 14,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                  backDrawRodData: BackgroundBarChartRodData(
                    show: true,
                    toY: total / 60,
                    color: Colors.white.withValues(alpha: 0.05),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  double _getMaxValue() {
    double max = 1.0;
    for (var item in _historyData) {
      double total = ((item['good'] as double) + (item['bad'] as double)) / 60;
      if (total > max) max = total;
    }
    return max;
  }

  Widget _buildHourlyHeatmap() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Column(
        children: [
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 8,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: 24,
            itemBuilder: (context, index) {
              double quality = _hourlyData[index] ?? -1.0;
              Color color = Colors.white.withValues(alpha: 0.05);
              
              if (quality >= 0) {
                if (quality > 80) {
                  color = Colors.green;
                } else if (quality > 50) {
                  color = Colors.orangeAccent;
                } else {
                  color = Colors.redAccent;
                }
              }

              return Container(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    "$index",
                    style: TextStyle(
                      color: quality >= 0 ? Colors.white : Colors.white24,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("00:00", style: TextStyle(color: Colors.white24, fontSize: 10)),
              Text("Hourly Quality", style: TextStyle(color: Colors.white54, fontSize: 12)),
              Text("23:00", style: TextStyle(color: Colors.white24, fontSize: 10)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDailyList() {
    return Column(
      children: _historyData.reversed.map((data) {
        double goodMin = (data['good'] as double) / 60;
        double badMin = (data['bad'] as double) / 60;
        double totalMin = goodMin + badMin;
        double percentage = totalMin > 0 ? (goodMin / totalMin) * 100 : 0.0;

        if (totalMin == 0) return const SizedBox.shrink();

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: (percentage > 80 ? Colors.green : Colors.orangeAccent).withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  data['dayName'][0],
                  style: TextStyle(
                    color: percentage > 80 ? Colors.green : Colors.orangeAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(data['date'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 2),
                    Text(
                      "${goodMin.toStringAsFixed(0)}m good • ${badMin.toStringAsFixed(0)}m bad",
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 12),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "${percentage.toStringAsFixed(0)}%",
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  Text(
                    "Quality",
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontSize: 10),
                  ),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
