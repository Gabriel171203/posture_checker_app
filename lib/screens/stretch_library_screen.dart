import 'dart:async';
import 'package:flutter/material.dart';

class StretchLibraryScreen extends StatelessWidget {
  const StretchLibraryScreen({super.key});

  static List<StretchItem> get _allStretches => [
        StretchItem(
          name: "Neck Tilt",
          durationSeconds: 30,
          description: "Gently tilt your head towards your shoulder. Hold and repeat on the other side.",
          icon: Icons.accessibility,
          category: "Neck & Upper Back",
        ),
        StretchItem(
          name: "Chin Tuck",
          durationSeconds: 30,
          description: "Pull your chin straight back without tilting your head. Feel the stretch in your neck.",
          icon: Icons.face,
          category: "Neck & Upper Back",
        ),
        StretchItem(
          name: "Shoulder Rolls",
          durationSeconds: 60,
          description: "Slowly roll your shoulders forward and then backward in a circular motion.",
          icon: Icons.refresh,
          category: "Shoulders & Chest",
        ),
        StretchItem(
          name: "Chest Opener",
          durationSeconds: 30,
          description: "Interlace your fingers behind your back and gently lift your arms.",
          icon: Icons.settings_accessibility,
          category: "Shoulders & Chest",
        ),
        StretchItem(
          name: "Seated Twist",
          durationSeconds: 30,
          description: "Sit tall, place one hand on the opposite knee, and gently twist toward that side.",
          icon: Icons.rotate_right,
          category: "Lower Back",
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Stretch Library"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.only(left: 24, right: 24, top: 24, bottom: 120),
            children: [
              _buildStretchCategory(
                context,
                title: "Neck & Upper Back",
                color: Colors.indigoAccent,
                items: _allStretches.where((s) => s.category == "Neck & Upper Back").toList(),
              ),
              const SizedBox(height: 32),
              _buildStretchCategory(
                context,
                title: "Shoulders & Chest",
                color: const Color(0xFF10B981),
                items: _allStretches.where((s) => s.category == "Shoulders & Chest").toList(),
              ),
              const SizedBox(height: 32),
              _buildStretchCategory(
                context,
                title: "Lower Back",
                color: Colors.orangeAccent,
                items: _allStretches.where((s) => s.category == "Lower Back").toList(),
              ),
            ],
          ),
          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: ElevatedButton.icon(
              onPressed: () => _startRoutine(context),
              icon: const Icon(Icons.play_circle_filled, size: 28),
              label: const Text("Start 3-Minute Routine", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigoAccent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                elevation: 10,
                shadowColor: Colors.indigoAccent.withValues(alpha: 0.5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStretchCategory(BuildContext context, {required String title, required Color color, required List<StretchItem> items}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        const SizedBox(height: 16),
        ...items.map((item) => _buildStretchCard(context, item, color)),
      ],
    );
  }

  Widget _buildStretchCard(BuildContext context, StretchItem item, Color color) {
    return GestureDetector(
      onTap: () => _showStretchDetail(context, item, color),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(25),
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
              child: Icon(item.icon, color: color, size: 28),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(item.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                      Text("${item.durationSeconds}s", style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.description,
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 13, height: 1.4),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showStretchDetail(BuildContext context, StretchItem item, Color color) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _StretchDetailSheet(items: [item], color: color),
    );
  }

  void _startRoutine(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (context) => _StretchDetailSheet(items: _allStretches, color: Colors.indigoAccent, isRoutine: true),
    );
  }
}

class _StretchDetailSheet extends StatefulWidget {
  final List<StretchItem> items;
  final Color color;
  final bool isRoutine;

  const _StretchDetailSheet({required this.items, required this.color, this.isRoutine = false});

  @override
  State<_StretchDetailSheet> createState() => _StretchDetailSheetState();
}

class _StretchDetailSheetState extends State<_StretchDetailSheet> {
  int _currentIndex = 0;
  int _timeLeft = 0;
  Timer? _timer;
  bool _isActive = false;

  @override
  void initState() {
    super.initState();
    _timeLeft = widget.items[_currentIndex].durationSeconds;
    if (widget.isRoutine) {
      // Small delay before starting first routine item
      Future.delayed(const Duration(seconds: 1), _startTimer);
    }
  }

  void _startTimer() {
    setState(() {
      _isActive = true;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft > 0) {
        setState(() {
          _timeLeft--;
        });
      } else {
        _onItemComplete();
      }
    });
  }

  void _onItemComplete() {
    _timer?.cancel();
    if (widget.isRoutine && _currentIndex < widget.items.length - 1) {
      setState(() {
        _currentIndex++;
        _timeLeft = widget.items[_currentIndex].durationSeconds;
        _isActive = false;
      });
      // Pause for 3 seconds between exercises
      Future.delayed(const Duration(seconds: 3), _startTimer);
    } else {
      setState(() {
        _isActive = false;
      });
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.items[_currentIndex];
    
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Color(0xFF0F172A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
      child: Column(
        children: [
          if (widget.isRoutine) ...[
            Text(
              "ROUTINE: ${_currentIndex + 1} / ${widget.items.length}",
              style: const TextStyle(color: Colors.indigoAccent, fontWeight: FontWeight.bold, letterSpacing: 2),
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: (_currentIndex + 1) / widget.items.length,
              backgroundColor: Colors.white10,
              color: Colors.indigoAccent,
            ),
            const SizedBox(height: 32),
          ] else ...[
            Container(
              width: 40,
              height: 6,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 40),
          ],
          Icon(item.icon, color: widget.color, size: 100),
          const SizedBox(height: 32),
          Text(
            item.name,
            style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Text(
            item.description,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 16, height: 1.5),
          ),
          const Spacer(),
          if (!_isActive && widget.isRoutine)
            const Text(
              "Get Ready for Next Exercise...",
              style: TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold),
            ),
          const Spacer(),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 180,
                height: 180,
                child: CircularProgressIndicator(
                  value: _timeLeft / item.durationSeconds,
                  strokeWidth: 12,
                  color: widget.color,
                  backgroundColor: Colors.white10,
                ),
              ),
              Text(
                "$_timeLeft",
                style: const TextStyle(color: Colors.white, fontSize: 64, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 60),
          if (!widget.isRoutine)
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: _isActive ? null : _startTimer,
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.color,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  elevation: 0,
                ),
                child: Text(
                  _isActive ? "Stretching..." : "Start Stretch",
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            )
          else
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel Routine", style: TextStyle(color: Colors.white24)),
            ),
        ],
      ),
    );
  }
}

class StretchItem {
  final String name;
  final int durationSeconds;
  final String description;
  final IconData icon;
  final String category;

  StretchItem({
    required this.name,
    required this.durationSeconds,
    required this.description,
    required this.icon,
    required this.category,
  });
}
