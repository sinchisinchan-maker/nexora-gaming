import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../theme/nexora_colors.dart';

class NexoraSkeletonBox extends StatelessWidget {
  final double? width;
  final double height;
  final double radius;

  const NexoraSkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.radius = 12,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: NexoraColors.cardBackground,
      highlightColor: NexoraColors.border,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: NexoraColors.cardBackground,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}

class NexoraProductGridSkeleton extends StatelessWidget {
  final int count;
  const NexoraProductGridSkeleton({super.key, this.count = 4});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: count,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.68,
      ),
      itemBuilder: (_, __) => Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: NexoraColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: NexoraColors.border),
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            NexoraSkeletonBox(height: 120, radius: 12),
            SizedBox(height: 10),
            NexoraSkeletonBox(width: 90, height: 12),
            SizedBox(height: 8),
            NexoraSkeletonBox(height: 16),
            Spacer(),
            NexoraSkeletonBox(width: 75, height: 18),
          ],
        ),
      ),
    );
  }
}
