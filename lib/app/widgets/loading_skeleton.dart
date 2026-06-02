import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class LoadingSkeleton extends StatelessWidget {
  const LoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Column(
          children: [
            Row(
              children: [
                Expanded(child: _buildBox(height: 120)),
                const SizedBox(width: 16),
                Expanded(child: _buildBox(height: 120)),
              ],
            ),
            const SizedBox(height: 16),
            _buildBox(height: 80),
            const SizedBox(height: 10),
            _buildBox(height: 80),
            const SizedBox(height: 10),
            _buildBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildBox({required double height}) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }
}