import 'package:flutter/material.dart';
import 'glass_card.dart';

/// Digital Compass Widget displaying heading angle, cardinal direction, and animated dial.
class DigitalCompassWidget extends StatefulWidget {
  final double heading;

  const DigitalCompassWidget({
    super.key,
    this.heading = 45.0,
  });

  @override
  State<DigitalCompassWidget> createState() => _DigitalCompassWidgetState();
}

class _DigitalCompassWidgetState extends State<DigitalCompassWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
    
    _animation = Tween<double>(begin: -2.5, end: 2.5).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _getCardinalDirection(double degree) {
    final normalized = (degree % 360 + 360) % 360;
    if (normalized >= 337.5 || normalized < 22.5) return 'N (UTARA)';
    if (normalized >= 22.5 && normalized < 67.5) return 'NE (TIMUR LAUT)';
    if (normalized >= 67.5 && normalized < 112.5) return 'E (TIMUR)';
    if (normalized >= 112.5 && normalized < 157.5) return 'SE (TENGGARA)';
    if (normalized >= 157.5 && normalized < 202.5) return 'S (SELATAN)';
    if (normalized >= 202.5 && normalized < 247.5) return 'SW (BARAT DAYA)';
    if (normalized >= 247.5 && normalized < 292.5) return 'W (BARAT)';
    return 'NW (BARAT LAUT)';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;

    return GlassCard(
      height: 230,
      padding: const EdgeInsets.all(18.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(Icons.explore_rounded, color: Colors.blueAccent, size: 20),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'KOMPAS DIGITAL',
                        style: TextStyle(
                          color: textColor.withValues(alpha: 0.6),
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.greenAccent.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  children: [
                    CircleAvatar(radius: 3, backgroundColor: Colors.greenAccent),
                    SizedBox(width: 4),
                    Text(
                      'SENSOR ACTIVE',
                      style: TextStyle(color: Colors.greenAccent, fontSize: 9, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                final currentHeading = widget.heading + _animation.value;
                final cardinal = _getCardinalDirection(currentHeading);
                
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    // Animated Compass Dial
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 110,
                          height: 110,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: textColor.withValues(alpha: 0.2), width: 2),
                          ),
                          child: const Stack(
                            alignment: Alignment.center,
                            children: [
                              Positioned(top: 4, child: Text('N', style: TextStyle(color: Colors.redAccent, fontSize: 10, fontWeight: FontWeight.bold))),
                              Positioned(bottom: 4, child: Text('S', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold))),
                              Positioned(left: 4, child: Text('W', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold))),
                              Positioned(right: 4, child: Text('E', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold))),
                            ],
                          ),
                        ),
                        Transform.rotate(
                          angle: (currentHeading * (3.14159265359 / 180)),
                          child: const Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.navigation_rounded, color: Colors.blueAccent, size: 36),
                            ],
                          ),
                        ),
                      ],
                    ),
                    // Heading metrics
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${currentHeading.round()}°',
                          style: TextStyle(
                            color: textColor,
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'monospace',
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          cardinal,
                          style: const TextStyle(
                            color: Colors.blueAccent,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Akurasi: ±2.5°',
                          style: TextStyle(
                            color: textColor.withValues(alpha: 0.5),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
