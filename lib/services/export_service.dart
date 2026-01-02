import 'dart:io';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'stats_service.dart';

class ExportService {
  final StatsService _statsService = StatsService();

  Future<void> exportWeeklyCSV() async {
    final history = await _statsService.getWeeklyHistory();
    
    List<List<dynamic>> rows = [];
    // Header
    rows.add(["Date", "Day", "Good Posture (seconds)", "Bad Posture (seconds)", "Quality (%)"]);

    for (var day in history) {
      double good = day['good'] ?? 0;
      double bad = day['bad'] ?? 0;
      double total = good + bad;
      double quality = total > 0 ? (good / total) * 100 : 0;

      rows.add([
        day['date'],
        day['dayName'],
        good.toInt(),
        bad.toInt(),
        quality.toStringAsFixed(1),
      ]);
    }

    String csvData = const ListToCsvConverter().convert(rows);
    
    final directory = await getTemporaryDirectory();
    final path = "${directory.path}/posture_report_${DateTime.now().millisecondsSinceEpoch}.csv";
    final file = File(path);
    
    await file.writeAsString(csvData);
    
    final result = await Share.shareXFiles(
      [XFile(path)],
      text: 'My PostureCare Weekly Report',
      subject: 'PostureCare Statistics',
    );

    if (result.status == ShareResultStatus.success) {
      // Optional: Cleanup file after sharing if needed, 
      // but temp directory handles this typically.
    }
  }
}
