import 'package:flutter/material.dart';
import 'detector_screen.dart';
import 'settings_screen.dart';
import 'history_screen.dart';
import 'stretch_library_screen.dart';
import 'pomodoro_screen.dart';
import 'challenges_screen.dart';
import '../services/stats_service.dart';
import '../services/gamification_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final StatsService _statsService = StatsService();
  final GamificationService _gamificationService = GamificationService();
  
  double _goalPercentage = 0;
  double _goodHours = 0;
  int _level = 1;
  double _levelProgress = 0;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final stats = await _statsService.getDailyStats();
    final level = await _gamificationService.getLevel();
    final progress = await _gamificationService.getLevelProgress();
    
    if (mounted) {
      setState(() {
        _goalPercentage = stats['percentage']!;
        _goodHours = stats['hours']!;
        _level = level;
        _levelProgress = progress;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: RefreshIndicator(
            onRefresh: _loadStats,
            color: const Color(0xFF6366F1),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 40),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Hello,",
                            style: TextStyle(
                                fontSize: 18, color: Colors.white.withValues(alpha: 0.7)),
                          ),
                          const Text(
                            "Stay Healthy!",
                            style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.white),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.settings_outlined, color: Colors.white70, size: 28),
                        onPressed: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const SettingsScreen()),
                          );
                          _loadStats();
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                  _buildLevelCard(),
                  const SizedBox(height: 30),
                  _buildModernCard(
                    context,
                    title: "Live Monitoring",
                    subtitle: "Check your current posture",
                    icon: Icons.camera_alt_outlined,
                    color: const Color(0xFF6366F1),
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const DetectorScreen()),
                      );
                      _loadStats();
                    },
                  ),
                  const SizedBox(height: 20),
                  _buildModernCard(
                    context,
                    title: "Focus Mode",
                    subtitle: "25-min Pomodoro + Posture",
                    icon: Icons.timer_rounded,
                    color: Colors.indigoAccent,
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const PomodoroScreen()),
                      );
                      _loadStats();
                    },
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _buildSmallCard(
                          title: "Daily Goal",
                          value: "${_goalPercentage.toStringAsFixed(0)}%",
                          icon: Icons.track_changes,
                          color: const Color(0xFF10B981),
                          onTap: () {}, 
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: _buildSmallCard(
                          title: "Good Time",
                          value: _goodHours < 0.1 
                              ? "${(_goodHours * 60).toStringAsFixed(0)}m" 
                              : "${_goodHours.toStringAsFixed(1)}h",
                          icon: Icons.timer_outlined,
                          color: Colors.orangeAccent,
                          onTap: () async {
                             await Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => const HistoryScreen()),
                              );
                              _loadStats();
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _buildFeatureCard(
                    context,
                    title: "Posture Challenge",
                    subtitle: "Join the 30-Day program",
                    icon: Icons.emoji_events_outlined,
                    color: Colors.amberAccent,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ChallengesScreen()),
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  _buildStretchLibraryCard(context),
                  const SizedBox(height: 40),
                  const Text(
                    "Quick Tips",
                    style: TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 20),
                  _buildTipItem("Keep your screen at eye level."),
                  _buildTipItem("Take a 5-min walk every hour."),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLevelCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.indigoAccent.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.indigoAccent.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.stars, color: Colors.indigoAccent, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    "Level $_level",
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                ],
              ),
              const Text(
                "Keep going!",
                style: TextStyle(color: Colors.white54, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: _levelProgress,
              minHeight: 10,
              backgroundColor: Colors.white10,
              color: Colors.indigoAccent,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                "${(_levelProgress * 100).toStringAsFixed(0)}% to next level",
                style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStretchLibraryCard(BuildContext context) {
    return _buildFeatureCard(
      context,
      title: "Stretch Library",
      subtitle: "Relieve tension in 3 minutes",
      icon: Icons.accessibility_new,
      color: Colors.indigoAccent,
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const StretchLibraryScreen()),
        );
      },
    );
  }

  Widget _buildFeatureCard(BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: color.withValues(alpha: 0.1)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(color: Colors.white54, fontSize: 13),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.white24, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildModernCard(BuildContext context,
      {required String title,
      required String subtitle,
      required IconData icon,
      required Color color,
      required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color, color.withValues(alpha: 0.7)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                        fontSize: 14, color: Colors.white.withValues(alpha: 0.9)),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.white, size: 30),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSmallCard(
      {required String title,
      required String value,
      required IconData icon,
      required Color color,
      required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 16),
            Text(
              value,
              style: const TextStyle(
                  fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(fontSize: 14, color: Colors.white.withValues(alpha: 0.5)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTipItem(String tip) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          const Icon(Icons.lightbulb_outline, color: Colors.amberAccent),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              tip,
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}
