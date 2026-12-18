// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../../core/design.dart';
import 'dashboard_view_model.dart';

String businessLabel(String iso, {bool year = false}) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final d = DateTime.parse(iso);
  return '${d.day} ${months[d.month - 1]}${year ? " ${d.year}" : ""}';
}

class RevenueChart extends StatelessWidget {
  final List<RevenuePoint> points;
  const RevenueChart(this.points, {super.key});

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) return const Text('No daily revenue data available.');
    final peak = points.fold(
      BigInt.zero,
      (max, p) => p.paise > max ? p.paise : max,
    );
    return LayoutBuilder(
      builder: (context, box) {
        final stacked =
            box.maxWidth < 380 ||
            MediaQuery.textScalerOf(context).scale(14) > 18 ||
            formatPaise(peak).length > 16;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Design.md,
          children: [
            if (peak == BigInt.zero)
              const Text('No revenue recorded in this period.'),
            for (final point in points) _Day(point, peak, stacked),
          ],
        );
      },
    );
  }
}

class _Day extends StatelessWidget {
  final RevenuePoint point;
  final BigInt peak;
  final bool stacked;
  const _Day(this.point, this.peak, this.stacked);
  @override
  Widget build(BuildContext context) {
    final value = formatPaise(point.paise);
    // Only the dimensionless pixel proportion enters floating-point layout.
    final ratio = peak == BigInt.zero
        ? 0.0
        : (point.paise * BigInt.from(1000000) ~/ peak).toInt() / 1000000;
    final track = ClipRRect(
      borderRadius: Design.control,
      child: ColoredBox(
        color: const Color(0xffedf2f6),
        child: Align(
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: ratio,
            child: Container(
              height: stacked ? 8 : 14,
              decoration: BoxDecoration(
                color: Design.teal,
                borderRadius: Design.control,
              ),
            ),
          ),
        ),
      ),
    );
    final date = Text(
      businessLabel(point.date),
      style: const TextStyle(color: Design.muted),
    );
    final amount = Text(
      value,
      textAlign: TextAlign.end,
      style: const TextStyle(fontWeight: FontWeight.w600, color: Design.ink),
    );
    return Semantics(
      container: true,
      excludeSemantics: true,
      label: '${businessLabel(point.date, year: true)}, revenue $value',
      child: stacked
          ? Column(
              spacing: Design.xs,
              children: [
                Row(
                  children: [
                    date,
                    const SizedBox(width: Design.sm),
                    Expanded(child: amount),
                  ],
                ),
                track,
              ],
            )
          : Row(
              children: [
                SizedBox(width: 64, child: date),
                Expanded(child: track),
                SizedBox(width: 152, child: amount),
              ],
            ),
    );
  }
}
