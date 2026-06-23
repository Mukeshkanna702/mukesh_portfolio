import 'package:flutter/material.dart';

/// Animated shimmer skeleton placeholder. Use while content is loading.
class SkeletonLoader extends StatefulWidget {
  final double width;
  final double height;
  final double borderRadius;
  final bool isDark;

  const SkeletonLoader({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 8,
    this.isDark = true,
  });

  @override
  State<SkeletonLoader> createState() => _SkeletonLoaderState();
}

class _SkeletonLoaderState extends State<SkeletonLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _shimmer;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();
    _shimmer = Tween<double>(begin: -1.5, end: 2.5).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.linear),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shimmer,
      builder: (_, __) {
        final s = _shimmer.value;
        final base    = widget.isDark ? const Color(0xFF160A2E) : const Color(0xFFE8D0F5);
        final shimmer = widget.isDark ? const Color(0xFF2A1255) : const Color(0xFFF5E8FF);

        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              stops: [
                (s - 0.4).clamp(0.0, 1.0),
                s.clamp(0.0, 1.0),
                (s + 0.4).clamp(0.0, 1.0),
              ],
              colors: [base, shimmer, base],
            ),
          ),
        );
      },
    );
  }
}

/// Pre-built skeleton card — mirrors GlassCard proportions.
class SkeletonCard extends StatelessWidget {
  final double height;
  final bool isDark;

  const SkeletonCard({super.key, this.height = 200, this.isDark = true});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: isDark ? const Color(0x0DFFFFFF) : Colors.white,
        border: Border.all(
          color: isDark
              ? const Color(0x1AFFFFFF)
              : const Color(0x1A3D156B),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SkeletonLoader(width: 40, height: 40, borderRadius: 20, isDark: isDark),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonLoader(width: 140, height: 14, isDark: isDark),
                  const SizedBox(height: 6),
                  SkeletonLoader(width: 90, height: 10, isDark: isDark),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          SkeletonLoader(width: double.infinity, height: 12, isDark: isDark),
          const SizedBox(height: 8),
          SkeletonLoader(width: double.infinity, height: 12, isDark: isDark),
          const SizedBox(height: 8),
          SkeletonLoader(width: 200, height: 12, isDark: isDark),
          const Spacer(),
          Row(
            children: [
              SkeletonLoader(width: 80, height: 30, borderRadius: 8, isDark: isDark),
              const SizedBox(width: 8),
              SkeletonLoader(width: 80, height: 30, borderRadius: 8, isDark: isDark),
            ],
          ),
        ],
      ),
    );
  }
}

/// A full-page skeleton screen used while a section loads.
class SkeletonSection extends StatelessWidget {
  final bool isDark;
  const SkeletonSection({super.key, this.isDark = true});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 64),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section tag
          Row(children: [
            SkeletonLoader(width: 20, height: 2, isDark: isDark),
            const SizedBox(width: 10),
            SkeletonLoader(width: 80, height: 10, isDark: isDark),
            const SizedBox(width: 10),
            SkeletonLoader(width: 20, height: 2, isDark: isDark),
          ]),
          const SizedBox(height: 16),
          // Title
          SkeletonLoader(width: 320, height: 40, borderRadius: 6, isDark: isDark),
          const SizedBox(height: 40),
          // Cards row
          Row(children: [
            Expanded(child: SkeletonCard(height: 240, isDark: isDark)),
            const SizedBox(width: 24),
            Expanded(child: SkeletonCard(height: 240, isDark: isDark)),
            const SizedBox(width: 24),
            Expanded(child: SkeletonCard(height: 240, isDark: isDark)),
          ]),
        ],
      ),
    );
  }
}
