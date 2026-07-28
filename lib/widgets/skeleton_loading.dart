import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'glass_card.dart';

/// Shimmering placeholder components to display while loading weather data.
class SkeletonLoading extends StatelessWidget {
  const SkeletonLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;
        final bool isTablet = width >= 600 && width < 960;
        final bool isDesktop = width >= 960;

        return SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                // Location Header Shimmer
                _buildShimmerLine(width: 180, height: 28),
                const SizedBox(height: 8),
                _buildShimmerLine(width: 120, height: 16),
                const SizedBox(height: 30),

                // Main Weather Card Shimmer
                _buildShimmerCard(
                  height: 180,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildShimmerLine(width: 80, height: 80, isCircle: true),
                      const SizedBox(height: 12),
                      _buildShimmerLine(width: 100, height: 32),
                      const SizedBox(height: 8),
                      _buildShimmerLine(width: 160, height: 16),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Hourly Forecast Scroll Shimmer
                _buildShimmerLine(width: 150, height: 20),
                const SizedBox(height: 12),
                SizedBox(
                  height: 120,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: 6,
                    itemBuilder: (context, index) => Padding(
                      padding: const EdgeInsets.only(right: 12.0),
                      child: _buildShimmerCard(
                        width: 70,
                        height: 120,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildShimmerLine(width: 40, height: 12),
                            _buildShimmerLine(width: 30, height: 30, isCircle: true),
                            _buildShimmerLine(width: 35, height: 12),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Grid layout for info metrics
                _buildShimmerLine(width: 150, height: 20),
                const SizedBox(height: 12),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: isDesktop ? 4 : (isTablet ? 3 : 2),
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.5,
                  ),
                  itemCount: 8,
                  itemBuilder: (context, index) => _buildShimmerCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            _buildShimmerLine(width: 16, height: 16, isCircle: true),
                            const SizedBox(width: 8),
                            _buildShimmerLine(width: 60, height: 12),
                          ],
                        ),
                        _buildShimmerLine(width: 50, height: 18),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Draw a shimmering linear or circular element.
  Widget _buildShimmerLine({
    required double width,
    required double height,
    bool isCircle = false,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircle ? null : BorderRadius.circular(height / 2),
      ),
    )
        .animate(onPlay: (controller) => controller.repeat())
        .shimmer(duration: 1500.ms, color: Colors.white.withValues(alpha: 0.08));
  }

  /// Wrap container inside GlassCard with animate shimmer.
  Widget _buildShimmerCard({
    double? width,
    double? height,
    required Widget child,
  }) {
    return GlassCard(
      width: width,
      height: height ?? 110,
      padding: const EdgeInsets.all(12),
      child: child,
    )
        .animate(onPlay: (controller) => controller.repeat())
        .shimmer(duration: 1500.ms, color: Colors.white.withValues(alpha: 0.06));
  }
}
