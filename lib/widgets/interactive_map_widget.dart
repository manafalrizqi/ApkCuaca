import 'package:flutter/material.dart';
import 'glass_card.dart';

/// Interactive Map Dashboard Card with tile grid, location pin marker, zoom & layer controls.
class InteractiveMapWidget extends StatefulWidget {
  final double latitude;
  final double longitude;
  final String locationName;
  final VoidCallback? onRecenter;

  const InteractiveMapWidget({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.locationName,
    this.onRecenter,
  });

  @override
  State<InteractiveMapWidget> createState() => _InteractiveMapWidgetState();
}

class _InteractiveMapWidgetState extends State<InteractiveMapWidget> {
  double _zoom = 14.0;
  bool _isSatellite = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GlassCard(
      height: 320,
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          // Map Background Grid Canvas Simulation with coordinates grid
          ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: Container(
              color: _isSatellite 
                  ? const Color(0xFF0F172A) 
                  : (isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0)),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Vector Grid Lines
                  CustomPaint(
                    size: Size.infinite,
                    painter: _MapGridPainter(isDark: isDark, isSatellite: _isSatellite),
                  ),

                  // Location Pulse Circle & Marker
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.blueAccent.withValues(alpha: 0.25),
                          border: Border.all(color: Colors.blueAccent, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.blueAccent.withValues(alpha: 0.5),
                              blurRadius: 20,
                              spreadRadius: 4,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.location_on_rounded,
                          color: Colors.redAccent,
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: Text(
                          widget.locationName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Map Top Overlay Header
          Positioned(
            top: 14,
            left: 14,
            right: 14,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.map_rounded, color: Colors.cyanAccent, size: 16),
                      const SizedBox(width: 6),
                      Text(
                        'OPENSTREETMAP LIVE • ZOOM ${_zoom.toStringAsFixed(1)}x',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                InkWell(
                  onTap: () {
                    setState(() {
                      _isSatellite = !_isSatellite;
                    });
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _isSatellite ? Icons.satellite_alt_rounded : Icons.layers_rounded,
                          color: Colors.amberAccent,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _isSatellite ? 'SATELLITE' : 'STREET',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Zoom & Control Floating Buttons
          Positioned(
            bottom: 14,
            right: 14,
            child: Column(
              children: [
                _buildMapBtn(
                  icon: Icons.add_rounded,
                  onTap: () {
                    setState(() {
                      if (_zoom < 18) _zoom += 1.0;
                    });
                  },
                ),
                const SizedBox(height: 6),
                _buildMapBtn(
                  icon: Icons.remove_rounded,
                  onTap: () {
                    setState(() {
                      if (_zoom > 5) _zoom -= 1.0;
                    });
                  },
                ),
                const SizedBox(height: 6),
                _buildMapBtn(
                  icon: Icons.my_location_rounded,
                  color: Colors.blueAccent,
                  onTap: widget.onRecenter,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapBtn({
    required IconData icon,
    required VoidCallback? onTap,
    Color? color,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white24),
          ),
          child: Icon(icon, color: color ?? Colors.white, size: 20),
        ),
      ),
    );
  }
}

class _MapGridPainter extends CustomPainter {
  final bool isDark;
  final bool isSatellite;

  _MapGridPainter({required this.isDark, required this.isSatellite});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = (isSatellite ? Colors.cyanAccent : (isDark ? Colors.white10 : Colors.black12))
      ..strokeWidth = 1.0;

    const double step = 40.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _MapGridPainter oldDelegate) => false;
}
