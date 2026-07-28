import 'package:flutter/material.dart';
import 'glass_card.dart';

/// Glassmorphic card displaying UV Index level, status, and circular progress gauge.
class UvIndexCard extends StatelessWidget {
  final double uvIndex;

  const UvIndexCard({
    super.key,
    required this.uvIndex,
  });

  String _getUvLevel() {
    if (uvIndex <= 2) return 'Rendah';
    if (uvIndex <= 5) return 'Sedang';
    if (uvIndex <= 7) return 'Tinggi';
    if (uvIndex <= 10) return 'Sangat Tinggi';
    return 'Ekstrem';
  }

  Color _getUvColor() {
    if (uvIndex <= 2) return Colors.greenAccent;
    if (uvIndex <= 5) return Colors.amberAccent;
    if (uvIndex <= 7) return Colors.orangeAccent;
    return Colors.redAccent;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;
    final uvColor = _getUvColor();
    final level = _getUvLevel();
    final progress = (uvIndex / 12.0).clamp(0.0, 1.0);

    return GlassCard(
      height: 170,
      padding: const EdgeInsets.all(18.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(Icons.wb_sunny_rounded, color: uvColor, size: 20),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'INDEKS UV',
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
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: uvColor.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: uvColor.withValues(alpha: 0.4)),
                ),
                child: Text(
                  level,
                  style: TextStyle(
                    color: uvColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          Row(
            children: [
              SizedBox(
                width: 52,
                height: 52,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 6,
                      backgroundColor: textColor.withValues(alpha: 0.1),
                      valueColor: AlwaysStoppedAnimation<Color>(uvColor),
                    ),
                    Text(
                      uvIndex.toStringAsFixed(1),
                      style: TextStyle(
                        color: textColor,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tingkat Paparan: $level',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      uvIndex >= 6 
                          ? 'Gunakan tabir surya & topi di luar ruangan.' 
                          : 'Aman beraktivitas di luar tanpa perlindungan ekstra.',
                      style: TextStyle(
                        color: textColor.withValues(alpha: 0.6),
                        fontSize: 11,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
