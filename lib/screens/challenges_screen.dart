import 'package:flutter/material.dart';
import '../services/challenge_service.dart';

class ChallengesScreen extends StatefulWidget {
  const ChallengesScreen({super.key});

  @override
  State<ChallengesScreen> createState() => _ChallengesScreenState();
}

class _ChallengesScreenState extends State<ChallengesScreen> {
  final ChallengeService _challengeService = ChallengeService();
  double _progress = 0;
  List<bool> _dayStatus = List.generate(30, (_) => false);
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await _challengeService.resetDayIfNew();
    final progress = await _challengeService.getChallengeProgress();
    List<bool> status = [];
    for (int i = 1; i <= 30; i++) {
      status.add(await _challengeService.isDayCompleted(i));
    }

    if (mounted) {
      setState(() {
        _progress = progress;
        _dayStatus = status;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("30-Day Challenge"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator())
          : Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Progress",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 12),
            _buildProgressBar(),
            const SizedBox(height: 32),
            const Text(
              "Daily Tasks",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemCount: 30,
                itemBuilder: (context, index) {
                  bool isCompleted = _dayStatus[index];
                  bool isLocked = false; // We can add lock logic based on current day
                  return _buildDayCard(index + 1, isCompleted, isLocked);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressBar() {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: _progress,
            minHeight: 12,
            backgroundColor: Colors.white10,
            color: const Color(0xFF10B981),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("Day ${_dayStatus.where((s) => s).length} of 30", style: const TextStyle(color: Colors.white54, fontSize: 12)),
            Text("${(_progress * 100).toStringAsFixed(0)}% Complete", style: const TextStyle(color: Color(0xFF10B981), fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }

  Widget _buildDayCard(int day, bool isCompleted, bool isLocked) {
    Color cardColor = const Color(0xFF1E293B);
    Color contentColor = Colors.white24;
    
    if (isCompleted) {
      cardColor = const Color(0xFF10B981).withValues(alpha: 0.2);
      contentColor = const Color(0xFF10B981);
    } else if (!isLocked) {
      cardColor = Colors.indigoAccent.withValues(alpha: 0.1);
      contentColor = Colors.indigoAccent;
    }

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: contentColor.withValues(alpha: 0.3)),
      ),
      child: Center(
        child: isCompleted 
          ? Icon(Icons.check_circle, color: contentColor, size: 16)
          : Text("$day", style: TextStyle(color: contentColor, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
