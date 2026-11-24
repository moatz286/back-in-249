import 'package:flutter/material.dart';

/// Animated shimmer placeholder. Uses the theme's brightness automatically.
class ShimmerBox extends StatefulWidget {
  const ShimmerBox({
    super.key,
    required this.height,
    this.width,
    this.borderRadius = 8.0,
  });

  final double height;
  final double? width;
  final double borderRadius;

  @override
  State<ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) => Container(
        height: widget.height,
        width: widget.width,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          color: Color.lerp(
            isDark ? Colors.grey[800]! : Colors.grey[300]!,
            isDark ? Colors.grey[700]! : Colors.grey[200]!,
            _controller.value,
          ),
        ),
      ),
    );
  }
}

/// A shimmer placeholder that mimics a ListTile (avatar + two text lines).
class ShimmerListTile extends StatelessWidget {
  const ShimmerListTile({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          ShimmerBox(height: 44, width: 44, borderRadius: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(height: 14, width: double.infinity),
                const SizedBox(height: 6),
                ShimmerBox(height: 11, width: 160),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A shimmer placeholder that mimics a full post card.
class ShimmerPostCard extends StatelessWidget {
  const ShimmerPostCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            children: [
              ShimmerBox(height: 40, width: 40, borderRadius: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShimmerBox(height: 13, width: 120),
                    const SizedBox(height: 5),
                    ShimmerBox(height: 10, width: 80),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Image area
          ShimmerBox(height: 280, width: double.infinity, borderRadius: 4),
          const SizedBox(height: 10),
          // Action row
          Row(
            children: [
              ShimmerBox(height: 28, width: 28, borderRadius: 14),
              const SizedBox(width: 12),
              ShimmerBox(height: 28, width: 28, borderRadius: 14),
              const Spacer(),
              ShimmerBox(height: 28, width: 28, borderRadius: 14),
            ],
          ),
          const SizedBox(height: 8),
          // Caption lines
          ShimmerBox(height: 12, width: double.infinity),
          const SizedBox(height: 5),
          ShimmerBox(height: 12, width: 200),
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}
