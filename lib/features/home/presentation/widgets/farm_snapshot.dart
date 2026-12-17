import 'package:flock_pilot/shared/widgets/metric.dart';
import 'package:flutter/material.dart';

class FarmSnapshotCard extends StatelessWidget {
  final int birds;
  final int flocks;
  final double mortality;
  final double profit;

  const FarmSnapshotCard({
    super.key,
    required this.birds,
    required this.flocks,
    required this.mortality,
    required this.profit,
  });

  @override
  Widget build(BuildContext context) {
    final isLoss = profit < 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Theme.of(context).colorScheme.surface,
        border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Farm Snapshot", style: Theme.of(context).textTheme.titleMedium),

          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Metric(label: "Birds", value: birds.toString()),
              Metric(label: "Flocks", value: flocks.toString()),
              Metric(
                label: "Mortality",
                value: "${mortality.toStringAsFixed(1)}%",
              ),
              Metric(
                label: "Profit",
                value:
                    "${isLoss ? '-' : '+'}${profit.abs().toStringAsFixed(0)}",
                color: isLoss ? Colors.red : Colors.green,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
